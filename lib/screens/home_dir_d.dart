import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../content/daily_readings.dart';
import '../reading_plan.dart';
import 'agpeya_screen.dart';
import 'bible_screen.dart';
import 'daily_readings_screen.dart';
import 'home_cards_screen.dart' show HomeCardsScreen;
import 'mangalia_screen.dart';
import 'plan_screen.dart';
import 'taratil_screen.dart';

/// يعزل الرقم في سطر عربي RTL عشان علامة ٪ والأرقام متتقلبش مع الخوارزمية
/// الثنائية (ماركو 3 ديسمبر: «%4» غلط — المطلوب الرقم وبعدين ٪).
String _iso(String s) => '\u2066$s\u2069';

/// اتجاه ج+ هوية إنجيليفاي (ماركو 3 ديسمبر): هيكل القائمة الغنية من المرجع
/// لكن بروحنا — غامق سادة، سماوي بجرعات زي الأحمر في المرجع، علامة الكتاب
/// بتاعتنا، عداد التقدم الحقيقي من readChapters، وصف «متابعة آخر قراءة»
/// بآخر موضع حقيقي. (مقترح غير موصول — بانتظار حكم ماركو)
class HomeDirD extends StatelessWidget {
  const HomeDirD({super.key});

  @override
  Widget build(BuildContext context) {
    const dim = Color(0xB8FFFFFF);
    return Scaffold(
      backgroundColor: _midnight,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Row(children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(color: cyan.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: cyan.withValues(alpha: 0.35))),
                child: const Icon(Icons.auto_stories_rounded, color: cyan, size: 26),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Engilify', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
                Text('اسمع الكتاب المقدس', style: TextStyle(color: dim, fontSize: 11)),
              ]),
            ]),
          ),
          FutureBuilder<(String, String)?>(
            future: HomeCardsScreen.todaysVerse(),
            builder: (context, snap) {
              final v = snap.data;
              if (v == null) return const SizedBox(height: 100);
              final now = DateTime.now();
              final date = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
              return Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    Text(v.$2, style: const TextStyle(color: cyan, fontSize: 13, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text(date, style: TextStyle(color: dim, fontSize: 12)),
                  ]),
                  const SizedBox(height: 10),
                  Text(v.$1, textAlign: TextAlign.right,
                      style: const TextStyle(color: Colors.white, fontSize: 15.5, height: 1.9, fontWeight: FontWeight.w700)),
                ]),
              );
            },
          ),
          const Divider(height: 1, thickness: 1, color: _bd),
          _progressRow(),
          const Divider(height: 1, thickness: 1, color: _bd),
          _row(Icons.auto_stories_outlined, 'الكتاب المقدس', '٧٣ سفرًا · العهدين والأسفار القانونية كاملة',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen()))),
          _row(Icons.menu_book_outlined, 'المنجلية', 'الأجبية · القطمارس · الخولاجي',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MangaliaScreen()))),
          _row(Icons.music_note_outlined, 'تراتيل', '٥١ مزمور بصوت القمص برسوم إسحق',
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TaratilScreen()))),
          _readingsRow(context),
          _planRow(),
          _row(Icons.access_time_rounded, 'الأجبية', _agpeyaNow(),
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AgpeyaScreen()))),
          if (AppState.lastBook.isNotEmpty)
            _row(Icons.play_circle_outline_rounded, 'متابعة آخر قراءة', '${AppState.lastBook} ${arNum(AppState.lastChapter)}',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BibleScreen())), accent: true),

        ]),
      ),
    );
  }

  /// سطر «قراءات اليوم»: التاريخ القبطي وإنجيل القداس من ملف القطمارس المحلي.
  Widget _readingsRow(BuildContext context) {
    return FutureBuilder<DailyReadings?>(
      future: DailyReadingsStore.forDate(DateTime.now()),
      builder: (context, snap) {
        final d = snap.data;
        var sub = 'القطمارس وتذكارات اليوم';
        if (d != null) {
          String? gospel;
          for (final s in d.services) {
            for (final r in s.readings) {
              if (r.type.contains('إنجيل')) { gospel = r.ref; break; }
            }
            if (gospel != null) break;
          }
          sub = gospel == null ? d.coptic : '${d.coptic} · إنجيل القداس: $gospel';
        }
        return _row(Icons.today_outlined, 'قراءات اليوم', sub,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyReadingsScreen())));
      },
    );
  }

  /// سطر «خطة القراءة»: أول يوم لسه متخلصش من خطة الأناجيل + عداد الإنجاز الحقيقي.
  Widget _planRow() {
    return FutureBuilder<void>(
      future: Bible.load(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const SizedBox(height: 60);
        Plans.build();
        if (Plans.all.isEmpty) return const SizedBox.shrink();
        final plan = Plans.all.first;
        var done = 0;
        PlanDay? next;
        for (final d in plan.days) {
          if (AppState.isPlanDayDone(plan.id, d.day)) { done++; } else { next ??= d; }
        }
        final sub = next == null
            ? 'خلصت الخطة كاملة'
            : 'الورد الجاي: ${next.label} · خلصت ${_iso(arNum(done))} من ${_iso(arNum(plan.total))} يوم';
        return _row(Icons.checklist_rtl_rounded, 'خطة القراءة', sub,
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlanScreen())));
      },
    );
  }

  /// اسم صلاة الساعة الحالية من الأجبية، محسوبة من ساعة الجهاز.
  static String _agpeyaNow() {
    final h = DateTime.now().hour;
    final name = h < 6 ? 'نصف الليل' : h < 9 ? 'باكر' : h < 12 ? 'الثالثة' : h < 15 ? 'السادسة' : h < 18 ? 'التاسعة' : h < 21 ? 'الغروب' : 'النوم';
    return 'دلوقتي: صلاة $name · صلوات السواعي';
  }

  /// عداد التقدم الحقيقي: readChapters من الجهاز على مجموع إصحاحات الأسفار.
  Widget _progressRow() {
    return FutureBuilder<void>(
      future: Bible.load(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const SizedBox(height: 60);
        var otT = 0, ntT = 0, otR = 0, ntR = 0;
        for (var i = 0; i < Bible.books.length; i++) {
          final b = Bible.books[i];
          if (b.ot) { otT += b.chapterCount; } else { ntT += b.chapterCount; }
          for (var c = 1; c <= b.chapterCount; c++) {
            if (AppState.readChapters.contains('$i:$c')) {
              if (b.ot) { otR++; } else { ntR++; }
            }
          }
        }
        final t = otT + ntT, r = otR + ntR;
        if (t == 0) return const SizedBox(height: 60);
        String pct(int a, int b) => b == 0 ? _iso('٠٪') : (a > 0 && a * 100 < b ? 'أقل من ${_iso('١٪')}' : _iso('${arNum((a * 100 / b).round())}٪'));
        final v = r / t;
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text('تقدمك في الكتاب', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text(pct(r, t), textDirection: TextDirection.ltr, style: const TextStyle(color: cyan, fontSize: 20, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: v, minHeight: 5,
                  backgroundColor: Colors.white.withValues(alpha: 0.10), valueColor: const AlwaysStoppedAnimation(cyan)),
            ),
            const SizedBox(height: 8),
            Text('العهد القديم ${pct(otR, otT)} · العهد الجديد ${pct(ntR, ntT)} · ${_iso(arNum(r))} من ${_iso(arNum(t))} إصحاح',
                textAlign: TextAlign.right,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.55), fontSize: 11.5)),
          ]),
        );
      },
    );
  }

  Widget _row(IconData icon, String label, String sub, VoidCallback onTap, {bool accent = false}) {
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _bd))),
        padding: const EdgeInsets.fromLTRB(22, 19, 22, 19),
        child: Row(children: [
          Icon(icon, color: accent ? _accent : _primary, size: 24),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(color: accent ? _accent : Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0x73FFFFFF), fontSize: 12)),
          ])),
        ]),
      ),
    );
  }
}

// ألوان وأبعاد من نظام تصميم ماركو (--bg #030711، --primary #267AFF، --accent #20C7E8، --bd rgba(38,122,255,.24)، --text2/.muted).
const _bd = Color(0x3D267AFF);
const _primary = Color(0xFF267AFF);
const _accent = Color(0xFF20C7E8);
const _midnight = Color(0xFF030711);
