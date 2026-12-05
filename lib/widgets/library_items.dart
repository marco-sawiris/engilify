import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../content/daily_readings.dart';
import '../reading_plan.dart';
import '../widgets.dart';
import '../screens/daily_readings_screen.dart';
import '../screens/home_cards_screen.dart' show HomeCardsScreen;
import '../screens/plan_screen.dart';

/// عناصر مشتركة بين شاشة الكتاب المقدس وشاشة المنجلية:
/// آية اليوم، قراءات اليوم، تقدمك في الكتاب، خطة القراءة، متابعة آخر قراءة.
/// وشريط الصف اللمّاع اللي ماركو طلبه لصفوف المنجلية.

/// يعزل الرقم في سطر عربي RTL عشان علامة ٪ والأرقام متتقلبش.
String isoNum(String s) => '\u2066$s\u2069';

const Color kGlossTop = Color(0xFF2A6BE0);
const Color kGlossBottom = Color(0xFF10337E);
/// شكل صفوف القوايم: زجاج غامق على نفس عيلة خلفية التطبيق، من غير أزرق مشبع.
enum GlossStyle { flat, frost, gradient }

/// بيتغيّر مؤقتًا وقت الرندر عشان نورّي Marco التلاتة ويختار واحد.
GlossStyle kGlossStyle = GlossStyle.frost;

/// شريط لمّاع: خلفية زرقا متدرجة، الاسم برتقالي، وأيقونة صغيرة جانبه.
class GlossRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sub;
  final VoidCallback? onTap;

  /// نسخة صغيرة هادية: من غير لون برتقالي ومن غير تدرّج أزرق لامع.
  final bool compact;

  /// أقصى عدد سطور لعنوان الصف (عناوين الصفحات الطويلة بتتقص بدل ما تعمل صف طويل).
  final int labelLines;
  const GlossRow({super.key, required this.icon, required this.label, this.sub, this.onTap, this.compact = false, this.labelLines = 3});

  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    // الصفوف بقت بنفس ستايل الهوم: خلفية غامقة مسطّحة، خط فاصل رفيع بلون
    // الحدود الأزرق الباهت، عنوان أبيض، والمميز بس هو اللون السماوي الصغير.
    if (!compact) return _flat(context, on);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: (compact || !on)
                  ? (compact
                      ? null
                      : const LinearGradient(colors: [Color(0xFF243043), Color(0xFF151B27)]))
                  : (kGlossStyle == GlossStyle.gradient
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF122033), Color(0xFF080D16)],
                        )
                      : null),
              color: compact
                  ? Colors.white.withValues(alpha: 0.055)
                  : (on
                      ? (kGlossStyle == GlossStyle.frost
                          ? Colors.white.withValues(alpha: 0.07)
                          : Colors.white.withValues(alpha: 0.045))
                      : null),
              border: Border.all(
                color: Colors.white.withValues(alpha: compact ? 0.12 : (on ? 0.16 : 0.10)),
                width: 1,
              ),
              boxShadow: null,
            ),
            child: _frost(on: on && !compact && kGlossStyle == GlossStyle.frost, child: Stack(
              children: [
                // لمعة فوق
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: 22,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.white.withValues(alpha: on ? 0.22 : 0.06), Colors.white.withValues(alpha: 0.0)],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(compact ? 11 : 14, compact ? 9 : 13, compact ? 11 : 14, compact ? 9 : 13),
                  child: Row(
                    children: [
                      Container(
                        width: compact ? 30 : 38,
                        height: compact ? 30 : 38,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: compact ? 0.10 : 0.14),
                          borderRadius: BorderRadius.circular(compact ? 9 : 11),
                          border: Border.all(color: Colors.white.withValues(alpha: compact ? 0.16 : 0.22)),
                        ),
                        child: Icon(icon, color: Colors.white.withValues(alpha: compact ? 0.85 : 1), size: compact ? 17 : 21),
                      ),
                      SizedBox(width: compact ? 10 : 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label,
                                maxLines: labelLines,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    color: compact
                                        ? Colors.white.withValues(alpha: on ? 0.92 : 0.45)
                                        : (on ? cyan : Colors.white.withValues(alpha: 0.45)),
                                    fontSize: compact ? 14 : 16.5,
                                    fontWeight: compact ? FontWeight.w700 : FontWeight.w800)),
                            if (sub != null) ...[
                              const SizedBox(height: 3),
                              Text(sub!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.white.withValues(alpha: on ? 0.80 : 0.35), fontSize: compact ? 10.5 : 11.5, height: 1.4)),
                            ],
                          ],
                        ),
                      ),
                      if (on) Icon(Icons.chevron_left, color: Colors.white.withValues(alpha: 0.8), size: 22),
                    ],
                  ),
                ),
              ],
            )),
          ),
        ),
      ),
    );
  }

  Widget _flat(BuildContext context, bool on) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.white.withValues(alpha: 0.03),
        child: Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF)))),
          padding: const EdgeInsets.fromLTRB(4, 15, 4, 15),
          child: Row(
            children: [
              Icon(icon, color: on ? const Color(0xFF267AFF) : Colors.white24, size: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: labelLines,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: on ? Colors.white : Colors.white.withValues(alpha: 0.38),
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    if (sub != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        sub!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.58), fontSize: 13, fontWeight: FontWeight.w500, height: 1.35),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_left, size: 20, color: Colors.white.withValues(alpha: on ? 0.30 : 0.12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _frost({required bool on, required Widget child}) => on
      ? BackdropFilter(filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14), child: child)
      : child;
}

/// آية اليوم: عنوان + تاريخ + نص الآية.
class TodaysVerseCard extends StatelessWidget {
  const TodaysVerseCard({super.key});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return FutureBuilder<(String, String)?>(
      future: HomeCardsScreen.todaysVerse(),
      builder: (context, snap) {
        final v = snap.data;
        if (v == null) return const SizedBox.shrink();
        final now = DateTime.now();
        final date = '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cyan.withValues(alpha: 0.22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text('آية اليوم', style: const TextStyle(color: cyan, fontSize: 13, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Text(date, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 11.5)),
                ],
              ),
              const SizedBox(height: 8),
              Text(v.$1,
                  textAlign: TextAlign.right,
                  style: TextStyle(color: fg, fontSize: 15, height: 1.85, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(v.$2, textAlign: TextAlign.left, style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 11)),
            ],
          ),
        );
      },
    );
  }
}

