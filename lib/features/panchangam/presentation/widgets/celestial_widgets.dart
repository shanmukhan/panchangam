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

/// Interactive visual Sky Arc showing **both** Sun (`సూర్య గమనం`) and Moon
/// (`చంద్ర గమనం`) East → West diurnal paths, with directional labels, arrowheads,
/// unmistakable radiant Sun & Moon emblems, live current-time sky positions on
/// **Today** (`isToday`), Solar Noon reference positions on past/future dates,
/// and direct tap/drag scrubbing along the arc to inspect any time of day.
class SunArcWidget extends StatefulWidget {
  const SunArcWidget({
    super.key,
    required this.astronomy,
    required this.timezoneId,
    required this.use24h,
    required this.languageMode,
    this.isToday = false,
  });

  final AstronomyDetails astronomy;
  final String timezoneId;
  final bool use24h;
  final LanguageDisplayMode languageMode;
  final bool isToday;

  /// Computes normalized diurnal Moon progress `[0..1]` (East → West) at
  /// [atUtc] if the Moon is above the horizon; returns `null` when below.
  static double? computeMoonProgress({
    required DateTime atUtc,
    required DateTime? moonriseUtc,
    required DateTime? moonsetUtc,
  }) {
    if (moonriseUtc == null && moonsetUtc == null) return null;
    const approxLunarHalfDayMs = 44700 * 1000;

    if (moonriseUtc != null && moonsetUtc != null) {
      if (!moonriseUtc.isAfter(moonsetUtc)) {
        if (!atUtc.isBefore(moonriseUtc) && !atUtc.isAfter(moonsetUtc)) {
          return (atUtc.difference(moonriseUtc).inMilliseconds /
                  math.max(1, moonsetUtc.difference(moonriseUtc).inMilliseconds))
              .clamp(0.0, 1.0);
        }
        return null;
      } else {
        if (!atUtc.isAfter(moonsetUtc)) {
          final remMs = moonsetUtc.difference(atUtc).inMilliseconds;
          if (remMs <= approxLunarHalfDayMs) {
            return (1.0 - remMs / approxLunarHalfDayMs).clamp(0.0, 1.0);
          }
          return null;
        }
        if (!atUtc.isBefore(moonriseUtc)) {
          final elapsedMs = atUtc.difference(moonriseUtc).inMilliseconds;
          if (elapsedMs <= approxLunarHalfDayMs) {
            return (elapsedMs / approxLunarHalfDayMs).clamp(0.0, 1.0);
          }
          return null;
        }
        return null;
      }
    }

    if (moonriseUtc != null && !atUtc.isBefore(moonriseUtc)) {
      final elapsedMs = atUtc.difference(moonriseUtc).inMilliseconds;
      if (elapsedMs <= approxLunarHalfDayMs) {
        return (elapsedMs / approxLunarHalfDayMs).clamp(0.0, 1.0);
      }
    }
    if (moonsetUtc != null && !atUtc.isAfter(moonsetUtc)) {
      final remMs = moonsetUtc.difference(atUtc).inMilliseconds;
      if (remMs <= approxLunarHalfDayMs) {
        return (1.0 - remMs / approxLunarHalfDayMs).clamp(0.0, 1.0);
      }
    }
    return null;
  }

  @override
  State<SunArcWidget> createState() => _SunArcWidgetState();
}

class _SunArcWidgetState extends State<SunArcWidget> {
  double? _scrubProgress;

