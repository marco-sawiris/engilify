import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../widgets.dart';
import 'bible_screen.dart';
import 'mangalia_screen.dart';
import '../newui/widgets.dart' show NxPressable;

/// تصميم الرئيسية بالكروت زي الصورة اللي بعتها ماركو: عنوان كبير، بحث، آية اليوم
/// في كارت، وتحته كارت الكتاب المقدس والمنجلية. الكروت بقت من غير كلمة "الفهرس"،
/// ونص آية اليوم أصغر، وتحت الكتاب المقدس العهدين والأسفار القانونية.
class HomeCardsScreen extends StatelessWidget {
  const HomeCardsScreen({super.key});

  static const _verses = [
    ['يوحنا', 3, 16],
    ['المزامير', 23, 1],
    ['متى', 11, 28],
    ['فيلبي', 4, 13],
    ['رومية', 8, 28],
    ['إشعياء', 41, 10],
    ['الأمثال', 3, 5],
    ['يوحنا', 14, 27],
  ];

  /// آية اليوم كنص ومرجع (بتتحمل من الكتاب مرة واحدة). بترجع null لو لسه بيتحمل.
  static Future<(String, String)?> todaysVerse() async {
    await Bible.load();
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year)).inDays;
    final ref = _verses[day % _verses.length];
    final i = Bible.indexOfBook(ref[0] as String);
    if (i < 0) return null;
    final text = Bible.books[i].chapters[(ref[1] as int) - 1][(ref[2] as int) - 1];
    return (text, '${ref[0]} ${ref[1]}:${ref[2]}');
  }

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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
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
                  HomeVerseCard(),
                  const SizedBox(height: 26),
                  IntrinsicHeight(
                    child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _ModuleCard(
                          icon: Icons.auto_stories_outlined,
                          title: 'الكتاب المقدس',
                          lines: const ['العهد القديم', 'العهد الجديد', 'الأسفار القانونية كاملة'],
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen())),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _ModuleCard(
                          icon: Icons.menu_book_outlined,
                          title: 'المنجلية',
                          lines: const ['الأجبية والقطمارس', 'والخولاجي'],
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MangaliaScreen())),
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

/// كارت آية اليوم في الرئيسية (بيستخدمه تصميم الكروت ومقترح الهيكلة الجديدة).
class HomeVerseCard extends StatelessWidget {
  /// glass: نفس الكارت بأسلوب الزجاج المصنفر (لمقترح الهيكلة الجديدة).
  final bool glass;
  const HomeVerseCard({super.key, this.glass = false});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year)).inDays;
    final ref = HomeCardsScreen._verses[day % HomeCardsScreen._verses.length];
    return FutureBuilder<void>(
      future: Bible.load(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return glass
              ? const LiquidGlassConic(radius: 18, rim: false, child: SizedBox(height: 190))
              : Container(height: 190, decoration: _cardDecoration());
        }
        final i = Bible.indexOfBook(ref[0] as String);
        if (i < 0) return const SizedBox(height: 0);
        final text = Bible.books[i].chapters[(ref[1] as int) - 1][(ref[2] as int) - 1];
        final content = Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Text('آية اليوم',
                    style: TextStyle(color: cyan.withValues(alpha: 0.95), fontSize: 12, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 10),
              Text(text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.75, fontWeight: FontWeight.w600)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text('${ref[0]} ${ref[1]}:${ref[2]}',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11.5)),
                  const Spacer(),
                  Icon(Icons.favorite_border, color: Colors.white.withValues(alpha: 0.7), size: 19),
                  const SizedBox(width: 16),
                  Icon(Icons.copy_rounded, color: Colors.white.withValues(alpha: 0.7), size: 18),
                  const SizedBox(width: 16),
                  Icon(Icons.share_outlined, color: Colors.white.withValues(alpha: 0.7), size: 19),
                  const SizedBox(width: 14),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: cyan, shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.black87, size: 22),
                  ),
                ],
              ),
            ],
          ),
        );
        return glass
            ? LiquidGlassConic(radius: 18, rim: false, child: content)
            : Container(decoration: _cardDecoration(), child: content);
      },
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      );
}

class _ModuleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> lines;
  final VoidCallback onTap;
  const _ModuleCard({required this.icon, required this.title, required this.lines, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NxPressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: LiquidGlassConic(
        radius: 18,
        rim: false, // ماركو: شيل الأضواء اللي شغالة من كروت الرئيسية
        padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
        child: Column(
          children: [
            Icon(icon, color: cyan, size: 46),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            for (final l in lines)
              Text(l,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 11.5, height: 1.7)),
          ],
        ),
      ),
    );
  }
}
