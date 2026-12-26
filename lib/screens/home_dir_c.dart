import 'package:flutter/material.dart';

import '../newui/v3/heroes_v3.dart' show V3HeroesPage;

import '../app_state.dart';
import 'bible_screen.dart';
import 'home_dir_a.dart';

/// اتجاه ج: القائمة الغنية — نفس اللغة لكن الصفوف بأسطر وصفية تانية
/// (عدد الأسفار، أجزاء المنجلية، آخر موضع قراءة) والآية في سطر مختصر.
/// (مقترح غير موصول — بانتظار حكم ماركو)
class HomeDirC extends StatelessWidget {
  const HomeDirC({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ink,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            color: cream,
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Column(children: [
              const Text('Engilify', style: TextStyle(color: ink, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
              const SizedBox(height: 4),
              Text('اسمع الكتاب المقدس', style: TextStyle(color: ink.withValues(alpha: 0.6), fontSize: 11.5)),
            ]),
          ),
          dirVerseBlock(fontSize: 15),
          dirHair(),
          dirRow(icon: Icons.auto_stories_outlined, label: 'الكتاب المقدس', sub: '٧٣ سفرًا · العهدين والأسفار القانونية كاملة',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen()))),
          dirHair(),
          dirRow(icon: Icons.menu_book_outlined, label: 'المنجلية', sub: 'الأجبية · القطمارس · الخولاجي',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => V3HeroesPage()))),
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
