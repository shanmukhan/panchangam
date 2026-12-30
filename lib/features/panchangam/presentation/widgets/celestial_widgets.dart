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
      ).createShader(
        Rect.fromCircle(center: center, radius: size.shortestSide * 0.55),
      );
    canvas.drawCircle(center, size.shortestSide * 0.55, glowPaint);

    // Dark side of the lunar disc
    final darkPaint = Paint()..color = const Color(0xFF1F263D);
    canvas.drawCircle(center, radius, darkPaint);

    // Clip to moon circle to paint accurate lit terminator
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );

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
      final k = 2.0 * illumination - 1.0;
      final terminatorRx = radius * k.abs();
      final path = Path();
      if (isWaxing) {
        path.arcTo(
          Rect.fromCircle(center: center, radius: radius),
          -math.pi / 2,
          math.pi,
          false,
        );
        if (k >= 0) {
          path.arcTo(
            Rect.fromCenter(
              center: center,
              width: terminatorRx * 2,
              height: radius * 2,
            ),
            math.pi / 2,
            math.pi,
            false,
          );
        } else {
          path.arcTo(
            Rect.fromCenter(
              center: center,
              width: terminatorRx * 2,
              height: radius * 2,
            ),
            math.pi / 2,
            -math.pi,
            false,
          );
        }
      } else {
        path.arcTo(
          Rect.fromCircle(center: center, radius: radius),
          math.pi / 2,
          math.pi,
          false,
        );
        if (k >= 0) {
          path.arcTo(
            Rect.fromCenter(
              center: center,
              width: terminatorRx * 2,
              height: radius * 2,
            ),
            -math.pi / 2,
            math.pi,
            false,
          );
        } else {
          path.arcTo(
            Rect.fromCenter(
              center: center,
              width: terminatorRx * 2,
              height: radius * 2,
            ),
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
    canvas.drawCircle(
      center + Offset(-radius * 0.25, -radius * 0.18),
      radius * 0.14,
      craterPaint,
    );
    canvas.drawCircle(
      center + Offset(radius * 0.22, radius * 0.20),
      radius * 0.10,
      craterPaint,
    );
    canvas.drawCircle(
      center + Offset(radius * 0.12, -radius * 0.32),
      radius * 0.08,
      craterPaint,
    );

    canvas.restore();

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

/// Computed snapshot of the Sun's annual North ↔ East ↔ South sunrise position
/// and 6-month travel direction along the Eastern horizon for a given date & latitude.
class EasternHorizonSolarMigration {
  const EasternHorizonSolarMigration({
    required this.declinationDeg,
    required this.sunriseAzimuthDeg,
    required this.offsetFromEastDeg,
    required this.trackOffsetNeg1ToPos1,
    required this.movingNorthward,
    required this.journeyPercent,
  });

  /// Apparent solar declination `δ` in `[-23.44°, +23.44°]` (`+` North, `-` South).
  final double declinationDeg;

  /// Compass azimuth of Sunrise in degrees (`0° = North, 90° = Due East, 180° = South`).
  final double sunriseAzimuthDeg;

  /// Signed angular offset along Eastern horizon from Due East (`+` North of East, `-` South of East).
  final double offsetFromEastDeg;

  /// Normalized horizontal coordinate on the Facing-East diagram:
  /// `-1.0` = North extreme (left, ~Jun 21), `0.0` = Due East (center, Mar 20 / Sep 23),
  /// `+1.0` = South extreme (right, ~Dec 21).
  final double trackOffsetNeg1ToPos1;

  /// `true` when Sun's rising point is traveling **South → North** (~Dec 21 → ~Jun 21);
  /// `false` when traveling **North → South** (~Jun 21 → ~Dec 21).
  final bool movingNorthward;

  /// Percentage `[0..100]` completed of the current 6-month directional leg
  /// (Solstice to Solstice along the ecliptic).
  final double journeyPercent;

  static EasternHorizonSolarMigration compute({
    required double sunTropicalLonDeg,
    required double latitudeDeg,
  }) {
    const obliquityDeg = 23.436;
    const deg2rad = math.pi / 180.0;
    const rad2deg = 180.0 / math.pi;

    final lonNorm = ((sunTropicalLonDeg % 360.0) + 360.0) % 360.0;
    final lonRad = lonNorm * deg2rad;
    const epsRad = obliquityDeg * deg2rad;

    final sinDec = math.sin(epsRad) * math.sin(lonRad);
    final decDeg = math.asin(sinDec.clamp(-1.0, 1.0)) * rad2deg;

    // Observer sunrise azimuth cos(A) = sin(δ) / cos(φ) (clamped safely for polar latitudes)
    final cosLat = math.max(0.08, math.cos(latitudeDeg.abs() * deg2rad));
    final cosAz = (sinDec / cosLat).clamp(-1.0, 1.0);
    final azDeg = math.acos(cosAz) * rad2deg; // 0..180, 90 = Due East
    final offsetFromEast = 90.0 - azDeg; // + North of East, - South of East

    // Facing East: Left (-1) = North (+23.44°), Center (0) = Due East (0°), Right (+1) = South (-23.44°)
    final trackOffset = (-math.sin(lonRad)).clamp(-1.0, 1.0);

    // Derivative dδ/dλ ∝ cos(λ_trop):
    // - λ in [90°, 270°): cos(λ) < 0 -> moving North -> South (Southward)
    // - λ in [270°, 360°) U [0°, 90°): cos(λ) >= 0 -> moving South -> North (Northward)
    final movingNorthward = lonNorm < 90.0 || lonNorm >= 270.0;

    final legDeg = movingNorthward
        ? (lonNorm >= 270.0 ? lonNorm - 270.0 : lonNorm + 90.0)
        : (lonNorm - 90.0);
    final journeyPct = ((legDeg / 180.0) * 100.0).clamp(0.0, 100.0);

    return EasternHorizonSolarMigration(
      declinationDeg: decDeg,
      sunriseAzimuthDeg: azDeg,
      offsetFromEastDeg: offsetFromEast,
      trackOffsetNeg1ToPos1: trackOffset,
      movingNorthward: movingNorthward,
      journeyPercent: journeyPct,
    );
  }
}

/// Visualizes the Sun's annual 6-month **North ↔ East ↔ South** sunrise position
/// and travel direction along the **Eastern Horizon** for the selected date &
/// location, paired with daily Sunrise, Daylight (`దినమానం`), and Sunset timings.
class SunArcWidget extends StatelessWidget {
  const SunArcWidget({
    super.key,
    required this.astronomy,
    required this.timezoneId,
    required this.use24h,
    required this.languageMode,
    this.latitudeDeg = 17.3850,
    this.isToday = false,
  });

  final AstronomyDetails astronomy;
  final String timezoneId;
  final bool use24h;
  final LanguageDisplayMode languageMode;
  final double latitudeDeg;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final pureTe = languageMode == LanguageDisplayMode.telugu;
    final onlyEn = languageMode == LanguageDisplayMode.english;

    final mig = EasternHorizonSolarMigration.compute(
      sunTropicalLonDeg: astronomy.sunTropicalLonDeg,
      latitudeDeg: latitudeDeg,
    );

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

    final headerLabel = switch (languageMode) {
      LanguageDisplayMode.telugu => 'తూర్పు క్షితిజంపై సూర్యోదయ స్థానం',
      LanguageDisplayMode.english => 'Eastern Horizon Sunrise Position',
      LanguageDisplayMode.bilingual =>
        'తూర్పు క్షితిజ సూర్యోదయ స్థానం · Eastern Horizon',
    };

    final directionBadge = mig.movingNorthward
        ? switch (languageMode) {
            LanguageDisplayMode.telugu => '← ఉత్తరం వైపు (దక్షిణం → ఉత్తరం)',
            LanguageDisplayMode.english => '← To North (South → North)',
            LanguageDisplayMode.bilingual => '← ఉత్తరం వైపు · South → North',
          }
        : switch (languageMode) {
            LanguageDisplayMode.telugu => 'దక్షిణం వైపు → (ఉత్తరం → దక్షిణం)',
            LanguageDisplayMode.english => 'To South → (North → South)',
            LanguageDisplayMode.bilingual => 'దక్షిణం వైపు → · North → South',
          };

    final absOff = mig.offsetFromEastDeg.abs().toStringAsFixed(1);
    final azStr = mig.sunriseAzimuthDeg.toStringAsFixed(1);
    final decSign = mig.declinationDeg >= 0 ? '+' : '−';
    final decAbs = mig.declinationDeg.abs().toStringAsFixed(1);

    final String positionSummary;
    if (mig.offsetFromEastDeg.abs() < 0.25) {
      positionSummary = onlyEn
          ? 'Due East Sunrise (Az $azStr° · δ 0.0°)'
          : 'సరిగ్గా తూర్పున సూర్యోదయం ($azStr° · క్రాంతి 0.0°)';
    } else if (mig.offsetFromEastDeg > 0) {
      positionSummary = onlyEn
          ? '$absOff° North of East (NE Az $azStr° · δ $decSign$decAbs°)'
          : 'తూర్పుకు $absOff° ఉత్తరంగా (ఈశాన్యం $azStr° · క్రాంతి $decSign$decAbs°)';
    } else {
      positionSummary = onlyEn
          ? '$absOff° South of East (SE Az $azStr° · δ $decSign$decAbs°)'
          : 'తూర్పుకు $absOff° దక్షిణంగా (ఆగ్నేయం $azStr° · క్రాంతి $decSign$decAbs°)';
    }

    final pc = context.panchangamColors;
    final directionAccent =
        mig.movingNorthward ? pc.horizonNorthFg : pc.horizonSouthFg;
    final directionBg =
        mig.movingNorthward ? pc.horizonNorthBg : pc.horizonSouthBg;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Header + 6-Month Direction Badge
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            Text(
              headerLabel,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: directionBg,
                borderRadius: BorderRadius.circular(PanchangamRadii.pill),
                border: Border.all(
                  color: directionAccent.withValues(alpha: 0.42),
                ),
              ),
              child: Text(
                directionBadge,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: directionAccent,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // 2. Facing-East Horizon Track: North (Left) <-> Due East (Center) <-> South (Right)
        Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(PanchangamRadii.md),
            border: Border.all(
              color: cs.outlineVariant.withValues(alpha: 0.7),
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 78,
                width: double.infinity,
                child: CustomPaint(
                  painter: _EasternHorizonMigrationPainter(
                    trackOffset: mig.trackOffsetNeg1ToPos1,
                    movingNorthward: mig.movingNorthward,
                    goldColor: PanchangamTheme.turmericGold,
                    directionAccent: directionAccent,
                    axisColor: cs.outlineVariant,
                    labelColor: cs.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              // North <- Due East -> South Horizon Labels (Facing East)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pureTe
                              ? '← ఉత్తరం (ఈశాన్యం)'
                              : (onlyEn ? '← North (NE)' : '← ఉత్తరం · North'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: pc.horizonNorthFg,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        Text(
                          pureTe ? '~21 జూన్ (+23.4°)' : '~Jun 21 (+23.4°)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color: cs.onSurfaceVariant,
                                    fontFeatures: PanchangamTypography.tabular,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Text(
                          pureTe
                              ? 'సరిగ్గా తూర్పు'
                              : (onlyEn ? 'Due East' : 'తూర్పు · East'),
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: cs.onSurface,
                                  ),
                        ),
                        Text(
                          pureTe ? '90° (0° క్రాంతి)' : '90° (Equinox)',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color: cs.onSurfaceVariant,
                                    fontFeatures: PanchangamTypography.tabular,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          pureTe
                              ? 'దక్షిణం (ఆగ్నేయం) →'
                              : (onlyEn ? 'South (SE) →' : 'దక్షిణం · South →'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: pc.horizonSouthFg,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        Text(
                          pureTe ? '~21 డిసెం (−23.4°)' : '~Dec 21 (−23.4°)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color: cs.onSurfaceVariant,
                                    fontFeatures: PanchangamTypography.tabular,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              // Exact numerical position pill for this date & location
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: cs.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  positionSummary,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                        fontFeatures: PanchangamTypography.tabular,
                      ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 10),
        // 3. Daily Sunrise · Daylight (Dinamana) · Sunset Metrics
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _HorizonMetric(
                icon: Icons.wb_twilight_rounded,
                iconColor: const Color(0xFFEA580C),
                label: PanchangamFormatters.primaryText(
                  'సూర్యోదయం',
                  'Sunrise',
                  languageMode,
                ),
                subLabel: PanchangamFormatters.secondaryText(
                  'సూర్యోదయం',
                  'Sunrise',
                  languageMode,
                ),
                value: srStr,
              ),
            ),
            if (astronomy.dinamana != null)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      PanchangamFormatters.primaryText(
                        'దినమానం',
                        'Daylight',
                        languageMode,
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: cs.onSurfaceVariant),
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
                label: PanchangamFormatters.primaryText(
                  'సూర్యాస్తమయం',
                  'Sunset',
                  languageMode,
                ),
                subLabel: PanchangamFormatters.secondaryText(
                  'సూర్యాస్తమయం',
                  'Sunset',
                  languageMode,
                ),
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
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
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
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: cs.onSurfaceVariant),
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
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: PanchangamTypography.tabular,
              ),
        ),
      ],
    );
  }
}

class _EasternHorizonMigrationPainter extends CustomPainter {
  const _EasternHorizonMigrationPainter({
    required this.trackOffset,
    required this.movingNorthward,
    required this.goldColor,
    required this.directionAccent,
    required this.axisColor,
    required this.labelColor,
  });

  final double trackOffset; // -1.0 (North / Left) .. 0.0 (Due East) .. +1.0 (South / Right)
  final bool movingNorthward; // true -> arrow points Left (toward North); false -> arrow points Right (toward South)
  final Color goldColor;
  final Color directionAccent;
  final Color axisColor;
  final Color labelColor;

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

  void _drawChevron(
    Canvas canvas,
    Offset pt,
    double angle,
    Color color, {
    double len = 5.5,
    double strokeWidth = 2.0,
  }) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    const spread = 0.60;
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

  @override
  void paint(Canvas canvas, Size size) {
    const padX = 24.0;
    final horizonY = size.height - 14.0;
    final left = Offset(padX, horizonY); // North extreme (+23.4°)
    final right = Offset(size.width - padX, horizonY); // South extreme (-23.4°)
    final midX = size.width / 2;
    const apexY = 22.0;
    final ctrl = Offset(midX, apexY - (horizonY - apexY) * 0.28);

    // 1. Eastern Horizon baseline
    canvas.drawLine(
      Offset(10, horizonY),
      Offset(size.width - 10, horizonY),
      Paint()
        ..color = axisColor.withValues(alpha: 0.75)
        ..strokeWidth = 1.4,
    );

    // 2. Center Due-East (90° / Equinox) vertical reference dashed guide
    final centerArcPt = _quadPoint(left, ctrl, right, 0.5);
    final dashPaint = Paint()
      ..color = labelColor.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    for (double y = centerArcPt.dy + 3; y < horizonY; y += 5) {
      canvas.drawLine(
        Offset(midX, y),
        Offset(midX, math.min(horizonY, y + 2.8)),
        dashPaint,
      );
    }

    // 3. Panoramic North <-> East <-> South Sunrise Migration Arc
    final trackArc = Path()
      ..moveTo(left.dx, left.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, right.dx, right.dy);

    final fillPath = Path.from(trackArc)
      ..lineTo(right.dx, horizonY)
      ..lineTo(left.dx, horizonY)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            goldColor.withValues(alpha: 0.20),
            goldColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTRB(left.dx, apexY, right.dx, horizonY)),
    );

    canvas.drawPath(
      trackArc,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          colors: [
            Color(0xFF0D9488), // North (Teal)
            Color(0xFFF59E0B), // Due East (Gold)
            Color(0xFFC2410C), // South (Kumkuma-Saffron)
          ],
        ).createShader(Rect.fromLTRB(left.dx, apexY, right.dx, horizonY)),
    );

    // 4. Directional chevrons along the track showing 6-month travel direction
    for (final cT in const [0.22, 0.50, 0.78]) {
      final pt = _quadPoint(left, ctrl, right, cT);
      var tangent = _quadAngle(left, ctrl, right, cT);
      if (movingNorthward) {
        // Flip arrow 180° so chevrons point Right -> Left (South -> North)
        tangent += math.pi;
      }
      _drawChevron(
        canvas,
        pt,
        tangent,
        directionAccent.withValues(alpha: 0.72),
        len: 5.0,
        strokeWidth: 1.9,
      );
    }

    // 5. Landmark endpoint dots: North (left), Due East (center), South (right)
    canvas.drawCircle(left, 4.8, Paint()..color = const Color(0xFF0D9488));
    canvas.drawCircle(
      Offset(midX, horizonY),
      3.6,
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawCircle(right, 4.8, Paint()..color = const Color(0xFFC2410C));

    // 6. Sun Position on this Date: map [-1..+1] -> [0..1]
    final sunT = ((trackOffset + 1.0) / 2.0).clamp(0.0, 1.0);
    final sunPt = _quadPoint(left, ctrl, right, sunT);

    // Vertical drop-line from Sun to the Eastern Horizon baseline
    canvas.drawLine(
      Offset(sunPt.dx, sunPt.dy + 9),
      Offset(sunPt.dx, horizonY),
      Paint()
        ..color = const Color(0xFFEA580C).withValues(alpha: 0.45)
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(
      Offset(sunPt.dx, horizonY),
      3.2,
      Paint()..color = const Color(0xFFEA580C),
    );

    // Bold directional motion vector arrow extending right out of the Sun orb!
    var sunDirAngle = _quadAngle(left, ctrl, right, sunT);
    if (movingNorthward) {
      sunDirAngle += math.pi;
    }
    // Keep arrow inside track bounds when right at Solstice turnarounds
    final canDrawLeadArrow =
        (movingNorthward && sunT > 0.08) || (!movingNorthward && sunT < 0.92);
    if (canDrawLeadArrow) {
      final arrowStart = Offset(
        sunPt.dx + 12.5 * math.cos(sunDirAngle),
        sunPt.dy + 12.5 * math.sin(sunDirAngle),
      );
      final arrowTip = Offset(
        sunPt.dx + 24.0 * math.cos(sunDirAngle),
        sunPt.dy + 24.0 * math.sin(sunDirAngle),
      );
      canvas.drawLine(
        arrowStart,
        arrowTip,
        Paint()
          ..color = directionAccent
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
      _drawChevron(
        canvas,
        arrowTip,
        sunDirAngle,
        directionAccent,
        len: 6.0,
        strokeWidth: 2.5,
      );
    }

    // Radiant 8-rayed Golden Sun Emblem
    canvas.drawCircle(
      sunPt,
      16.0,
      Paint()..color = goldColor.withValues(alpha: 0.34),
    );
    final rayPaint = Paint()
      ..color = const Color(0xFFEA580C)
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawLine(
        Offset(sunPt.dx + 9.2 * math.cos(a), sunPt.dy + 9.2 * math.sin(a)),
        Offset(sunPt.dx + 12.5 * math.cos(a), sunPt.dy + 12.5 * math.sin(a)),
        rayPaint,
      );
    }
    canvas.drawCircle(
      sunPt,
      7.2,
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawCircle(
      sunPt,
      3.8,
      Paint()..color = const Color(0xFFFFFBEB),
    );
  }

  @override
  bool shouldRepaint(covariant _EasternHorizonMigrationPainter old) =>
      old.trackOffset != trackOffset ||
      old.movingNorthward != movingNorthward ||
      old.directionAccent != directionAccent;
}
