import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets.dart';
import 'bible_screen.dart';
import 'home_cards_screen.dart' show HomeCardsScreen;
import 'mangalia_screen.dart';

/// لغة التصميم المرجعية اللي بعتها ماركو (3 ديسمبر): شريط علوي كريمي
/// فيه علامة التطبيق، وتحته محتوى غامق سادة: بلوك آية اليوم ثم صفوف
/// بخطوط فاصلة رفيعة. مفيش زجاج ولا كروت كبيرة ولا بحث في الرئيسية.
const cream = Color(0xFFF6EFDF);
const ink = Color(0xFF101318);

Widget dirVerseBlock({required double fontSize, bool center = false}) {
  return FutureBuilder<(String, String)?>(
    future: HomeCardsScreen.todaysVerse(),
    builder: (context, snap) {
      final v = snap.data;
      if (v == null) return const SizedBox(height: 120);
      final now = DateTime.now();
      final date = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
      return Padding(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Text(v.$2, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800)),
            const Spacer(),
            Text(date, style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12.5)),
          ]),
          const SizedBox(height: 14),
          Text(v.$1,
              textAlign: center ? TextAlign.center : TextAlign.right,
              style: TextStyle(color: Colors.white, fontSize: fontSize, height: 1.9, fontWeight: FontWeight.w700)),
        ]),
      );
    },
  );
}

Widget dirRow({required IconData icon, required String label, String? sub, required VoidCallback onTap}) {
  return InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Row(children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.85), size: 26),
        const SizedBox(width: 14),
        if (sub != null) ...[
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(sub, textAlign: TextAlign.right, style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 12)),
          ])),
        ] else
          Text(label, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800)),
      ]),
    ),
  );
}

Widget dirHair() => Divider(height: 1, thickness: 1, color: Colors.white.withValues(alpha: 0.10));

/// اتجاه أ: الأقرب للمرجع حرفيًا — شريط كريمي بعلامة الكتاب، بلوك الآية،
/// صفوف الكتاب المقدس والمنجلية، وصف متابعة القراءة من آخر موضع حقيقي.
/// (مقترح غير موصول — بانتظار حكم ماركو)
class HomeDirA extends StatelessWidget {
  const HomeDirA({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ink,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            color: cream,
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: Column(children: [
              const Icon(Icons.auto_stories_rounded, color: ink, size: 54),
              const SizedBox(height: 8),
              const Text('Engilify', style: TextStyle(color: ink, fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
              const SizedBox(height: 2),
              Text('اسمع الكتاب المقدس', style: TextStyle(color: ink.withValues(alpha: 0.6), fontSize: 11.5)),
            ]),
          ),
          dirVerseBlock(fontSize: 16.5),
          dirHair(),
          dirRow(icon: Icons.auto_stories_outlined, label: 'الكتاب المقدس',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen()))),
          dirHair(),
          dirRow(icon: Icons.menu_book_outlined, label: 'المنجلية',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MangaliaScreen()))),
          dirHair(),
          if (AppState.lastBook.isNotEmpty)
            dirRow(icon: Icons.play_circle_outline_rounded, label: 'متابعة القراءة', sub: '${AppState.lastBook} ${AppState.lastChapter}',
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen()))),
          if (AppState.lastBook.isNotEmpty) dirHair(),
        ]),
      ),
    );
  }
}
