import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets.dart';
import '../content/models.dart';
import '../content/registry.dart';
import 'agpeya_screen.dart';
import 'module_screen.dart';
import 'coptic_screens.dart';

/// قسم "المنجلية": مكتبة الكتب الكنسية.
class MangaliaScreen extends StatelessWidget {
  const MangaliaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'المنجلية', color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Text(
                        'المنجلية هي حاملة الإنجيل في الكنيسة القبطية، وبيتُقرأ منها كتب الكنيسة على مدار السنة. '
                        'هنا تجد كتب الكنيسة في مكان واحد.',
                        style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 12.5, height: 1.55),
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (var i = 0; i < ContentRegistry.modules.length; i++)
                      _ModuleRow(
                        module: ContentRegistry.modules[i],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => switch (ContentRegistry.modules[i].id) {
                              'agpeya' => const AgpeyaScreen(),
                              'calendar' => const CopticCalendarScreen(),
                              'synaxarium' => const SynaxariumScreen(),
                              _ => ModuleScreen(module: ContentRegistry.modules[i]),
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  final ContentModule module;
  final VoidCallback onTap;
  const _ModuleRow({required this.module, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: FlatSurface(
            glass: true,
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                module.id == 'sagda'
                    ? SagdaIcon(color: cyan, size: 26)
                    : Icon(module.icon, color: cyan, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(module.title, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                      Text(module.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12)),
                    ],
                  ),
                ),
                Text(module.status == ModuleStatus.listReady ? 'جاهز' : 'قيد التوثيق',
                    style: TextStyle(color: module.status == ModuleStatus.listReady ? cyan : fg.withValues(alpha: 0.45), fontSize: 10)),
                const Icon(Icons.chevron_left, color: cyan, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// أيقونة شخص ساجد (راهب) للسجدة.
class SagdaIcon extends StatelessWidget {
  final Color color;
  final double size;
  const SagdaIcon({super.key, required this.color, this.size = 22});
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size), painter: _SagdaPainter(color));
}

class _SagdaPainter extends CustomPainter {
  final Color color;
  _SagdaPainter(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 24;
    Offset p(double x, double y) => Offset(x * k, y * k);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1 * k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // الأرض
    canvas.drawLine(p(1.5, 21.5), p(22.5, 21.5), stroke..strokeWidth = 1.4 * k);
    stroke.strokeWidth = 2.3 * k;
    // الظهر والركبة والساق
    final body = Path()
      ..moveTo(p(8, 16).dx, p(8, 16).dy)
      ..quadraticBezierTo(p(12, 8.5).dx, p(12, 8.5).dy, p(16, 13.5).dx, p(16, 13.5).dy)
      ..lineTo(p(17.5, 19.8).dx, p(17.5, 19.8).dy)
      ..lineTo(p(21.5, 19.8).dx, p(21.5, 19.8).dy);
    canvas.drawPath(body, stroke);
    // الذراعان للأمام
    canvas.drawLine(p(8.5, 17), p(3.5, 19.8), stroke);
    // الرأس (قلنسوة) لامس الأرض
    canvas.drawCircle(p(6.2, 17.4), 2.1 * k, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SagdaPainter old) => old.color != color;
}
