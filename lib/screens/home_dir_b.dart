import 'package:flutter/material.dart';

import '../widgets.dart';
import 'bible_screen.dart';
import 'home_dir_a.dart';
import 'mangalia_screen.dart';

/// اتجاه ب: نفس اللغة المرجعية لكن الآية هي البطل — شريط كريمي رفيع
/// بالاسم بس، والآية كبيرة في نص الشاشة، والقسمين صفين تحت بخطوط فاصلة.
/// (مقترح غير موصول — بانتظار حكم ماركو)
class HomeDirB extends StatelessWidget {
  const HomeDirB({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ink,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            color: cream,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
            child: Row(children: [
              const Icon(Icons.auto_stories_rounded, color: ink, size: 26),
              const SizedBox(width: 10),
              const Text('Engilify', style: TextStyle(color: ink, fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
              const Spacer(),
              Text('اسمع الكتاب المقدس', style: TextStyle(color: ink.withValues(alpha: 0.55), fontSize: 10.5)),
            ]),
          ),
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              dirVerseBlock(fontSize: 24, center: true),
            ]),
          ),
          dirHair(),
          dirRow(icon: Icons.auto_stories_outlined, label: 'الكتاب المقدس',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen()))),
          dirHair(),
          dirRow(icon: Icons.menu_book_outlined, label: 'المنجلية',
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MangaliaScreen()))),
          dirHair(),
        ]),
      ),
    );
  }
}
