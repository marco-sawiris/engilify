import 'package:flutter/material.dart';

import '../newui/v3/heroes_v3.dart' show V3HeroesPage;

import '../app_state.dart';
import '../widgets.dart';
import 'bible_screen.dart';
import 'home_cards_screen.dart' show HomeVerseCard;

/// مقترح إعادة هيكلة الرئيسية (ماركو 3 ديسمبر): نفس العناصر بالظبط —
/// العنوان والبحث والسطر التعريفي وآية اليوم وكارتي الكتاب المقدس والمنجلية —
/// بس بتوزيع رأسي بيملى الشاشة: الكارتين بقوا صفوف عريضة متمددة بدل
/// كارتين صغيرين وفوقهم فراغ كبير فاضي. من غير الأضواء المتحركة.
/// مش موصول بالتطبيق لحد ما ماركو يوافق على الرندر.
class HomeV2Screen extends StatelessWidget {
  const HomeV2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppState.bgId,
      builder: (context, id, _) {
        final bg = AppState.baseBg();
        return Scaffold(
          body: BgBackdrop(
            bg: bg,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _SearchPill(),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text('Engilify',
                              textAlign: TextAlign.right,
                              style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800, height: 1.05)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('اسمع الكتاب المقدس',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13)),
                        const SizedBox(width: 10),
                        Container(width: 54, height: 3, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(2))),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const HomeVerseCard(glass: true),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: _ModuleRow(
                              icon: Icons.auto_stories_outlined,
                              title: 'الكتاب المقدس',
                              subtitle: 'العهد القديم · العهد الجديد · الأسفار القانونية كاملة',
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen())),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: _ModuleRow(
                              icon: Icons.menu_book_outlined,
                              title: 'المنجلية',
                              subtitle: 'الأجبية والقطمارس والخولاجي',
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => V3HeroesPage())),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SearchPill extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          Icon(Icons.search, color: Colors.white.withValues(alpha: 0.65), size: 20),
        ],
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ModuleRow({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: LiquidGlassConic(
        radius: 20,
        rim: false,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Row(
          children: [
            Icon(icon, color: cyan, size: 52),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(title,
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(subtitle,
                      textAlign: TextAlign.right,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 13, height: 1.6)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(Icons.arrow_back_ios_new, color: Colors.white.withValues(alpha: 0.5), size: 18),
          ],
        ),
      ),
    );
  }
}