  @override
  void didUpdateWidget(covariant SunArcWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.astronomy.sunrise.utcDateTime !=
        widget.astronomy.sunrise.utcDateTime) {
      _scrubProgress = null;
    }
  }

  void _updateScrub(double localX, double width) {
    const padX = 22.0;
    final usable = math.max(1.0, width - padX * 2);
    final t = ((localX - padX) / usable).clamp(0.0, 1.0);
    setState(() => _scrubProgress = t);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final languageMode = widget.languageMode;
    final pureTe = languageMode == LanguageDisplayMode.telugu;
    final astronomy = widget.astronomy;
    final sr = astronomy.sunrise.utcDateTime;
    final ss = astronomy.sunset.utcDateTime;
    final mr = astronomy.moonrise.utcDateTime;
    final ms = astronomy.moonset.utcDateTime;
    final isToday = widget.isToday;

    final solarNoonUtc = (sr != null && ss != null)
        ? sr.add(
            Duration(milliseconds: ss.difference(sr).inMilliseconds ~/ 2),
          )
        : null;

    double? sunProgress;
    bool sunBelowEast = false;
    bool sunBelowWest = false;
    double? moonProgress;
    DateTime? displayInstantUtc;
    bool isLiveNow = false;
    final isScrubbing = _scrubProgress != null && sr != null && ss != null;

    if (isScrubbing) {
      sunProgress = _scrubProgress!;
      displayInstantUtc = sr.add(
        Duration(
          milliseconds:
              (ss.difference(sr).inMilliseconds * sunProgress).round(),
        ),
      );
      moonProgress = SunArcWidget.computeMoonProgress(
        atUtc: displayInstantUtc,
        moonriseUtc: mr,
        moonsetUtc: ms,
      );
    } else if (isToday && sr != null && ss != null) {
      final nowUtc = DateTime.now().toUtc();
      displayInstantUtc = nowUtc;
      isLiveNow = true;
      if (!nowUtc.isBefore(sr) && !nowUtc.isAfter(ss)) {
        sunProgress = (nowUtc.difference(sr).inMilliseconds /
                math.max(1, ss.difference(sr).inMilliseconds))
            .clamp(0.0, 1.0);
      } else if (nowUtc.isBefore(sr)) {
        sunBelowEast = true;
      } else {
        sunBelowWest = true;
      }
      moonProgress = SunArcWidget.computeMoonProgress(
        atUtc: nowUtc,
        moonriseUtc: mr,
        moonsetUtc: ms,
      );
    } else if (solarNoonUtc != null) {
      // Past or future date: clearly show Sun at Solar Noon (0.5) & Moon's
      // real sky position at midday (or subtle transit marker if below horizon)
      sunProgress = 0.5;
      displayInstantUtc = solarNoonUtc;
      moonProgress = SunArcWidget.computeMoonProgress(
        atUtc: solarNoonUtc,
        moonriseUtc: mr,
        moonsetUtc: ms,
      );
    }

    final displayTimeStr = displayInstantUtc != null
        ? PanchangamFormatters.formatTime(
            displayInstantUtc,
            timezoneId: widget.timezoneId,
            use24h: widget.use24h,
            mode: languageMode,
          )
        : null;

    final srStr = PanchangamFormatters.formatHorizonEvent(
      astronomy.sunrise,
      timezoneId: widget.timezoneId,
      use24h: widget.use24h,
      mode: languageMode,
    );
    final ssStr = PanchangamFormatters.formatHorizonEvent(
      astronomy.sunset,
      timezoneId: widget.timezoneId,
      use24h: widget.use24h,
      mode: languageMode,
    );

    final eastLabel = switch (languageMode) {
      LanguageDisplayMode.telugu => 'తూర్పు →',
      LanguageDisplayMode.english => 'East →',
      LanguageDisplayMode.bilingual => 'తూర్పు · E →',
    };
    final westLabel = switch (languageMode) {
      LanguageDisplayMode.telugu => '→ పడమర',
      LanguageDisplayMode.english => '→ West',
      LanguageDisplayMode.bilingual => '→ పడమర · W',
    };

    final statusPillText = isScrubbing && displayTimeStr != null
        ? (pureTe ? 'సమయం: $displayTimeStr ↺' : 'Time: $displayTimeStr ↺')
        : isToday
            ? (sunProgress != null && displayTimeStr != null
                ? (pureTe ? 'ప్రస్తుతం · $displayTimeStr' : 'Live · $displayTimeStr')
                : (pureTe ? 'రాత్రి సమయం' : 'Nighttime'))
            : (displayTimeStr != null
                ? (pureTe ? 'మధ్యాహ్నం $displayTimeStr' : 'Noon $displayTimeStr')
                : null);

    return Column(
      children: [
        // Compact legend showing BOTH Sun & Moon paths + Live/Noon/Scrub indicator
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PathLegendChip(
                    color: const Color(0xFFEA580C),
                    isDashed: false,
                    label: pureTe ? 'సూర్యుడు' : 'Sun',
                  ),
                  const SizedBox(width: 10),
                  _PathLegendChip(
                    color: const Color(0xFF6366F1),
                    isDashed: true,
                    label: pureTe ? 'చంద్రుడు' : 'Moon',
                  ),
                ],
              ),
              if (statusPillText != null)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: isScrubbing
                      ? () => setState(() => _scrubProgress = null)
                      : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: ((isLiveNow && sunProgress != null) || isScrubbing
                              ? const Color(0xFFF59E0B)
                              : cs.surfaceContainerHighest)
                          .withValues(
                            alpha: (isLiveNow && sunProgress != null) ||
                                    isScrubbing
                                ? 0.20
                                : 0.7,
                          ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      statusPillText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: (isLiveNow && sunProgress != null) ||
                                    isScrubbing
                                ? cs.primary
                                : cs.onSurfaceVariant,
                          ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        LayoutBuilder(
          builder: (context, arcConstraints) {
            final arcW = arcConstraints.maxWidth;
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _updateScrub(d.localPosition.dx, arcW),
                onHorizontalDragUpdate: (d) =>
                    _updateScrub(d.localPosition.dx, arcW),
                child: SizedBox(
                  height: 108,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _SunMoonArcPainter(
                      isLiveOrScrub: isLiveNow || isScrubbing,
                      sunProgress: sunProgress,
                      sunBelowEast: sunBelowEast,
                      sunBelowWest: sunBelowWest,
                      moonProgress: moonProgress,
                      moonIllumination:
                          (astronomy.moonIlluminationPercent / 100.0)
                              .clamp(0.0, 1.0),
                      goldColor: PanchangamTheme.turmericGold,
                      horizonColor: cs.outlineVariant,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        // East → West Compass Direction Bar right along the horizon
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  eastLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFFEA580C),
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  pureTe ? 'దిశ →' : 'E → W',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontSize: 10.5,
                      ),
                ),
              ),
              Expanded(
                child: Text(
                  westLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFF6366F1),
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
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

class _PathLegendChip extends StatelessWidget {
  const _PathLegendChip({
    required this.color,
    required this.isDashed,
    required this.label,
  });

  final Color color;
  final bool isDashed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 16,
          height: 6,
          child: CustomPaint(
            painter: _SwatchLinePainter(color: color, isDashed: isDashed),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _SwatchLinePainter extends CustomPainter {
  const _SwatchLinePainter({required this.color, required this.isDashed});
  final Color color;
  final bool isDashed;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    if (!isDashed) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    } else {
      canvas.drawLine(Offset(0, y), Offset(5, y), p);
      canvas.drawLine(Offset(9, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(covariant _SwatchLinePainter old) =>
      old.color != color || old.isDashed != isDashed;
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

class _SunMoonArcPainter extends CustomPainter {
  const _SunMoonArcPainter({
    required this.isLiveOrScrub,
    required this.sunProgress,
    required this.sunBelowEast,
    required this.sunBelowWest,
    required this.moonProgress,
    required this.moonIllumination,
    required this.goldColor,
    required this.horizonColor,
  });

  final bool isLiveOrScrub;
  final double? sunProgress;
  final bool sunBelowEast;
  final bool sunBelowWest;
  final double? moonProgress;
  final double moonIllumination;
  final Color goldColor;
  final Color horizonColor;

  static Offset _quadPoint(Offset p0, Offset p1, Offset p2, double t) {
    final omt = 1.0 - t;
    return Offset(
      omt * omt * p0.dx + 2 * omt * t * p1.dx + t * t * p2.dx,
      omt * omt * p0.dy + 2 * omt * t * p1.dy + t * t * p2.dy,
    );
  }

  static double _quadAngle(Offset p0, Offset p1, Offset p2, double t) {
    final dx = 2 * (1 - t) * (p1.dx - p0.dx) + 2 * t * (p2.dx - p1.dx);
    final dy = 2 * (1 - t) * (p1.dy - p0.dy) + 2 * t * (p2.dy - p1.dy);
    return math.atan2(dy, dx);
  }

  void _drawChevron(Canvas canvas, Offset pt, double angle, Color color,
      {double len = 5.5}) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const spread = 0.58;
    final pA = Offset(
      pt.dx - len * math.cos(angle - spread),
      pt.dy - len * math.sin(angle - spread),
    );
    final pB = Offset(
      pt.dx - len * math.cos(angle + spread),
      pt.dy - len * math.sin(angle + spread),
    );
    final path = Path()
      ..moveTo(pA.dx, pA.dy)
      ..lineTo(pt.dx, pt.dy)
      ..lineTo(pB.dx, pB.dy);
    canvas.drawPath(path, paint);
  }

  void _drawSunEmblem(Canvas canvas, Offset center, {required bool radiant}) {
    final haloRadius = radiant ? 16.0 : 13.5;
    final coreRadius = radiant ? 7.2 : 6.4;
    final rayInner = coreRadius + 2.2;
    final rayOuter = coreRadius + (radiant ? 5.2 : 4.2);

    canvas.drawCircle(
      center,
      haloRadius,
      Paint()..color = goldColor.withValues(alpha: radiant ? 0.34 : 0.22),
    );

    // 8 crisp solar rays so the Sun is unmistakable on every date
    final rayPaint = Paint()
      ..color = const Color(0xFFEA580C).withValues(alpha: radiant ? 0.9 : 0.72)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        Offset(center.dx + rayInner * math.cos(a),
            center.dy + rayInner * math.sin(a)),
        Offset(center.dx + rayOuter * math.cos(a),
            center.dy + rayOuter * math.sin(a)),
        rayPaint,
      );
    }

    canvas.drawCircle(
      center,
      coreRadius,
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawCircle(
      center,
      coreRadius * 0.52,
      Paint()..color = const Color(0xFFFFFBEB),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 22.0;
    final baselineY = size.height - 16.0;
    final left = Offset(padX, baselineY);
    final right = Offset(size.width - padX, baselineY);
    final midX = size.width / 2;

    // 1. Horizon line
    final horizonPaint = Paint()
      ..color = horizonColor.withValues(alpha: 0.65)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(6, baselineY),
      Offset(size.width - 6, baselineY),
      horizonPaint,
    );

    // 2. Outer Solar Path (Solid Orange -> Gold -> Indigo)
    const sunPeakY = 20.0;
    final sunCtrl = Offset(midX, sunPeakY - (baselineY - sunPeakY) * 0.42);
    final sunArc = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(sunCtrl.dx, sunCtrl.dy, right.dx, right.dy);

    final sunFill = Path.from(sunArc)
      ..lineTo(right.dx, baselineY)
      ..lineTo(left.dx, baselineY)
      ..close();
    canvas.drawPath(
      sunFill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            goldColor.withValues(alpha: 0.22),
            goldColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTRB(left.dx, sunPeakY, right.dx, baselineY)),
    );

    canvas.drawPath(
      sunArc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(
          colors: [
            const Color(0xFFEA580C),
            goldColor,
            const Color(0xFF6366F1),
          ],
        ).createShader(Rect.fromLTRB(left.dx, sunPeakY, right.dx, baselineY)),
    );

    // Directional East -> West chevrons on Solar Path
    for (final arrowT in const [0.25, 0.75]) {
      final pt = _quadPoint(left, sunCtrl, right, arrowT);
      final ang = _quadAngle(left, sunCtrl, right, arrowT);
      _drawChevron(
        canvas,
        pt,
        ang,
        arrowT < 0.5 ? const Color(0xFFD97706) : const Color(0xFF6366F1),
      );
    }

    // 3. Inner Lunar Path (Dashed Indigo-Silver curve, East -> West)
    const moonPeakY = 44.0;
    final moonLeft = Offset(padX + 12, baselineY);
    final moonRight = Offset(size.width - padX - 12, baselineY);
    final moonCtrl = Offset(midX, moonPeakY - (baselineY - moonPeakY) * 0.38);
    final moonDashPaint = Paint()
      ..color = const Color(0xFF6366F1).withValues(alpha: 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    const segments = 26;
    for (var i = 0; i < segments; i += 2) {
      final t0 = i / segments;
      final t1 = math.min(1.0, (i + 1) / segments);
      final a = _quadPoint(moonLeft, moonCtrl, moonRight, t0);
      final b = _quadPoint(moonLeft, moonCtrl, moonRight, t1);
      canvas.drawLine(a, b, moonDashPaint);
    }

    // Directional East -> West chevron on Lunar Path
    final moonArrowPt = _quadPoint(moonLeft, moonCtrl, moonRight, 0.50);
    final moonArrowAng = _quadAngle(moonLeft, moonCtrl, moonRight, 0.50);
    _drawChevron(
      canvas,
      moonArrowPt,
      moonArrowAng,
      const Color(0xFF6366F1).withValues(alpha: 0.75),
      len: 4.5,
    );

    // Horizon sunrise & sunset endpoints
    canvas.drawCircle(left, 4.2, Paint()..color = const Color(0xFFEA580C));
    canvas.drawCircle(right, 4.2, Paint()..color = const Color(0xFF6366F1));

    // 4. Sun Position Emblem (Live on Today, Scrubbed time, or Solar Noon on other days)
    if (sunProgress != null) {
      final sunPt = _quadPoint(left, sunCtrl, right, sunProgress!);
      _drawSunEmblem(canvas, sunPt, radiant: isLiveOrScrub);
    } else if (sunBelowEast || sunBelowWest) {
      final nightPt = sunBelowEast
          ? Offset(left.dx - 6, baselineY + 8)
          : Offset(right.dx + 6, baselineY + 8);
      canvas.drawCircle(
        nightPt,
        6.0,
        Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.45),
      );
    }

    // 5. Moon Position Emblem whenever Moon is above horizon at the shown time
    if (moonProgress != null) {
      final moonPt = _quadPoint(moonLeft, moonCtrl, moonRight, moonProgress!);
      canvas.drawCircle(
        moonPt,
        11.0,
        Paint()..color = const Color(0xFF6366F1).withValues(alpha: 0.26),
      );
      canvas.drawCircle(
        moonPt,
        5.8,
        Paint()
          ..color = Color.lerp(
            const Color(0xFFCBD5E1),
            const Color(0xFFFDE68A),
            moonIllumination,
          )!,
      );
      canvas.drawCircle(
        moonPt,
        5.8,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = const Color(0xFF4338CA),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SunMoonArcPainter old) =>
      old.isLiveOrScrub != isLiveOrScrub ||
      old.sunProgress != sunProgress ||
      old.sunBelowEast != sunBelowEast ||
      old.sunBelowWest != sunBelowWest ||
      old.moonProgress != moonProgress;
}
