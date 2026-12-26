import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/watch.dart';
import '../theme/app_theme.dart';

/// Displays either a bundled photorealistic watch image (for watches with real
/// photos in assets/images/) or a high-detail studio-rendered horological
/// CustomPaint illustration (for chronograph, diver, and smartwatch editions).
class WatchArtwork extends StatelessWidget {
  final Watch watch;
  final BoxFit fit;

  const WatchArtwork({
    super.key,
    required this.watch,
    this.fit = BoxFit.cover,
  });

  static const Set<String> _realPhotoAssets = {
    'assets/images/mens_dress.jpg',
    'assets/images/mens_skeleton.jpg',
    'assets/images/womens_pearl.jpg',
    'assets/images/womens_noir.jpg',
    'assets/images/womens_gold.jpg',
    'assets/images/womens_ceramic.jpg',
  };

  @override
  Widget build(BuildContext context) {
    if (_realPhotoAssets.contains(watch.imageAsset)) {
      return Image.asset(
        watch.imageAsset,
        fit: fit,
        errorBuilder: (_, _, _) => _StudioWatchRender(watch: watch),
      );
    }
    return _StudioWatchRender(watch: watch);
  }
}

class _StudioWatchRender extends StatelessWidget {
  final Watch watch;
  const _StudioWatchRender({required this.watch});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: watch.hasDarkBackground
            ? const RadialGradient(
                center: Alignment(0, -0.05),
                radius: 0.78,
                colors: [Color(0xFF282622), Color(0xFF0E0E11)],
              )
            : const RadialGradient(
                center: Alignment(0, -0.05),
                radius: 0.8,
                colors: [Color(0xFFFAF8F4), Color(0xFFE7E1D6)],
              ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = math.min(constraints.maxWidth, constraints.maxHeight);
          return Center(
            child: CustomPaint(
              size: Size.square(size * 0.92),
              painter: _LuxuryWatchPainter(watch: watch),
            ),
          );
        },
      ),
    );
  }
}

class _LuxuryWatchPainter extends CustomPainter {
  final Watch watch;
  _LuxuryWatchPainter({required this.watch});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.30;

    final isSmartRect = watch.id == 's2';
    final isSmartRound = watch.category == WatchCategory.smart && !isSmartRect;
    final isDiver = watch.id == 'm2';
    final isChrono = watch.id == 'm1';

    final strapColor = watch.finishes.first.color;
    final caseColor = switch (watch.id) {
      'm1' => AppColors.gold,
      'm2' => const Color(0xFFC2C6CC),
      's1' => const Color(0xFF27272C),
      's2' => const Color(0xFFD9B65B),
      's3' => const Color(0xFFB5B9C0),
      _ => const Color(0xFF202026),
    };

