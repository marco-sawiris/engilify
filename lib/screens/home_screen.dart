import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../widgets.dart';
import 'bible_screen.dart';
import 'mangalia_screen.dart';
import 'reader_screen.dart';
import 'video_diag_screen.dart';

/// الرئيسية: تخطيط تحريري "دفتر الكلمة": عنوان كبير، آية اليوم، وفهرس مرقّم بخطوط رفيعة.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppState.bgId,
      builder: (context, id, _) {
        final bg = AppState.bgById(id);
        return Scaffold(
          body: BgBackdrop(
            bg: bg,
            child: Stack(
              children: [
                const CyanGlow(alignment: Alignment.topRight, size: 380, opacity: 0.13),
                Positioned(
                  top: -70,
                  left: -90,
                  child: IgnorePointer(
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: cyan.withValues(alpha: 0.16), width: 1.5),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(appScreenGutter, 24, appScreenGutter, 38),
                    children: [
                      _HomeHero(
                        onBibleTap: () => _open(context, const BibleScreen()),
                        onMangaliaTap: () => _open(context, const MangaliaScreen()),
                      ),
                      const SizedBox(height: 26),
                      _verseOfDay(),
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onLongPress: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VideoDiagScreen())),
                        child: const SizedBox(height: 18, width: double.infinity),
                      ),
                      if (AppState.lastBook.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        const _LedgerLabel('كمّل من حيث وقفت'),
                        _ContinueRow(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _verseOfDay() {
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year)).inDays;
    final ref = _verses[day % _verses.length];
    return FutureBuilder<void>(
      future: Bible.load(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const SizedBox(height: 150);
        final i = Bible.indexOfBook(ref[0] as String);
        if (i < 0) return const SizedBox(height: 0);
        final ch = Bible.books[i].chapters[(ref[1] as int) - 1];
        final text = ch[(ref[2] as int) - 1];
        return GlassCard(
          padding: const EdgeInsets.fromLTRB(18, 17, 18, 17),
          radius: 24,
          strength: 0.65,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: cyan.withValues(alpha: 0.11),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cyan.withValues(alpha: 0.22)),
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: cyan, size: 19),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('آية اليوم', style: TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text('وقفة قصيرة مع كلمة الله', style: TextStyle(color: Colors.white.withValues(alpha: 0.54), fontFamily: 'Cairo', fontSize: 10.5)),
                ])),
                const Icon(Icons.format_quote_rounded, color: cyan, size: 24),
              ]),
              const SizedBox(height: 15),
              Container(height: 1, color: cyan.withValues(alpha: 0.16)),
              const SizedBox(height: 14),
              Text(text,
                textAlign: TextAlign.right,
                style: const TextStyle(color: Colors.white, fontFamily: 'Van Dyck', fontSize: 18, height: 2.0, fontWeight: FontWeight.w500)),
              const SizedBox(height: 13),
              Row(children: [
                const Icon(Icons.book_outlined, color: cyan, size: 15),
                const SizedBox(width: 6),
                Text('${ref[0]} ${ref[1]}:${ref[2]}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.68), fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('نص كتابي', style: TextStyle(color: Colors.white.withValues(alpha: 0.42), fontFamily: 'Cairo', fontSize: 10)),
              ]),
            ],
          ),
        );
      },
    );
  }

  static void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}

class _LedgerLabel extends StatelessWidget {
  final String text;
  const _LedgerLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Text(text, style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700, letterSpacing: 0.4)),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: Colors.white.withValues(alpha: 0.14))),
      ]),
    );
  }
}

class _LedgerRow extends StatelessWidget {
  final String no;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _LedgerRow({required this.no, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: GlassCard(
            radius: 24,
            strength: 0.7,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: midnight.withValues(alpha: 0.48),
                    border: Border.all(color: cyan.withValues(alpha: 0.24)),
                  ),
                  alignment: Alignment.center,
                  child: Text(no, style: const TextStyle(color: cyan, fontSize: 22, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12.5, height: 1.45)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left, color: cyan, size: 26),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        final i = Bible.indexOfBook(AppState.lastBook);
        if (i >= 0) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => ReaderScreen(bookIndex: i, chapter: AppState.lastChapter, startVerse: AppState.savedVerseFor(AppState.lastBook, AppState.lastChapter))));
        }
      },
      child: GlassCard(
        radius: 20,
        strength: 0.55,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: cyan.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cyan.withValues(alpha: 0.22)),
            ),
            child: const Icon(Icons.play_arrow_rounded, color: cyan, size: 24),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${AppState.lastBook} ${AppState.lastChapter}',
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('آخر موضع قراءة', style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 11)),
              ],
            ),
          ),
          const Icon(Icons.chevron_left_rounded, color: cyan, size: 23),
        ]),
      ),
    );
  }
}


/// Editorial hero: one clear entry point into the two main areas of the app.
class _HomeHero extends StatelessWidget {
  final VoidCallback onBibleTap;
  final VoidCallback onMangaliaTap;

  const _HomeHero({required this.onBibleTap, required this.onMangaliaTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 30,
      strength: 0.9,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -8,
            top: 8,
            child: IgnorePointer(
              child: Icon(
                Icons.auto_stories_rounded,
                size: 128,
                color: cyan.withValues(alpha: 0.055),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(color: cyan, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    'ENGILIFY  ·  كلمة ربنا في كل وقت',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text(
                'كلمة الله\nقريبة منك.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 31,
                  height: 1.28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'اقرأ الكتاب المقدس، واسمع الصلوات والتسابيح في مكان واحد.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.68),
                  fontSize: 13,
                  height: 1.7,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  GlassButton(
                    label: 'الكتاب المقدس',
                    icon: Icons.menu_book_rounded,
                    onTap: onBibleTap,
                    width: 160,
                  ),
                  GlassButton(
                    label: 'المنجلية',
                    icon: Icons.church_rounded,
                    onTap: onMangaliaTap,
                    width: 112,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
