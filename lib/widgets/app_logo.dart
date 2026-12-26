import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Aurelius minimalist crest & wordmark logo used on Splash, Auth, and Home.
class AureliusLogo extends StatelessWidget {
  final double size;
  final bool darkBackground;
  final bool showSubtitle;

  const AureliusLogo({
    super.key,
    this.size = 44,
    this.darkBackground = true,
    this.showSubtitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final textColor =
        darkBackground ? AppColors.onDarkPrimary : AppColors.obsidian;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(size),
          painter: _WatchCrestPainter(
            ringColor: AppColors.gold,
            sweepProgress: 0.25,
          ),
        ),
        SizedBox(height: size * 0.22),
        Text(
          'AURELIUS',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: size * 0.34,
            fontWeight: FontWeight.w600,
            letterSpacing: size * 0.12,
            color: textColor,
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 5),
          Text(
            'GENÈVE  •  HOROLOGY',
            style: TextStyle(
              fontSize: (size * 0.13).clamp(9, 12),
              fontWeight: FontWeight.w500,
              letterSpacing: 3.2,
              color: AppColors.gold,
            ),
          ),
        ],
      ],
    );
  }
}

/// Animated luxury watch dial used inside the Splash Screen.
class AnimatedWatchDial extends StatelessWidget {
  final double size;
  final double progress;

  const AnimatedWatchDial({
    super.key,
    required this.size,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _WatchCrestPainter(
        ringColor: AppColors.gold,
        sweepProgress: progress,
      ),
    );
  }
}

class _WatchCrestPainter extends CustomPainter {
  final Color ringColor;
  final double sweepProgress;

  _WatchCrestPainter({required this.ringColor, required this.sweepProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer subtle gold halo ring
    final outerPaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.032;
    canvas.drawCircle(center, radius * 0.9, outerPaint);

    // Inner hairline ring
    final innerPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.012;
    canvas.drawCircle(center, radius * 0.76, innerPaint);

    // 12 hour baton ticks
    final tickPaint = Paint()
      ..color = ringColor
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 12; i++) {
      final angle = (i * 30 - 90) * math.pi / 180;
      final isMajor = i % 3 == 0;
      tickPaint.strokeWidth =
          isMajor ? size.width * 0.028 : size.width * 0.014;
      final start = Offset(
        center.dx + math.cos(angle) * radius * (isMajor ? 0.64 : 0.70),
        center.dy + math.sin(angle) * radius * (isMajor ? 0.64 : 0.70),
      );
      final end = Offset(
        center.dx + math.cos(angle) * radius * 0.80,
        center.dy + math.sin(angle) * radius * 0.80,
      );
      canvas.drawLine(start, end, tickPaint);
    }

    // Hour hand (fixed near 10 o'clock — classic luxury watch framing)
    final hourAngle = (-145) * math.pi / 180;
    final hourPaint = Paint()
      ..color = AppColors.goldLight
      ..strokeWidth = size.width * 0.036
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(hourAngle) * radius * 0.38,
        center.dy + math.sin(hourAngle) * radius * 0.38,
      ),
      hourPaint,
    );

    // Minute hand (sweeping near 2 o'clock)
    final minAngle = (-35) * math.pi / 180;
    final minPaint = Paint()
      ..color = AppColors.gold
      ..strokeWidth = size.width * 0.026
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(
        center.dx + math.cos(minAngle) * radius * 0.56,
        center.dy + math.sin(minAngle) * radius * 0.56,
      ),
      minPaint,
    );

    // Sweeping seconds hand driven by progress
    final secAngle = (sweepProgress * 360 - 90) * math.pi / 180;
    final secPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.9)
      ..strokeWidth = size.width * 0.012
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(
        center.dx - math.cos(secAngle) * radius * 0.14,
        center.dy - math.sin(secAngle) * radius * 0.14,
      ),
      Offset(
        center.dx + math.cos(secAngle) * radius * 0.62,
        center.dy + math.sin(secAngle) * radius * 0.62,
      ),
      secPaint,
    );

    // Center pinion jewel
    canvas.drawCircle(
      center,
      size.width * 0.042,
      Paint()..color = AppColors.goldLight,
    );
  }

  @override
  bool shouldRepaint(covariant _WatchCrestPainter oldDelegate) =>
      oldDelegate.sweepProgress != sweepProgress ||
      oldDelegate.ringColor != ringColor;
}
