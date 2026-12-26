import 'package:flutter/material.dart';

import '../newui/v3/heroes_v3.dart' show V3HeroesPage;

import '../app_state.dart';
import 'agpeya_screen.dart';
import 'bible_screen.dart';

/// الهوم (ماركو، ٥ ديسمبر): ٣ سطور بس — الكتاب المقدس، الأجبية، المنجلية.
/// اللي كان هنا (آية اليوم، قراءات اليوم، التقدم، الخطة، آخر قراءة) اتنقل:
/// آية اليوم وقراءات اليوم فوق المنجلية، والتلاتة التانيين جوّه الكتاب المقدس.
class HomeDirD extends StatelessWidget {
  const HomeDirD({super.key});

  @override
  Widget build(BuildContext context) {
    const dim = Color(0xB8FFFFFF);
    return Scaffold(
      backgroundColor: _midnight,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cyan.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cyan.withValues(alpha: 0.35)),
                  ),
                  child: const Icon(Icons.auto_stories_rounded, color: cyan, size: 26),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Engilify',
                      style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
                  Text('اسمع الكتاب المقدس', style: TextStyle(color: dim, fontSize: 11)),
                ]),
              ]),
            ),
            const Divider(height: 1, thickness: 1, color: _bd),
            _row(Icons.auto_stories_outlined, 'الكتاب المقدس', '٧٣ سفرًا · العهدين والأسفار القانونية كاملة',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen()))),
            _row(Icons.access_time_rounded, 'الأجبية', _agpeyaNow(),
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgpeyaScreen()))),
            _row(Icons.menu_book_outlined, 'المنجلية', 'الخولاجي · القطمارس · السنكسار · الإبصلمودية',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => V3HeroesPage()))),
          ],
        ),
      ),
    );
  }

  /// اسم صلاة الساعة الحالية من الأجبية، محسوبة من ساعة الجهاز.
  static String _agpeyaNow() {
    final h = DateTime.now().hour;
    final name = h < 6
        ? 'نصف الليل'
        : h < 9
            ? 'باكر'
            : h < 12
                ? 'الثالثة'
                : h < 15
                    ? 'السادسة'
                    : h < 18
                        ? 'التاسعة'
                        : h < 21
                            ? 'الغروب'
                            : 'النوم';
    return 'دلوقتي: صلاة $name · صلوات السواعي';
  }

  Widget _row(IconData icon, String label, String sub, VoidCallback onTap, {bool accent = false}) {
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _bd))),
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
        child: Row(children: [
          Icon(icon, color: accent ? _accent : _primary, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: TextStyle(color: accent ? _accent : Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(sub,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0x73FFFFFF), fontSize: 12)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ألوان نظام تصميم ماركو (--bg #030711، --primary #267AFF، --accent #20C7E8، --bd rgba(38,122,255,.24)).
const _bd = Color(0x3D267AFF);
const _primary = Color(0xFF267AFF);
const _accent = Color(0xFF20C7E8);
const _midnight = Color(0xFF030711);