    // 1. Soft studio drop shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, c.dy + r * 0.14), width: r * 2.25, height: r * 2.4),
      Paint()
        ..color = Colors.black.withValues(alpha: watch.hasDarkBackground ? 0.5 : 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    // 2. Top & bottom straps
    final strapWidth = r * 1.12;
    final strapRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: c, width: strapWidth, height: r * 3.15),
      Radius.circular(r * 0.16),
    );
    final strapPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          _darken(strapColor, 0.25),
          _lighten(strapColor, 0.12),
          _darken(strapColor, 0.30),
        ],
      ).createShader(strapRect.outerRect);
    canvas.drawRRect(strapRect, strapPaint);

    // Subtle strap link/rib lines
    final ribPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.24)
      ..strokeWidth = 1.2;
    for (var i = -5; i <= 5; i++) {
      if (i.abs() < 2) continue;
      final y = c.dy + i * r * 0.27;
      canvas.drawLine(
        Offset(c.dx - strapWidth * 0.45, y),
        Offset(c.dx + strapWidth * 0.45, y),
        ribPaint,
      );
    }

    // Center gold link strip for two-tone diver
    if (isDiver) {
      canvas.drawRect(
        Rect.fromCenter(center: c, width: strapWidth * 0.34, height: r * 3.12),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFA88318), Color(0xFFF0D475), Color(0xFF9F7A13)],
          ).createShader(strapRect.outerRect),
      );
    }

    // 3. Crown & pushers
    final crownColor = watch.id == 's1' || watch.id == 's3'
        ? AppColors.gold
        : caseColor;
    final crownRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(c.dx + r * (isSmartRect ? 1.06 : 1.12), c.dy),
        width: r * 0.22,
        height: r * 0.32,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(crownRect, Paint()..color = crownColor);

    if (isChrono) {
      for (final dy in [-0.46, 0.46]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(c.dx + r * 1.03, c.dy + r * dy),
              width: r * 0.2,
              height: r * 0.22,
            ),
            const Radius.circular(3),
          ),
          Paint()..color = AppColors.goldDark,
        );
      }
    }

    // 4. Outer metallic case / bezel
    if (isSmartRect) {
      final caseRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: r * 2.02, height: r * 2.34),
        Radius.circular(r * 0.42),
      );
      canvas.drawRRect(
        caseRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_lighten(caseColor, 0.24), caseColor, _darken(caseColor, 0.25)],
          ).createShader(caseRect.outerRect),
      );
      final screenRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: r * 1.76, height: r * 2.06),
        Radius.circular(r * 0.32),
      );
      canvas.drawRRect(
        screenRect,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.2, -0.3),
            radius: 1.0,
            colors: [Color(0xFF1F1E1A), Color(0xFF070709)],
          ).createShader(screenRect.outerRect),
      );
      _drawSmartGoldAnalog(canvas, c, r * 0.68);
    } else {
      // Round case
      canvas.drawCircle(
        c,
        r * 1.12,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_lighten(caseColor, 0.28), caseColor, _darken(caseColor, 0.3)],
          ).createShader(Rect.fromCircle(center: c, radius: r * 1.12)),
      );

      // Bezel ring
      final bezelColor = isDiver
          ? const Color(0xFF121316)
          : (isChrono ? const Color(0xFF1A1814) : _darken(caseColor, 0.16));
      canvas.drawCircle(c, r * 1.02, Paint()..color = bezelColor);

      // Bezel markings
      final bezelTick = Paint()
        ..color = AppColors.goldLight.withValues(alpha: 0.85)
        ..strokeWidth = 1.4;
      final tickCount = isDiver ? 60 : 24;
      for (var i = 0; i < tickCount; i++) {
        if (isDiver && i % 5 != 0 && i > 15) continue;
        final a = (i * (360 / tickCount) - 90) * math.pi / 180;
        final inner = i % (isDiver ? 15 : 6) == 0 ? 0.90 : 0.94;
        canvas.drawLine(
          Offset(c.dx + math.cos(a) * r * inner, c.dy + math.sin(a) * r * inner),
          Offset(c.dx + math.cos(a) * r * 1.00, c.dy + math.sin(a) * r * 1.00),
          bezelTick,
        );
      }

      // Dial surface
    canvas.drawCircle(
      c,
      r * 0.86,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.2, -0.35),
          radius: 0.95,
          colors: [Color(0xFF232227), Color(0xFF0A0A0D)],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.86)),
    );

      // Dial complications
      if (isChrono) {
        _drawChronographDial(canvas, c, r);
      } else if (isDiver) {
        _drawDiverDial(canvas, c, r);
      } else if (isSmartRound) {
        _drawSmartRoundDial(canvas, c, r);
      }
    }

    // 5. Subtle diagonal sapphire glass reflection
    canvas.save();
    if (isSmartRect) {
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: r * 1.76, height: r * 2.06),
          Radius.circular(r * 0.32),
        ),
      );
    } else {
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: c, radius: r * 0.86)));
    }
    final glarePath = Path()
      ..moveTo(c.dx - r, c.dy - r * 0.2)
      ..lineTo(c.dx + r * 0.25, c.dy - r * 1.15)
      ..lineTo(c.dx + r * 0.85, c.dy - r * 0.7)
      ..lineTo(c.dx - r * 0.65, c.dy + r * 0.55)
      ..close();
    canvas.drawPath(
      glarePath,
      Paint()..color = Colors.white.withValues(alpha: 0.07),
    );
    canvas.restore();
  }

  void _drawChronographDial(Canvas canvas, Offset c, double r) {
    // 12 gold baton indices
    final p = Paint()
      ..color = AppColors.goldLight
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = (i * 30 - 90) * math.pi / 180;
      p.strokeWidth = i % 3 == 0 ? 2.6 : 1.4;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * r * 0.68, c.dy + math.sin(a) * r * 0.68),
        Offset(c.dx + math.cos(a) * r * 0.80, c.dy + math.sin(a) * r * 0.80),
        p,
      );
    }
    // 3 gold-rimmed subdials
    final subCenters = [
      Offset(c.dx - r * 0.34, c.dy),
      Offset(c.dx + r * 0.34, c.dy),
      Offset(c.dx, c.dy + r * 0.36),
    ];
    for (final sc in subCenters) {
      canvas.drawCircle(sc, r * 0.20, Paint()..color = const Color(0xFF141418));
      canvas.drawCircle(
        sc,
        r * 0.20,
        Paint()
          ..color = AppColors.gold.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
      canvas.drawLine(
        sc,
        Offset(sc.dx, sc.dy - r * 0.13),
        Paint()
          ..color = AppColors.goldLight
          ..strokeWidth = 1.2,
      );
    }
    _drawClassicHands(canvas, c, r);
  }

  void _drawDiverDial(Canvas canvas, Offset c, double r) {
    // Luminous markers
    for (var i = 0; i < 12; i++) {
      final a = (i * 30 - 90) * math.pi / 180;
      final pt = Offset(c.dx + math.cos(a) * r * 0.70, c.dy + math.sin(a) * r * 0.70);
      if (i == 0) {
        final tri = Path()
          ..moveTo(c.dx, c.dy - r * 0.60)
          ..lineTo(c.dx - r * 0.10, c.dy - r * 0.76)
          ..lineTo(c.dx + r * 0.10, c.dy - r * 0.76)
          ..close();
        canvas.drawPath(tri, Paint()..color = const Color(0xFFF4F8F2));
      } else if (i % 3 == 0) {
        canvas.drawCircle(pt, r * 0.055, Paint()..color = AppColors.gold);
      } else {
        canvas.drawCircle(pt, r * 0.055, Paint()..color = const Color(0xFFEBF5EE));
        canvas.drawCircle(
          pt,
          r * 0.06,
          Paint()
            ..color = AppColors.gold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      }
    }
    _drawClassicHands(canvas, c, r);
  }

  void _drawSmartRoundDial(Canvas canvas, Offset c, double r) {
    final accent = watch.id == 's3'
        ? const Color(0xFF45D0A8)
        : (watch.id == 's4' ? const Color(0xFFE86A5B) : AppColors.gold);

    // Outer AMOLED progress arc
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.71),
      -math.pi / 2,
      math.pi * 1.48,
      false,
      Paint()
        ..color = AppColors.gold.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.07
        ..strokeCap = StrokeCap.round,
    );
    // Inner metric arc
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.56),
      -math.pi / 2,
      math.pi * 1.12,
      false,
      Paint()
        ..color = accent.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.055
        ..strokeCap = StrokeCap.round,
    );
    // Minimal ticks
    final tp = Paint()
      ..color = AppColors.onDarkSecondary.withValues(alpha: 0.55)
      ..strokeWidth = 1.2;
    for (var i = 0; i < 12; i++) {
      final a = (i * 30 - 90) * math.pi / 180;
      canvas.drawLine(
        Offset(c.dx + math.cos(a) * r * 0.79, c.dy + math.sin(a) * r * 0.79),
        Offset(c.dx + math.cos(a) * r * 0.83, c.dy + math.sin(a) * r * 0.83),
        tp,
      );
    }
    // Digital time readout
    final textPainter = TextPainter(
      text: TextSpan(
        text: watch.id == 's3' ? '10:09' : (watch.id == 's4' ? '72 BPM' : '10:10'),
        style: TextStyle(
          color: AppColors.onDarkPrimary,
          fontSize: watch.id == 's4' ? r * 0.25 : r * 0.34,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(c.dx - textPainter.width / 2, c.dy - textPainter.height / 2 - r * 0.04),
    );
    // Sub label
    final subPainter = TextPainter(
      text: TextSpan(
        text: watch.id == 's3' ? 'ALT 1,420M' : (watch.id == 's4' ? 'OPTIMAL' : '8,420 STEPS'),
        style: TextStyle(
          color: accent,
          fontSize: r * 0.13,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    subPainter.paint(
      canvas,
      Offset(c.dx - subPainter.width / 2, c.dy + r * 0.20),
    );
  }

  void _drawSmartGoldAnalog(Canvas canvas, Offset c, double r) {
    final tp = Paint()
      ..color = AppColors.gold
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = (i * 30 - 90) * math.pi / 180;
      canvas.drawCircle(
        Offset(c.dx + math.cos(a) * r * 0.92, c.dy + math.sin(a) * r * 0.92),
        i % 3 == 0 ? 2.5 : 1.3,
        tp,
      );
    }
    _drawClassicHands(canvas, c, r * 1.1);
  }

  void _drawClassicHands(Canvas canvas, Offset c, double r) {
    final hAngle = -148 * math.pi / 180;
    final mAngle = -32 * math.pi / 180;
    final sAngle = 152 * math.pi / 180;

    canvas.drawLine(
      c,
      Offset(c.dx + math.cos(hAngle) * r * 0.44, c.dy + math.sin(hAngle) * r * 0.44),
      Paint()
        ..color = AppColors.goldLight
        ..strokeWidth = r * 0.08
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      c,
      Offset(c.dx + math.cos(mAngle) * r * 0.64, c.dy + math.sin(mAngle) * r * 0.64),
      Paint()
        ..color = AppColors.gold
        ..strokeWidth = r * 0.055
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(c.dx - math.cos(sAngle) * r * 0.14, c.dy - math.sin(sAngle) * r * 0.14),
      Offset(c.dx + math.cos(sAngle) * r * 0.72, c.dy + math.sin(sAngle) * r * 0.72),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..strokeWidth = r * 0.022
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, r * 0.065, Paint()..color = AppColors.goldLight);
  }

  Color _darken(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
  }

  Color _lighten(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
  }

  @override
  bool shouldRepaint(covariant _LuxuryWatchPainter oldDelegate) =>
      oldDelegate.watch.id != watch.id;
}
