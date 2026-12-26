
import 'package:flutter/material.dart';

import '../newui/v3/heroes_v3.dart' show V3HeroesPage;

import 'agpeya_screen.dart';
import 'bible_screen.dart';

/// الهوم — اتجاه E (٦ ديسمبر): صورة كبيرة بتاخد الشاشة، والعناوين فوقها بتباين واضح.
/// ٧ ديسمبر: الخلفية بقت فسيفساء الشفاعة (Christ Pantocrator، آيا صوفيا)، مقصوصة
/// على نسبة الشاشة. الصورة: Myrabella / Wikimedia Commons — ملكية عامة (PD-Art).
class HomeDirE extends StatelessWidget {
  const HomeDirE({super.key, this.background});

  /// الخلفية. الافتراضي صورة الكنيسة الموجودة في التطبيق؛ الاختبار بيمرّر صورة
  /// تانية عشان نقارن أكتر من أيقونة من غير ما ندخلها التطبيق.
  final ImageProvider? background;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _midnight,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // خلفية الرئيسية: فسيفساء الشفاعة (آيا صوفيا) — مقصوصة على نسبة الشاشة
          // بالظبط، فالوجه والهالة في النص العلوي والجبس الباين تحت بيتغطى بالتدرّج.
          Builder(builder: (context) {
            // الديكود على عرض الشاشة الفعلي بدل ما الصورة تتفتح بأي مقاس.
            final px = (MediaQuery.sizeOf(context).width *
                    MediaQuery.devicePixelRatioOf(context))
                .round();
            return Image(
                image: background ??
                    ResizeImage(const AssetImage('assets/bg/ph-deesis.jpg'), width: px),
                fit: BoxFit.cover);
          }),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x3D030711),
                  Color(0x0A030711),
                  Color(0x99030711),
                  Color(0xF2030711),
                  Color(0xFF030711),
                ],
                stops: [0.0, 0.26, 0.42, 0.56, 0.66],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(children: [
                    // أيقونة التطبيق نفسها (اللانشر) بدل أيقونة الكتاب
                    ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                          image: const DecorationImage(
                            image: AssetImage('assets/icon/app_icon.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 11),
                    const Text('Engilify',
                        style: TextStyle(
                            color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: 0.6)),
                  ]),
                ),
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 0, 24, 0),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('اسمع',
                        style: TextStyle(
                            color: Color(0xCCFFFFFF), fontSize: 30, fontWeight: FontWeight.w400, height: 1.2)),
                    SizedBox(height: 2),
                    Text('الكتاب المقدس',
                        style: TextStyle(
                            color: Colors.white, fontSize: 46, fontWeight: FontWeight.w800, height: 1.15)),
                    SizedBox(height: 14),
                    SizedBox(width: 64, height: 4, child: DecoratedBox(decoration: BoxDecoration(color: _accent))),
                    SizedBox(height: 14),
                    Text('٧٣ سفرًا · العهدين والأسفار القانونية',
                        style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 13, height: 1.6)),
                  ]),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 58),
                  child: Column(children: [
                    _glass(Icons.auto_stories_outlined, 'الكتاب المقدس', 'اقرأ واسمع · العهدين والأسفار القانونية',
                        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen())),
                        tint: _tintBible),
                    const SizedBox(height: 10),
                    _glass(Icons.access_time_rounded, 'الأجبية', _agpeyaNow(),
                        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgpeyaScreen())),
                        hot: true, tint: _tintAgpeya),
                    const SizedBox(height: 10),
                    _glass(Icons.menu_book_outlined, 'المنجلية', 'الخولاجي · القطمارس · السنكسار · الإبصلمودية',
                        () => Navigator.push(context, MaterialPageRoute(builder: (_) => V3HeroesPage())),
                        tint: _tintMangalia),
                  ]),
                ),
              ],
            ),
          ),
        ],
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
    return 'دلوقتي: صلاة $name · صلوات السواعي';
  }

  Widget _glass(IconData icon, String label, String sub, VoidCallback onTap,
      {bool hot = false, required Color tint}) {
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(color: tint.withValues(alpha: 0.30), blurRadius: 26, offset: const Offset(0, 10)),
            BoxShadow(color: Colors.black.withValues(alpha: 0.20), blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        // كروت كحلي غامقة شبه معتمة على الفسيفساء: النص الأبيض يتقرا من غير
        // ما نلغي لون كل كارت (اللمسة اللونية بقت في الأيقونة والهالة حوالين الكارت).
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          decoration: BoxDecoration(
            color: hot ? const Color(0xF70C1626) : const Color(0xF7071120),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: hot
                    ? _accent.withValues(alpha: 0.55)
                    : Colors.white.withValues(alpha: 0.20),
                width: 1),
          ),
          child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: hot ? _accent : _primary, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 12)),
            ]),
          ),
          const Icon(Icons.chevron_left, color: Color(0x66FFFFFF), size: 22),
          ]),
        ),
      ),
    );
  }
}

const _primary = Color(0xFF267AFF);
const _accent = Color(0xFF20C7E8);
const _midnight = Color(0xFF030711);
// باستيل هادي: أزرق فاتح، نعناعي، لافندر — شفاف
const _tintBible = Color(0x8C9FC8FF);
const _tintAgpeya = Color(0x8C8FF0DC);
const _tintMangalia = Color(0x8CC0ACF2);
