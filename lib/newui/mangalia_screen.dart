import 'package:flutter/material.dart';

import 'tokens.dart';
import 'widgets.dart';

/// المنجلية باللغة الجديدة: مكتبة الكنيسة وأقسامها السبعة.
/// نفس الأقسام اللي في الشاشة القديمة (mangalia_screen.dart).
class MangaliaNxScreen extends StatelessWidget {
  const MangaliaNxScreen({super.key});

  static const _sections = [
    (Icons.menu_book_rounded, 'الخولاجي', 'رفع البخور · المردات · اللقانات · القنديل'),
    (Icons.event_note_rounded, 'القطمارس', 'قراءات كل يوم مربوطة بالتقويم'),
    (Icons.auto_stories_rounded, 'السنكسار', 'سير القديسين والشهداء حسب اليوم القبطي'),
    (Icons.music_note_rounded, 'الإبصلمودية', 'التسبحة السنوية والكيهكية'),
    (Icons.dark_mode_rounded, 'دلل أسبوع الآلام', 'البصخة المقدسة يوم بيوم'),
    (Icons.water_drop_rounded, 'صلوات أخرى', 'صلاة السجدة'),
    (Icons.church_rounded, 'صلوات القداس', 'الباسيلي · الغريغوري · الكيرلسي · القسمة'),
  ];

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: 'المنجلية',
      subtitle: 'مكتبة الكنيسة',
      showBack: true,
      actions: const [NxIconButton(icon: Icons.search_rounded)],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
        children: [
          NxGlassCard(
            radius: Nx.rCardBig,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.library_books_rounded, size: 28, color: Nx.cyan),
                const SizedBox(height: 14),
                Text('مكتبة الكنيسة', style: Nx.h2),
                const SizedBox(height: 6),
                Text(
                  'المنجلية هي حاملة الإنجيل في الكنيسة القبطية، وبيتُقرأ منها كتب الكنيسة على مدار السنة. هنا تجد كتب الكنيسة في مكان واحد.',
                  style: Nx.uiSmall.copyWith(fontSize: 12, height: 1.75),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(children: [
            const Text('أقسام المكتبة', style: Nx.label),
            const SizedBox(width: 10),
            Expanded(child: Container(height: 1, color: Nx.hair)),
            const SizedBox(width: 10),
            Nx.digits(Nx.ar(_sections.length), style: Nx.uiSmall.copyWith(color: Nx.ink45, fontSize: 11)),
          ]),
          const SizedBox(height: 12),
          for (var i = 0; i < _sections.length; i++) ...[
            _Section(
              no: i + 1,
              icon: _sections[i].$1,
              title: _sections[i].$2,
              sub: _sections[i].$3,
              onTap: () {},
            ),
            if (i != _sections.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final int no;
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  const _Section({required this.no, required this.icon, required this.title, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(children: [
        Nx.digits(Nx.ar(no).padLeft(2, '٠'), style: Nx.uiSmall.copyWith(color: Nx.cyan, fontSize: 11.5, fontWeight: FontWeight.w800)),
        const SizedBox(width: 12),
        Icon(icon, size: 21, color: Nx.ink70),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Nx.h2.copyWith(fontSize: 15)),
            const SizedBox(height: 2),
            Text(sub, style: Nx.uiSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
      ]),
    );
  }
}
