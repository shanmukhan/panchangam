import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/panchangam_formatters.dart';
import '../../../../domain/entities/convention_registry.dart';
import '../../../../domain/entities/panchangam_entities.dart';

/// Custom-painted real-time astronomical Moon Phase Orb driven directly by
/// DE440s [illuminationPercent] (0..100) and [isWaxing].
class MoonPhaseOrb extends StatelessWidget {
  const MoonPhaseOrb({
    super.key,
    required this.illuminationPercent,
    required this.isWaxing,
    this.size = 64,
  });

  final double illuminationPercent;
  final bool isWaxing;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MoonPhasePainter(
          illumination: (illuminationPercent / 100.0).clamp(0.0, 1.0),
          isWaxing: isWaxing,
        ),
      ),
    );
  }
}

class _MoonPhasePainter extends CustomPainter {
  const _MoonPhasePainter({
    required this.illumination,
    required this.isWaxing,
  });

  final double illumination;
  final bool isWaxing;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.40;

    // Soft outer celestial aura glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFFF1C1).withValues(alpha: 0.25 + 0.35 * illumination),
          const Color(0xFFFFD166).withValues(alpha: 0.08 * illumination),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: size.shortestSide * 0.55));
    canvas.drawCircle(center, size.shortestSide * 0.55, glowPaint);

    // Dark side of the lunar disc
    final darkPaint = Paint()..color = const Color(0xFF1F263D);
    canvas.drawCircle(center, radius, darkPaint);

    // Clip to moon circle to paint accurate lit terminator
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: radius)));

    final litPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.25, -0.25),
        colors: [
          Color(0xFFFFFDF4),
          Color(0xFFFDE6A8),
          Color(0xFFE5B960),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    if (illumination > 0.995) {
      canvas.drawCircle(center, radius, litPaint);
    } else if (illumination > 0.005) {
      // Exact spherical terminator projection: k = 2*illumination - 1 in [-1, +1]
      final k = 2.0 * illumination - 1.0;
      final terminatorRx = radius * k.abs();
      final path = Path();
      if (isWaxing) {
        // Right semicircle lit (Northern Hemisphere waxing view)
        path.arcTo(
          Rect.fromCircle(center: center, radius: radius),
          -math.pi / 2,
          math.pi,
          false,
        );
        if (k >= 0) {
          // Gibbous: bow outward to left
          path.arcTo(
            Rect.fromCenter(center: center, width: terminatorRx * 2, height: radius * 2),
            math.pi / 2,
            math.pi,
            false,
          );
        } else {
          // Crescent: carve inward from right
          path.arcTo(
            Rect.fromCenter(center: center, width: terminatorRx * 2, height: radius * 2),
            math.pi / 2,
            -math.pi,
            false,
          );
        }
      } else {
        // Left semicircle lit (Waning)
        path.arcTo(
          Rect.fromCircle(center: center, radius: radius),
          math.pi / 2,
          math.pi,
          false,
        );
        if (k >= 0) {
          path.arcTo(
            Rect.fromCenter(center: center, width: terminatorRx * 2, height: radius * 2),
            -math.pi / 2,
            math.pi,
            false,
          );
        } else {
          path.arcTo(
            Rect.fromCenter(center: center, width: terminatorRx * 2, height: radius * 2),
            -math.pi / 2,
            -math.pi,
            false,
          );
        }
      }
      path.close();
      canvas.drawPath(path, litPaint);
    }

    // Subtle crater texture dots on lit side
    final craterPaint = Paint()..color = const Color(0x229C7A3C);
    canvas.drawCircle(center + Offset(-radius * 0.25, -radius * 0.18), radius * 0.14, craterPaint);
    canvas.drawCircle(center + Offset(radius * 0.22, radius * 0.20), radius * 0.10, craterPaint);
    canvas.drawCircle(center + Offset(radius * 0.12, -radius * 0.32), radius * 0.08, craterPaint);

    canvas.restore();

    // Subtle rim ring
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withValues(alpha: 0.25);
    canvas.drawCircle(center, radius, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _MoonPhasePainter old) =>
      old.illumination != illumination || old.isWaxing != isWaxing;
}

/// Interactive visual Solar Arc showing Sunrise → Midday → Sunset & live sun position.
class SunArcWidget extends StatelessWidget {
  const SunArcWidget({
    super.key,
    required this.astronomy,
    required this.timezoneId,
    required this.use24h,
    required this.languageMode,
  });

  final AstronomyDetails astronomy;
  final String timezoneId;
  final bool use24h;
  final LanguageDisplayMode languageMode;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sr = astronomy.sunrise.utcDateTime;
    final ss = astronomy.sunset.utcDateTime;

