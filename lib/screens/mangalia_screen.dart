import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets.dart';
import '../content/models.dart';
import '../content/registry.dart';
import 'agpeya_screen.dart';
import 'module_screen.dart';

/// قسم "المنجلية": مكتبة الكتب الكنسية.
class MangaliaScreen extends StatelessWidget {
  const MangaliaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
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
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 12, appScreenGutter, 28),
                  children: [
                    GlassCard(
                      radius: 24,
                      strength: 0.72,
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: cyan.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: cyan.withValues(alpha: 0.25)),
                            ),
                            child: const Icon(Icons.library_books_rounded, color: cyan, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'مكتبة الكنيسة',
                                  style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'المنجلية هي حاملة الإنجيل في الكنيسة القبطية، وبيتُقرأ منها كتب الكنيسة على مدار السنة. هنا تجد كتب الكنيسة في مكان واحد.',
                                  style: TextStyle(color: fg.withValues(alpha: 0.70), fontSize: 12.5, height: 1.7),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    _LibrarySectionHeading(
                      title: 'جاهز للقراءة',
                      detail: '${ContentRegistry.modules.where((m) => m.status == ModuleStatus.listReady).length} قسم',
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < ContentRegistry.modules.length; i++)
                      if (ContentRegistry.modules[i].status == ModuleStatus.listReady)
                        _ModuleRow(
                          no: i + 1,
                          module: ContentRegistry.modules[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ContentRegistry.modules[i].id == 'agpeya'
                                  ? const AgpeyaScreen()
                                  : ModuleScreen(module: ContentRegistry.modules[i]),
                            ),
                          ),
                        ),
                    const SizedBox(height: 12),
                    _LibrarySectionHeading(
                      title: 'أقسام المكتبة',
                      detail: '${ContentRegistry.modules.where((m) => m.status != ModuleStatus.listReady).length} أقسام',
                    ),
                    const SizedBox(height: 10),
                    for (var i = 0; i < ContentRegistry.modules.length; i++)
                      if (ContentRegistry.modules[i].status != ModuleStatus.listReady)
                        _ModuleRow(
                          no: i + 1,
                          module: ContentRegistry.modules[i],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ModuleScreen(module: ContentRegistry.modules[i])),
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

class _LibrarySectionHeading extends StatelessWidget {
  final String title;
  final String detail;
  const _LibrarySectionHeading({required this.title, required this.detail});
  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
    return Row(children: [
      Container(width: 3, height: 19, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 9),
      Expanded(child: Text(title, style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800))),
      Text(detail, style: TextStyle(color: fg.withValues(alpha: 0.48), fontFamily: 'Cairo', fontSize: 11)),
    ]);
  }
}

class _ModuleRow extends StatelessWidget {
  final int no;
  final ContentModule module;
  final VoidCallback onTap;
  const _ModuleRow({required this.no, required this.module, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
    const digits = '٠١٢٣٤٥٦٧٨٩';
    final n = '$no'.split('').map((c) => digits[int.parse(c)]).join();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: GlassCard(
            radius: 20,
            strength: 0.65,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: cyan.withValues(alpha: 0.09), border: Border.all(color: cyan.withValues(alpha: 0.20))),
                  alignment: Alignment.center,
                  child: Text(n, style: const TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48, height: 52,
                  decoration: BoxDecoration(
                    color: cyan.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: cyan.withValues(alpha: 0.22)),
                  ),
                  alignment: Alignment.center,
                  child: module.id == 'sagda'
                      ? SagdaIcon(color: cyan, size: 26)
                      : Icon(module.icon, color: cyan, size: 25),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(module.title, style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 15.5, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text(module.subtitle, style: TextStyle(color: fg.withValues(alpha: 0.58), fontFamily: 'Cairo', fontSize: 11.5, height: 1.4)),
                      const SizedBox(height: 7),
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: cyan.withValues(alpha: module.status == ModuleStatus.listReady ? 0.15 : 0.06),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: cyan.withValues(alpha: module.status == ModuleStatus.listReady ? 0.32 : 0.12)),
                          ),
                          child: Text(module.status == ModuleStatus.listReady ? 'جاهز' : 'قيد التوثيق',
                            style: TextStyle(color: module.status == ModuleStatus.listReady ? cyan : fg.withValues(alpha: 0.5), fontFamily: 'Cairo', fontSize: 9.5, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 7),
                        Text('${module.categories.length} أقسام', style: TextStyle(color: fg.withValues(alpha: 0.42), fontFamily: 'Cairo', fontSize: 10)),
                      ]),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, color: cyan, size: 22),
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
