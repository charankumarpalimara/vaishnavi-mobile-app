import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';

/// State notifier for bottom navigation index with auth-aware clamping and history stack.
class NavigationNotifier extends Notifier<int> {
  final List<int> _history = [0];

  @override
  int build() => 0;

  /// Update the bottom navigation tab index
  void setTab(int index) {
    final isLoggedIn = ref.read(isLoggedInProvider);
    // Tab indices:
    // When Logged In: 0=Home, 1=Services, 2=Bookings, 3=Profile
    // When Guest:     0=Home, 1=Services, 2=Profile
    final maxIndex = isLoggedIn ? 3 : 2;
    final clamped = index.clamp(0, maxIndex);
    if (state != clamped) {
      _history.add(clamped);
      state = clamped;
    }
  }

  /// Switch to Profile screen
  void navigateToProfile() {
    final isLoggedIn = ref.read(isLoggedInProvider);
    setTab(isLoggedIn ? 3 : 2);
  }

  /// Switch to Bookings screen (if logged in, tab 2; if guest, takes to profile tab to prompt login)
  void navigateToBookings() {
    setTab(2);
  }

  /// Switch to Services / Catalog screen
  void navigateToServices() {
    setTab(1);
  }

  /// Switch to Home screen
  void navigateToHome() {
    setTab(0);
  }

  /// Handle back button press across tabs.
  /// Returns `true` if back press was handled by popping tab history.
  /// Returns `false` if already on Home screen (index 0).
  bool handleBackPress() {
    while (_history.isNotEmpty && _history.last == state) {
      _history.removeLast();
    }
    if (_history.isNotEmpty) {
      final previous = _history.removeLast();
      state = previous;
      return true;
    } else if (state != 0) {
      _history.clear();
      _history.add(0);
      state = 0;
      return true;
    }
    return false;
  }
}

/// Provider managing active tab index
final navigationProvider = NotifierProvider<NavigationNotifier, int>(
  NavigationNotifier.new,
);
