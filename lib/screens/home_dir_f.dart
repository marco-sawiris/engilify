import 'package:flutter/material.dart';

import '../newui/v3/heroes_v3.dart' show V3HeroesPage;

import 'agpeya_screen.dart';
import 'bible_screen.dart';

/// الهوم — اتجاه F (٦ ديسمبر): ٣ كروت كبيرة ملوّنة بتاخد الشاشة كلها، كل قسم كارت
/// بأيقونة كبيرة وعنوان عريض. من غير صور — تدرّجات لونية بس.
class HomeDirF extends StatelessWidget {
  const HomeDirF({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _midnight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 2, 8, 12),
                child: Row(children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [_primary, _accent]),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 21),
                  ),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Text('Engilify',
                        style: TextStyle(
                            color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                  ),
                  const Text('اسمع الكتاب المقدس',
                      style: TextStyle(color: Color(0x8CFFFFFF), fontSize: 11.5)),
                ]),
              ),
              Expanded(
                child: _card(
                  colors: const [Color(0xFF1B4FD8), Color(0xFF267AFF)],
                  icon: Icons.auto_stories_rounded,
                  title: 'الكتاب المقدس',
                  sub: '٧٣ سفرًا · العهدين والأسفار القانونية كاملة',
                  meta: 'قراءة · سماع · علامات',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen())),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _card(
                  colors: const [Color(0xFF0E7C93), Color(0xFF20C7E8)],
                  icon: Icons.access_time_rounded,
                  title: 'الأجبية',
                  sub: _agpeyaNow(),
                  meta: 'صلوات السواعي السبع',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgpeyaScreen())),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _card(
                  colors: const [Color(0xFF3A2A7A), Color(0xFF6B4BD6)],
                  icon: Icons.menu_book_rounded,
                  title: 'المنجلية',
                  sub: 'الخولاجي · القطمارس · السنكسار · الإبصلمودية',
                  meta: 'الطقوس والقراءات اليومية',
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => V3HeroesPage())),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
    return 'دلوقتي: صلاة $name';
  }

  Widget _card({
    required List<Color> colors,
    required IconData icon,
    required String title,
    required String sub,
    required String meta,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: colors),
          boxShadow: [BoxShadow(color: colors.last.withValues(alpha: 0.28), blurRadius: 22, offset: const Offset(0, 10))],
        ),
        child: Stack(children: [
          Positioned(
            left: -26,
            bottom: -34,
            child: Icon(icon, size: 168, color: Colors.white.withValues(alpha: 0.10)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: Colors.white, size: 30),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_left, color: Color(0xCCFFFFFF), size: 30),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 27, fontWeight: FontWeight.w800, height: 1.2)),
                  const SizedBox(height: 5),
                  Text(sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13, height: 1.55)),
                  const SizedBox(height: 7),
                  Text(meta,
                      style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 11.5, fontWeight: FontWeight.w500)),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

const _primary = Color(0xFF267AFF);
const _accent = Color(0xFF20C7E8);
const _midnight = Color(0xFF030711);