/// صف «قراءات اليوم» بالتاريخ القبطي وإنجيل القداس.
class ReadingsGlossRow extends StatelessWidget {
  const ReadingsGlossRow({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DailyReadings?>(
      future: DailyReadingsStore.forDate(DateTime.now()),
      builder: (context, snap) {
        final d = snap.data;
        var sub = 'القطمارس وتذكارات اليوم';
        if (d != null) {
          String? gospel;
          for (final s in d.services) {
            for (final r in s.readings) {
              if (r.type.contains('إنجيل')) {
                gospel = r.ref;
                break;
              }
            }
            if (gospel != null) break;
          }
          sub = gospel == null ? d.coptic : '${d.coptic} · إنجيل القداس: $gospel';
        }
        return GlossRow(
          icon: Icons.today_outlined,
          label: 'قراءات اليوم',
          sub: sub,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyReadingsScreen())),
        );
      },
    );
  }
}

/// «تقدمك في الكتاب»: عداد حقيقي من الإصحاحات المقروءة.
class BibleProgressCard extends StatelessWidget {
  const BibleProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Bible.loaded) {
      return FutureBuilder<void>(
        future: Bible.load(),
        builder: (context, snap) =>
            snap.connectionState == ConnectionState.done ? _card(context) : const SizedBox(height: 60),
      );
    }
    return _card(context);
  }

  Widget _card(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    {
      {
        var otT = 0, ntT = 0, otR = 0, ntR = 0;
        for (var i = 0; i < Bible.books.length; i++) {
          final b = Bible.books[i];
          if (b.ot) {
            otT += b.chapterCount;
          } else {
            ntT += b.chapterCount;
          }
          for (var c = 1; c <= b.chapterCount; c++) {
            if (AppState.readChapters.contains('$i:$c')) {
              if (b.ot) {
                otR++;
              } else {
                ntR++;
              }
            }
          }
        }
        final t = otT + ntT, r = otR + ntR;
        if (t == 0) return const SizedBox(height: 60);
        String pct(int a, int b) =>
            b == 0 ? isoNum('٠٪') : (a > 0 && a * 100 < b ? 'أقل من ${isoNum('١٪')}' : isoNum('${arNum((a * 100 / b).round())}٪'));
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.insights_rounded, color: cyan.withValues(alpha: 0.85), size: 16),
                  const SizedBox(width: 7),
                  Text('تقدمك في الكتاب', style: TextStyle(color: fg.withValues(alpha: 0.92), fontSize: 13, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text(pct(r, t), textDirection: TextDirection.ltr, style: TextStyle(color: cyan.withValues(alpha: 0.9), fontSize: 14, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: r / t,
                  minHeight: 5,
                  backgroundColor: Colors.white.withValues(alpha: 0.10),
                  valueColor: const AlwaysStoppedAnimation(cyan),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                r == 0
                    ? 'العهد القديم ${pct(otR, otT)} · العهد الجديد ${pct(ntR, ntT)} · لسه ما بدأتش من ${isoNum(arNum(t))} إصحاح'
                    : 'العهد القديم ${pct(otR, otT)} · العهد الجديد ${pct(ntR, ntT)} · اقرأت ${isoNum(arNum(r))} من ${isoNum(arNum(t))} إصحاح',
                textAlign: TextAlign.right,
                style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 11.5),
              ),
            ],
          ),
        );
      }
    }
  }
}

/// «خطة القراءة»: الورد الجاي وعدّاد الإنجاز.
class PlanItem extends StatelessWidget {
  const PlanItem({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Bible.loaded) {
      return FutureBuilder<void>(
        future: Bible.load(),
        builder: (context, snap) => snap.connectionState == ConnectionState.done ? _row(context) : const SizedBox.shrink(),
      );
    }
    return _row(context);
  }

  Widget _row(BuildContext context) {
    {
      {
        Plans.build();
        if (Plans.all.isEmpty) return const SizedBox.shrink();
        final plan = Plans.all.first;
        var done = 0;
        PlanDay? next;
        for (final d in plan.days) {
          if (AppState.isPlanDayDone(plan.id, d.day)) {
            done++;
          } else {
            next ??= d;
          }
        }
        final sub = next == null
            ? 'خلصت الخطة كاملة'
            : 'الورد الجاي: ${next.label} · خلصت ${isoNum(arNum(done))} من ${isoNum(arNum(plan.total))} يوم';
        return GlossRow(
          icon: Icons.checklist_rtl_rounded,
          label: 'خطة القراءة',
          sub: sub,
          compact: true,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlanScreen())),
        );
      }
    }
  }
}

/// «متابعة آخر قراءة»: آخر إصحاح اتفتح فعليًا.
class LastReadItem extends StatelessWidget {
  final VoidCallback onTap;
  const LastReadItem({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (AppState.lastBook.isEmpty) return const SizedBox.shrink();
    return GlossRow(
      icon: Icons.play_circle_outline_rounded,
      label: 'متابعة آخر قراءة',
      sub: '${AppState.lastBook} ${arNum(AppState.lastChapter)}',
      compact: true,
      onTap: onTap,
    );
  }
}