    double? sunProgress;
    if (sr != null && ss != null) {
      final nowUtc = DateTime.now().toUtc();
      if (!nowUtc.isBefore(sr) && !nowUtc.isAfter(ss)) {
        sunProgress = nowUtc.difference(sr).inMilliseconds /
            math.max(1, ss.difference(sr).inMilliseconds);
      }
    }

    final srStr = PanchangamFormatters.formatHorizonEvent(
      astronomy.sunrise,
      timezoneId: timezoneId,
      use24h: use24h,
      mode: languageMode,
    );
    final ssStr = PanchangamFormatters.formatHorizonEvent(
      astronomy.sunset,
      timezoneId: timezoneId,
      use24h: use24h,
      mode: languageMode,
    );

    return Column(
      children: [
        SizedBox(
          height: 92,
          width: double.infinity,
          child: CustomPaint(
            painter: _SunArcPainter(
              progress: sunProgress,
              arcColor: cs.primary,
              goldColor: PanchangamTheme.turmericGold,
              horizonColor: cs.outlineVariant,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _HorizonMetric(
                icon: Icons.wb_twilight_rounded,
                iconColor: const Color(0xFFEA580C),
                label: PanchangamFormatters.primaryText('సూర్యోదయం', 'Sunrise', languageMode),
                subLabel: PanchangamFormatters.secondaryText('సూర్యోదయం', 'Sunrise', languageMode),
                value: srStr,
              ),
            ),
            if (astronomy.dinamana != null)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      PanchangamFormatters.primaryText('దినమానం', 'Daylight', languageMode),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    Text(
                      PanchangamFormatters.formatDuration(
                        astronomy.dinamana!,
                        languageMode,
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: cs.primary,
                          ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _HorizonMetric(
                icon: Icons.nights_stay_outlined,
                iconColor: const Color(0xFF6366F1),
                label: PanchangamFormatters.primaryText('సూర్యాస్తమయం', 'Sunset', languageMode),
                subLabel: PanchangamFormatters.secondaryText('సూర్యాస్తమయం', 'Sunset', languageMode),
                value: ssStr,
                alignEnd: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HorizonMetric extends StatelessWidget {
  const _HorizonMetric({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.subLabel,
    this.alignEnd = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String? subLabel;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
        if (subLabel != null)
          Text(
            subLabel!,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.75),
                  fontSize: 10,
                ),
          ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _SunArcPainter extends CustomPainter {
  const _SunArcPainter({
    required this.progress,
    required this.arcColor,
    required this.goldColor,
    required this.horizonColor,
  });

  final double? progress;
  final Color arcColor;
  final Color goldColor;
  final Color horizonColor;

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 24.0;
    final baselineY = size.height - 14.0;
    final left = Offset(padX, baselineY);
    final right = Offset(size.width - padX, baselineY);
    const peakY = 16.0;
    final midX = size.width / 2;

    // Horizon line
    final horizonPaint = Paint()
      ..color = horizonColor.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(8, baselineY), Offset(size.width - 8, baselineY), horizonPaint);

    // Quadratic bezier daylight arc
    final arcPath = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(midX, peakY - (baselineY - peakY) * 0.45, right.dx, right.dy);

    final fillPath = Path.from(arcPath)
      ..lineTo(right.dx, baselineY)
      ..lineTo(left.dx, baselineY)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          goldColor.withValues(alpha: 0.24),
          goldColor.withValues(alpha: 0.02),
        ],
      ).createShader(Rect.fromLTRB(left.dx, peakY, right.dx, baselineY));
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          const Color(0xFFEA580C),
          goldColor,
          const Color(0xFF6366F1),
        ],
      ).createShader(Rect.fromLTRB(left.dx, peakY, right.dx, baselineY));
    canvas.drawPath(arcPath, strokePaint);

    // Endpoints (Sunrise & Sunset dots)
    canvas.drawCircle(left, 4.5, Paint()..color = const Color(0xFFEA580C));
    canvas.drawCircle(right, 4.5, Paint()..color = const Color(0xFF6366F1));

    // Sun orb along the bezier curve (at live progress if viewing today, else apex midday)
    final t = (progress ?? 0.5).clamp(0.0, 1.0);
    final ctrl = Offset(midX, peakY - (baselineY - peakY) * 0.45);
    final omt = 1.0 - t;
    final sunPt = Offset(
      omt * omt * left.dx + 2 * omt * t * ctrl.dx + t * t * right.dx,
      omt * omt * left.dy + 2 * omt * t * ctrl.dy + t * t * right.dy,
    );

    canvas.drawCircle(
      sunPt,
      14,
      Paint()..color = goldColor.withValues(alpha: progress != null ? 0.35 : 0.18),
    );
    canvas.drawCircle(sunPt, 7, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawCircle(sunPt, 3.5, Paint()..color = const Color(0xFFFFFBEB));
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter old) => old.progress != progress;
}
