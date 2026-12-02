import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/connectivity_provider.dart';

/// Global overlay widget that presents non-intrusive, luxury animated banners
/// at the top of every screen when offline or when reconnected.
class NetworkBannerOverlay extends ConsumerStatefulWidget {
  final Widget child;

  const NetworkBannerOverlay({
    super.key,
    required this.child,
  });

  @override
  ConsumerState<NetworkBannerOverlay> createState() =>
      _NetworkBannerOverlayState();
}

class _NetworkBannerOverlayState extends ConsumerState<NetworkBannerOverlay> {
  bool _isManualRetrying = false;

  Future<void> _handleRetry() async {
    if (_isManualRetrying) return;
    setState(() => _isManualRetrying = true);
    await ref.read(connectivityProvider.notifier).checkConnection();
    if (mounted) {
      setState(() => _isManualRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final connectivity = ref.watch(connectivityProvider);

    final showBanner = connectivity.status == NetworkStatus.offline ||
        connectivity.status == NetworkStatus.reconnected;

    final isOffline = connectivity.status == NetworkStatus.offline;

    return Stack(
      children: [
        // 1. Underlying application screen
        widget.child,

        // 2. Floating Top Network Banner
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            ignoring: !showBanner,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              offset: showBanner ? Offset.zero : const Offset(0, -1.2),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 280),
                opacity: showBanner ? 1.0 : 0.0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isOffline
                            ? const Color(0xFF881337) // Deep Rose-900
                            : const Color(0xFF047857), // Deep Emerald-700
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: isOffline
                                ? const Color(0xFF881337).withValues(alpha: 0.35)
                                : const Color(0xFF047857).withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isOffline
                                    ? Icons.wifi_off_rounded
                                    : Icons.wifi_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    isOffline
                                        ? 'You are offline'
                                        : 'You are back online!',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isOffline
                                        ? 'Please check your internet or Wi-Fi connection.'
                                        : 'Connection restored • Data refreshed.',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.88),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isOffline) ...[
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: _isManualRetrying ? null : _handleRetry,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: _isManualRetrying
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                              Color(0xFF881337),
                                            ),
                                          ),
                                        )
                                      : const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.refresh_rounded,
                                              size: 14,
                                              color: Color(0xFF881337),
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              'Retry',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF881337),
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
