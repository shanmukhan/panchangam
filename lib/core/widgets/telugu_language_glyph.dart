import 'package:flutter/material.dart';

/// Custom Telugu `'అ'` script glyph replacing Material's CJK `Icons.translate`
/// (`文A`) so language controls look unmistakably Telugu.
class TeluguLanguageGlyph extends StatelessWidget {
  const TeluguLanguageGlyph({
    super.key,
    this.size = 20,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fg.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(color: fg.withValues(alpha: 0.38), width: 1),
      ),
      child: Text(
        'అ',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: fg,
          fontSize: size * 0.66,
          fontWeight: FontWeight.w800,
          height: 1.05,
        ),
      ),
    );
  }
}
