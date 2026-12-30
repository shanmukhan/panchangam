import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tier-1 primary section card with standardized radius, hairline border,
/// and consistent internal spacing across Light & Dark themes.
class PanchangamCard extends StatelessWidget {
  const PanchangamCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(PanchangamSpacing.md),
    this.backgroundColor,
    this.borderColor,
    this.radius = PanchangamRadii.lg,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? cs.outlineVariant,
          width: 1,
        ),
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Standardized section card header with icon, Telugu/English title,
/// and optional trailing badge or action widget.
class PanchangamSectionHeader extends StatelessWidget {
  const PanchangamSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
    this.iconColor,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 19, color: iconColor ?? cs.primary),
        const SizedBox(width: PanchangamSpacing.xs),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: PanchangamSpacing.xs),
          trailing!,
        ],
      ],
    );
  }
}

/// Tier-2 inner info tile used for At-a-Glance metrics, Moon/Sun Rashis,
/// and compact timing summary blocks.
class PanchangamInfoTile extends StatelessWidget {
  const PanchangamInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.subtitle,
    this.accentColor,
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subtitle;
  final Color? accentColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = accentColor ?? cs.primary;
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor ?? cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(PanchangamRadii.sm),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: accentColor ?? cs.onSurface,
              fontFeatures: PanchangamTypography.tabular,
              height: 1.3,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 1),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: cs.onSurfaceVariant,
                height: 1.25,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(PanchangamRadii.sm),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// Compact semantic capsule badge (e.g., `ప్రస్తుతం · Now`, `క్షయ`, `అధిక`,
/// `Verified`) with optional pulsing/solid live indicator dot.
class PanchangamStatusPill extends StatelessWidget {
  const PanchangamStatusPill({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.borderColor,
    this.showLiveDot = false,
    this.fontSize = 10.5,
  });

  final String label;
  final Color foreground;
  final Color background;
  final Color? borderColor;
  final bool showLiveDot;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(PanchangamRadii.pill),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showLiveDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: foreground,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Crisp vector lunar disc replacing OS `🌕` / `🌑` emoji across the Calendar
/// grid, legend, and companion panels so Pournami & Amavasya stay crystal-clear
/// on both Light Alabaster and Dark Midnight Indigo surfaces.
class LunarDiscIcon extends StatelessWidget {
  const LunarDiscIcon.pournami({
    super.key,
    this.size = 12,
  }) : isPournami = true;

  const LunarDiscIcon.amavasya({
    super.key,
    this.size = 12,
  }) : isPournami = false;

  final bool isPournami;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pc = context.panchangamColors;
    return Semantics(
      label: isPournami ? 'Pournami' : 'Amavasya',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _LunarDiscPainter(
            isPournami: isPournami,
            pournamiDisc: pc.pournamiDisc,
            pournamiGlow: pc.pournamiGlow,
            amavasyaRing: pc.amavasyaRing,
            amavasyaFill: pc.amavasyaFill,
          ),
        ),
      ),
    );
  }
}

class _LunarDiscPainter extends CustomPainter {
  const _LunarDiscPainter({
    required this.isPournami,
    required this.pournamiDisc,
    required this.pournamiGlow,
    required this.amavasyaRing,
    required this.amavasyaFill,
  });

  final bool isPournami;
  final Color pournamiDisc;
  final Color pournamiGlow;
  final Color amavasyaRing;
  final Color amavasyaFill;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    if (isPournami) {
      // Soft halo + luminous full-moon disc
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = pournamiGlow,
      );
      canvas.drawCircle(
        center,
        radius * 0.78,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.25, -0.25),
            colors: [
              const Color(0xFFFFF8DC),
              pournamiDisc,
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius * 0.78)),
      );
    } else {
      // High-contrast dark core with crisp silver-slate eclipse ring
      canvas.drawCircle(
        center,
        radius * 0.82,
        Paint()..color = amavasyaFill,
      );
      canvas.drawCircle(
        center,
        radius * 0.82,
        Paint()
          ..color = amavasyaRing
          ..style = PaintingStyle.stroke
          ..strokeWidth = (size.shortestSide * 0.14).clamp(1.2, 2.0),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LunarDiscPainter old) =>
      old.isPournami != isPournami ||
      old.pournamiDisc != pournamiDisc ||
      old.amavasyaRing != amavasyaRing;
}

/// Pure-Flutter animated shimmer skeleton list (zero third-party packages)
/// shown while 365-day Festival or Holiday schedules compute on cold load.
class PanchangamSkeletonList extends StatefulWidget {
  const PanchangamSkeletonList({
    super.key,
    this.itemCount = 6,
    this.caption,
  });

  final int itemCount;
  final String? caption;

  @override
  State<PanchangamSkeletonList> createState() => _PanchangamSkeletonListState();
}

class _PanchangamSkeletonListState extends State<PanchangamSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pc = context.panchangamColors;
    final cs = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final pulseColor = Color.lerp(
          pc.shimmerBase,
          pc.shimmerHighlight,
          Curves.easeInOut.transform(_controller.value),
        )!;

        return ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (widget.caption != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.caption!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            for (var i = 0; i < widget.itemCount; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(PanchangamRadii.md),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: pulseColor,
                        borderRadius: BorderRadius.circular(PanchangamRadii.sm),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 14,
                            width: i.isEven ? 170 : 140,
                            decoration: BoxDecoration(
                              color: pulseColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            height: 11,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: pulseColor.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            height: 10,
                            width: 120,
                            decoration: BoxDecoration(
                              color: pulseColor.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
