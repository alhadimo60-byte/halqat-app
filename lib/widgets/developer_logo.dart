import 'package:flutter/material.dart';

/// Hexagon custom painter reproducing H.Alhadi's personal developer brand logo,
/// themed to match the Quranic / Emerald Green palette of the app.
class HAlhadiHexagonPainter extends CustomPainter {
  final Color primaryAccent;
  final Color secondaryAccent;
  final Color hStemColor;

  const HAlhadiHexagonPainter({
    this.primaryAccent = const Color(0xFF10B981), // Vibrant Emerald
    this.secondaryAccent = const Color(0xFF34D399), // Mint Accent
    this.hStemColor = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Radius R from center to top vertex
    final r = h / 2 - 2;
    final hexWidthHalf = r * 0.866025; // r * sqrt(3) / 2

    // Hexagon path (pointed top and bottom, vertical left and right edges)
    final hexPath = Path()
      ..moveTo(cx, cy - r) // Top vertex
      ..lineTo(cx + hexWidthHalf, cy - r * 0.5) // Upper right
      ..lineTo(cx + hexWidthHalf, cy + r * 0.5) // Lower right
      ..lineTo(cx, cy + r) // Bottom vertex
      ..lineTo(cx - hexWidthHalf, cy + r * 0.5) // Lower left
      ..lineTo(cx - hexWidthHalf, cy - r * 0.5) // Upper left
      ..close();

    // 1. Draw Hexagon Outline with Emerald/Mint Gradient
    final strokeWidth = (w * 0.075).clamp(2.0, 3.2);
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          secondaryAccent,
          primaryAccent,
          const Color(0xFF047857),
        ],
      ).createShader(Rect.fromLTWH(cx - hexWidthHalf, cy - r, hexWidthHalf * 2, r * 2));

    canvas.drawPath(hexPath, borderPaint);

    // 2. Code Brackets < and >
    final bracketPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.045).clamp(1.4, 2.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = primaryAccent;

    final bracketH = r * 0.20;
    final bracketW = r * 0.12;
    final bracketSpacing = hexWidthHalf * 0.74;

    // Left bracket <
    final leftBracketPath = Path()
      ..moveTo(cx - bracketSpacing + bracketW, cy - bracketH)
      ..lineTo(cx - bracketSpacing - bracketW, cy)
      ..lineTo(cx - bracketSpacing + bracketW, cy + bracketH);
    canvas.drawPath(leftBracketPath, bracketPaint);

    // Right bracket >
    final rightBracketPath = Path()
      ..moveTo(cx + bracketSpacing - bracketW, cy - bracketH)
      ..lineTo(cx + bracketSpacing + bracketW, cy)
      ..lineTo(cx + bracketSpacing - bracketW, cy + bracketH);
    canvas.drawPath(rightBracketPath, bracketPaint);

    // 3. Letter "H": Vertical Stems
    final stemHalfW = (w * 0.095).clamp(2.8, 4.4);
    final stemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stemHalfW
      ..strokeCap = StrokeCap.round
      ..color = hStemColor;

    final stemOffset = r * 0.32;
    final stemTop = cy - r * 0.50;
    final stemBottom = cy + r * 0.50;

    // Left vertical stem
    canvas.drawLine(
      Offset(cx - stemOffset, stemTop),
      Offset(cx - stemOffset, stemBottom),
      stemPaint,
    );

    // Right vertical stem
    canvas.drawLine(
      Offset(cx + stemOffset, stemTop),
      Offset(cx + stemOffset, stemBottom),
      stemPaint,
    );

    // 4. Slanted Crossbar of "H" (lower on left, higher on right)
    final crossbarPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stemHalfW * 0.95
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          primaryAccent,
          secondaryAccent,
        ],
      ).createShader(
        Rect.fromLTRB(cx - stemOffset, cy - r * 0.3, cx + stemOffset, cy + r * 0.3),
      );

    final crossbarSlant = r * 0.18;
    canvas.drawLine(
      Offset(cx - stemOffset, cy + crossbarSlant),
      Offset(cx + stemOffset, cy - crossbarSlant),
      crossbarPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Developer badge replicating the exact "H.Alhadi FULL-STACK DEVELOPER"
/// capsule brand logo, harmonized with the app's Islamic Emerald theme.
class DeveloperLogo extends StatelessWidget {
  const DeveloperLogo({
    super.key,
    this.onDarkBackground = false,
    this.compact = false,
  });

  final bool onDarkBackground;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double iconSize = compact ? 36 : 46;
    final double titleFontSize = compact ? 16 : 20;
    final double subFontSize = compact ? 8.5 : 10;
    final double horizontalPadding = compact ? 12 : 18;
    final double verticalPadding = compact ? 6 : 9;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: verticalPadding,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF041F1A), // Deep dark emerald obsidian capsule
          borderRadius: BorderRadius.circular(40), // Stadium pill shape
          border: Border.all(
            color: const Color(0xFF10B981).withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF047857).withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Hexagon Icon
            SizedBox(
              width: iconSize,
              height: iconSize,
              child: const CustomPaint(
                painter: HAlhadiHexagonPainter(
                  primaryAccent: Color(0xFF10B981),
                  secondaryAccent: Color(0xFF34D399),
                  hStemColor: Colors.white,
                ),
              ),
            ),
            SizedBox(width: compact ? 10 : 14),

            // Typography: H.Alhadi_ / FULL-STACK DEVELOPER
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'H.Alhadi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                      height: 1.1,
                    ),
                    children: const [
                      TextSpan(
                        text: '_',
                        style: TextStyle(
                          color: Color(0xFF10B981),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? 2 : 3),
                Text(
                  'FULL-STACK DEVELOPER',
                  style: TextStyle(
                    color: const Color(0xFFA7F3D0).withValues(alpha: 0.85),
                    fontSize: subFontSize,
                    fontWeight: FontWeight.w700,
                    letterSpacing: compact ? 1.4 : 1.8,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
