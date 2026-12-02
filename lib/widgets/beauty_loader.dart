import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// =============================================================================
// BEAUTY LOADER WIDGET
// =============================================================================

/// A luxury custom spinner and beauty loading indicator featuring rotating
/// dual-tone burgundy & gold arcs, a pulsing spa icon, and refined serif typography.
class BeautyLoader extends StatefulWidget {
  final double size;
  final String? message;
  final String? subMessage;
  final bool isCompact;
  final Color? primaryColor;
  final Color? accentColor;
  final EdgeInsetsGeometry? padding;

  const BeautyLoader({
    super.key,
    this.size = 64,
    this.message,
    this.subMessage,
    this.isCompact = false,
    this.primaryColor,
    this.accentColor,
    this.padding,
  });

  /// Compact horizontal loader suitable for pull-to-refresh top banners & cards
  const BeautyLoader.compact({
    super.key,
    this.size = 32,
    this.message = 'Refreshing Vaishnavi Beauty...',
    this.subMessage,
    this.primaryColor,
    this.accentColor,
    this.padding,
  }) : isCompact = true;

  @override
  State<BeautyLoader> createState() => _BeautyLoaderState();
}

class _BeautyLoaderState extends State<BeautyLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.primaryColor ?? AppTheme.primary;
    final gold = widget.accentColor ?? AppTheme.goldAccent;

    if (widget.isCompact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _BeautySpinnerPainter(
                      progress: _controller.value,
                      primaryColor: primary,
                      goldColor: gold,
                      strokeWidth: 2.4,
                    ),
                    child: Center(
                      child: Transform.scale(
                        scale: 0.85 + (math.sin(_controller.value * math.pi * 2) * 0.15),
                        child: Icon(
                          Icons.spa_rounded,
                          size: widget.size * 0.44,
                          color: primary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (widget.message != null) ...[
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  widget.message!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                    fontFamily: 'serif',
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Full-size vertical beauty loader
    return Center(
      child: Padding(
        padding: widget.padding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _BeautySpinnerPainter(
                      progress: _controller.value,
                      primaryColor: primary,
                      goldColor: gold,
                      strokeWidth: 3.2,
                    ),
                    child: Center(
                      child: Transform.scale(
                        scale: 0.9 + (math.sin(_controller.value * math.pi * 2) * 0.12),
                        child: Container(
                          width: widget.size * 0.52,
                          height: widget.size * 0.52,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: primary.withValues(alpha: 0.25),
                              width: 1.0,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.spa_rounded,
                            size: widget.size * 0.28,
                            color: primary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (widget.message != null) ...[
              const SizedBox(height: 16),
              Text(
                widget.message!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                  fontFamily: 'serif',
                  letterSpacing: 0.3,
                ),
              ),
            ],
            if (widget.subMessage != null) ...[
              const SizedBox(height: 4),
              Text(
                widget.subMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// PAINTER: DUAL ARC ROTATING SPINNER
// =============================================================================

class _BeautySpinnerPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color goldColor;
  final double strokeWidth;

  _BeautySpinnerPainter({
    required this.progress,
    required this.primaryColor,
    required this.goldColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // 1. Subtle background guide circle
    final bgPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.7;
    canvas.drawCircle(center, radius, bgPaint);

    // 2. Primary rotating arc (Burgundy)
    final primaryAngle = progress * 2 * math.pi;
    final primaryPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      primaryAngle,
      math.pi * 0.9,
      false,
      primaryPaint,
    );

    // 3. Counter-rotating secondary arc (Warm Gold Accent)
    final goldAngle = -progress * 2 * math.pi;
    final goldPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth * 0.8;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.82),
      goldAngle,
      math.pi * 0.6,
      false,
      goldPaint,
    );

    // 4. Sparkling accent dot along the perimeter
    final dotAngle = primaryAngle + math.pi * 0.9 + 0.2;
    final dotOffset = Offset(
      center.dx + radius * math.cos(dotAngle),
      center.dy + radius * math.sin(dotAngle),
    );
    final dotPaint = Paint()..color = goldColor;
    canvas.drawCircle(dotOffset, strokeWidth * 0.75, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _BeautySpinnerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.goldColor != goldColor;
  }
}

// =============================================================================
// BEAUTY PULL-TO-REFRESH INDICATOR WRAPPER
// =============================================================================

/// A wrapper widget that provides smooth pull-to-refresh functionality with
/// an animated custom [BeautyLoader] banner at the top of the screen.
class BeautyRefreshIndicator extends StatefulWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final String refreshMessage;

  const BeautyRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshMessage = 'Refreshing services & appointments...',
  });

  @override
  State<BeautyRefreshIndicator> createState() => _BeautyRefreshIndicatorState();
}

class _BeautyRefreshIndicatorState extends State<BeautyRefreshIndicator> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    if (!mounted) return;
    setState(() => _isRefreshing = true);
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Top luxury loading banner that smoothly animates down when refreshing
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 280),
          reverseDuration: const Duration(milliseconds: 200),
          crossFadeState: _isRefreshing
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.border.withValues(alpha: 0.7),
                  width: 0.8,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: BeautyLoader.compact(
              message: widget.refreshMessage,
            ),
          ),
          secondChild: const SizedBox(width: double.infinity, height: 0),
        ),

        // Scrollable content wrapped in responsive RefreshIndicator
        Expanded(
          child: RefreshIndicator(
            onRefresh: _handleRefresh,
            color: AppTheme.primary,
            backgroundColor: Colors.white,
            strokeWidth: 2.6,
            displacement: 32,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}
