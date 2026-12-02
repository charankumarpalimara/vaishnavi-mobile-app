import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services_provider.dart';
import 'bookings_provider.dart';

enum NetworkStatus {
  online,
  offline,
  reconnected,
}

class ConnectivityState {
  final NetworkStatus status;
  final bool isChecking;
  final DateTime lastChecked;

  const ConnectivityState({
    required this.status,
    this.isChecking = false,
    required this.lastChecked,
  });

  bool get isOnline =>
      status == NetworkStatus.online || status == NetworkStatus.reconnected;
  bool get isOffline => status == NetworkStatus.offline;
  bool get isReconnected => status == NetworkStatus.reconnected;

  ConnectivityState copyWith({
    NetworkStatus? status,
    bool? isChecking,
    DateTime? lastChecked,
  }) {
    return ConnectivityState(
      status: status ?? this.status,
      isChecking: isChecking ?? this.isChecking,
      lastChecked: lastChecked ?? this.lastChecked,
    );
  }
}

class ConnectivityNotifier extends StateNotifier<ConnectivityState> {
  final Ref _ref;
  Timer? _timer;
  bool _wasOffline = false;

  ConnectivityNotifier(this._ref)
      : super(ConnectivityState(
          status: NetworkStatus.online,
          lastChecked: DateTime.now(),
        )) {
    _init();
  }

  void _init() {
    checkConnection();
    // Poll real DNS connectivity every 3.5 seconds
    _timer = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      checkConnection();
    });
  }

  Future<bool> checkConnection() async {
    if (state.isChecking) return state.isOnline;

    final isConnected = await _performLookup();
    if (!mounted) return isConnected;

    if (!isConnected) {
      _wasOffline = true;
      if (state.status != NetworkStatus.offline) {
        state = state.copyWith(
          status: NetworkStatus.offline,
          lastChecked: DateTime.now(),
        );
      }
    } else {
      if (_wasOffline) {
        // Just recovered connection
        _wasOffline = false;
        state = state.copyWith(
          status: NetworkStatus.reconnected,
          lastChecked: DateTime.now(),
        );

        // Auto-refresh core providers when connection is restored
        try {
          _ref.invalidate(asyncCategoriesProvider);
          _ref.invalidate(asyncServicesByCategoryProvider);
          _ref.invalidate(bookingsProvider);
        } catch (_) {}

        // Settle back to online after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted && state.status == NetworkStatus.reconnected) {
            state = state.copyWith(
              status: NetworkStatus.online,
              lastChecked: DateTime.now(),
            );
          }
        });
      } else if (state.status != NetworkStatus.online &&
          state.status != NetworkStatus.reconnected) {
        state = state.copyWith(
          status: NetworkStatus.online,
          lastChecked: DateTime.now(),
        );
      }
    }

    return isConnected;
  }

  static Future<bool> _performLookup() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 3));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } catch (_) {
      try {
        final fallback = await InternetAddress.lookup('one.one.one.one')
            .timeout(const Duration(seconds: 2));
        if (fallback.isNotEmpty && fallback[0].rawAddress.isNotEmpty) {
          return true;
        }
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Centralized connectivity provider for the entire app
final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, ConnectivityState>((ref) {
  return ConnectivityNotifier(ref);
});

/// Convenience boolean provider for simple UI checks
final isOfflineProvider = Provider<bool>((ref) {
  final state = ref.watch(connectivityProvider);
  return state.isOffline;
});
