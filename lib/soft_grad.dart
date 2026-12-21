import 'package:flutter/material.dart';

/// «النعّم» — التدرج الناعم بتاع جمناي (اتعمل في أبلكيشن واتساب، ماركو ٢١/١٢).
/// طبقتين: تدرج خطي رأسي ١٣ وقفة، وفوقه مسحة شعاعية بيضاوية.
/// القيم بالنص من ماركو، مش تقدير.
class SoftGradBackground extends StatelessWidget {
  const SoftGradBackground({super.key});

  static const List<double> stops = [
    0, .47, .52, .58, .64, .69, .73, .77, .81, .85, .90, .94, 1,
  ];
  static const List<Color> colors = [
    Color(0xFF000000),
    Color(0xFF000000),
    Color(0xFF000104),
    Color(0xFF010206),
    Color(0xFF01040C),
    Color(0xFF040612),
    Color(0xFF040A18),
    Color(0xFF080F29),
    Color(0xFF0C153C),
    Color(0xFF101E4F),
    Color(0xFF12235B),
    Color(0xFF14245F),
    Color(0xFF13235C),
  ];

  /// المسحة: rgba(30,56,160,.42) → rgba(22,48,126,.17) → شفاف.
  static const List<Color> wash = [
    Color.fromRGBO(30, 56, 160, 0.42),
    Color.fromRGBO(22, 48, 126, 0.17),
    Color.fromRGBO(22, 48, 126, 0),
  ];
  static const List<double> washStops = [0, .45, .78];

  @override
  Widget build(BuildContext context) => const Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: colors,
                stops: stops,
              ),
            ),
          ),
          CustomPaint(painter: _WashPainter()),
        ],
      );
}

class _WashPainter extends CustomPainter {
  const _WashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // مركز المسحة ٤٦٪ عرض و١٠٠٪ طول، ونصف قطرها ٩٦٪ عرض × ٤٥٪ طول — النسخة
    // اللي ماركو وافق عليها في واتساب.
    final cx = size.width * 0.46;
    final cy = size.height;
    final rx = size.width * 0.96;
    final ry = size.height * 0.45;
    if (rx <= 0 || ry <= 0) return;
    final shader = const RadialGradient(
      colors: SoftGradBackground.wash,
      stops: SoftGradBackground.washStops,
    ).createShader(Rect.fromCircle(center: Offset.zero, radius: 1));
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(rx, ry);
    canvas.drawCircle(Offset.zero, 1, Paint()..shader = shader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
