import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../providers/connectivity_provider.dart';

/// Full-page or card-level placeholder shown when content cannot be loaded due to no internet.
class OfflinePlaceholder extends ConsumerStatefulWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final EdgeInsetsGeometry? padding;

  const OfflinePlaceholder({
    super.key,
    this.title = 'You are currently offline',
    this.message =
        'Please check your Wi-Fi or mobile network to load the latest services and bookings.',
    this.onRetry,
    this.padding,
  });

  @override
  ConsumerState<OfflinePlaceholder> createState() => _OfflinePlaceholderState();
}

class _OfflinePlaceholderState extends ConsumerState<OfflinePlaceholder> {
  bool _isRetrying = false;

  Future<void> _handleRetry() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);

    await ref.read(connectivityProvider.notifier).checkConnection();
    if (widget.onRetry != null) {
      widget.onRetry!();
    }

    if (mounted) {
      setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: widget.padding ?? const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2), // Rose-50
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFFFECDD3), // Rose-200
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.wifi_off_rounded,
                color: Color(0xFFE11D48), // Rose-600
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                fontFamily: 'serif',
              ),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                widget.message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton.icon(
              onPressed: _isRetrying ? null : _handleRetry,
              icon: _isRetrying
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.refresh_rounded, size: 18),
              label: Text(_isRetrying ? 'Checking Connection...' : 'Retry Connection'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
