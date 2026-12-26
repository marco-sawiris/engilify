import 'package:flutter/material.dart';

import '../newui/v3/heroes_v3.dart' show V3HeroesPage;

import 'agpeya_screen.dart';
import 'bible_screen.dart';

/// الهوم — اتجاه G (٦ ديسمبر): تايبوغرافي. عنوان ضخم وأرقام كبيرة، والمساحة
/// الفاضية جزء من التصميم مش فراغ. من غير صور خالص.
class HomeDirG extends StatelessWidget {
  const HomeDirG({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _midnight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 26, 26, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                const Text('Engilify',
                    style: TextStyle(
                        color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: _bd),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('0.1.4',
                      style: TextStyle(color: Color(0x73FFFFFF), fontSize: 10, fontWeight: FontWeight.w500)),
                ),
              ]),
              const SizedBox(height: 34),
              const Text('اسمع',
                  style: TextStyle(
                      color: Color(0x99FFFFFF), fontSize: 40, fontWeight: FontWeight.w400, height: 1.25)),
              const Text('الإنجيل',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 78,
                      fontWeight: FontWeight.w800,
                      height: 1.32,
                      letterSpacing: -1.5)),
              const SizedBox(height: 16),
              Row(children: [
                Container(width: 54, height: 5, color: _accent),
                const SizedBox(width: 10),
                Container(width: 18, height: 5, color: _primary),
              ]),
              const SizedBox(height: 14),
              const Text('٧٣ سفرًا · العهدين والأسفار القانونية · الأجبية والمنجلية',
                  style: TextStyle(color: Color(0x80FFFFFF), fontSize: 12.5, height: 1.7)),
              const SizedBox(height: 30),
              Row(children: [
                _stat('٧٣', 'سفرًا'),
                const SizedBox(width: 34),
                _stat('٣', 'أقسام'),
                const SizedBox(width: 34),
                _stat('٧', 'صلوات في الأجبية'),
              ]),
              const Spacer(flex: 4),
              _row('01', 'الكتاب المقدس', 'قراءة وسماع، العهدين والأسفار القانونية كاملة',
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen()))),
              _row('02', 'الأجبية', _agpeyaNow(),
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgpeyaScreen()))),
              _row('03', 'المنجلية', 'الخولاجي · القطمارس · السنكسار · الإبصلمودية',
                  () => Navigator.push(context, MaterialPageRoute(builder: (_) => V3HeroesPage())),
                  last: true),
              const Spacer(flex: 2),
              const Center(
                child: Text('اسحب لأعلى للتصفح',
                    style: TextStyle(color: Color(0x4DFFFFFF), fontSize: 10.5, letterSpacing: 1.2)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String num, String label) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(num,
          style: const TextStyle(
              color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, height: 1.1)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(color: Color(0x66FFFFFF), fontSize: 11, height: 1.4)),
    ]);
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

  Widget _row(String num, String label, String sub, VoidCallback onTap, {bool last = false}) {
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: last ? Colors.transparent : _bd)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 54,
            child: Text(num,
                style: TextStyle(
                    color: _accent.withValues(alpha: 0.85),
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    letterSpacing: -0.5)),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.25)),
              const SizedBox(height: 4),
              Text(sub,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0x73FFFFFF), fontSize: 12, height: 1.6)),
            ]),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Icon(Icons.chevron_left, color: Color(0x4DFFFFFF), size: 22),
          ),
        ]),
      ),
    );
  }
}

const _bd = Color(0x3D267AFF);
const _primary = Color(0xFF267AFF);
const _accent = Color(0xFF20C7E8);
const _midnight = Color(0xFF030711);
