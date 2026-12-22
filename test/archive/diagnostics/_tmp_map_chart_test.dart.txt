import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'player_test.dart' show loadCairo;

const Color _navy = Color(0xFF070D1C);
const Color _card = Color(0xFF0E1730);
const Color _edge = Color(0xFF1E3A6E);
const Color _cyan = Color(0xFF35D0FF);
const Color _blue = Color(0xFF267AFF);
const Color _dim = Color(0xFF93A4C4);
const Color _white = Color(0xFFF2F6FF);

TextStyle _t(double s, Color c, {FontWeight w = FontWeight.w700, double h = 1.35}) =>
    TextStyle(fontFamily: 'Cairo', fontSize: s, color: c, fontWeight: w, height: h, decoration: TextDecoration.none);

Widget _box({
  required String title,
  String? sub,
  String? tag,
  Color edge = _edge,
  Color accent = _blue,
  bool fill = true,
  bool dashed = false,
  Widget? child,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
    decoration: BoxDecoration(
      color: fill ? _card : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: dashed ? _cyan.withValues(alpha: 0.75) : edge, width: dashed ? 1.6 : 1.2),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 4, height: 17, decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: _t(17, _white), textDirection: TextDirection.rtl, textAlign: TextAlign.right)),
            if (tag != null) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: _cyan.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
                child: Text(tag, style: _t(11.5, _cyan, w: FontWeight.w600)),
              ),
            ],
          ],
        ),
        if (sub != null) ...[
          const SizedBox(height: 5),
          Text(sub, style: _t(13, _dim, w: FontWeight.w500, h: 1.6), textDirection: TextDirection.rtl, textAlign: TextAlign.right),
        ],
        if (child != null) ...[
          const SizedBox(height: 8),
          child,
        ],
      ],
    ),
  );
}

Widget _daysWrap() => Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.end,
      children: [
        for (final d in const [
          ('السبت', '13'),
          ('الأحد', '27'),
          ('الاثنين', '12'),
          ('الثلاثاء', '10'),
          ('الأربعاء', '10'),
          ('الخميس', '12'),
          ('الجمعة', '10'),
        ])
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: d.$1 == 'الأحد' ? _cyan.withValues(alpha: 0.16) : _navy,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: d.$1 == 'الأحد' ? _cyan : _edge, width: d.$1 == 'الأحد' ? 1.4 : 1),
            ),
            child: Text(
              '${d.$1} ${d.$2}',
              style: _t(12, d.$1 == 'الأحد' ? _cyan : _white, w: FontWeight.w600),
              textDirection: TextDirection.rtl,
            ),
          ),
      ],
    );

Widget _arrow({String? label}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Column(
      children: [
        Container(width: 2, height: 12, color: _edge),
        Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: _cyan),
        if (label != null) Text(label, style: _t(11, _dim, w: FontWeight.w500)),
      ],
    ),
  );
}

Widget _label(String s) => Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: _edge)),
          const SizedBox(width: 10),
          Text(s, style: _t(13, _cyan, w: FontWeight.w700)),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, color: _edge)),
        ],
      ),
    );

Widget _groupRow(String title, String count, {String? sub}) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(color: _blue.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(20)),
            child: Text(count, style: _t(12, _white, w: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _t(14.5, _white), textDirection: TextDirection.rtl, textAlign: TextAlign.right),
                if (sub != null) Text(sub, style: _t(11.5, _dim, w: FontWeight.w500), textDirection: TextDirection.rtl, textAlign: TextAlign.right),
              ],
            ),
          ),
        ],
      ),
    );


Widget _num(String n) => Container(
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: _blue.withValues(alpha: 0.28), shape: BoxShape.circle),
      child: Text(n, style: _t(12.5, _white, w: FontWeight.w800)),
    );

Widget _mainCard(String n, String title, {String? tag, String? sub}) => Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _edge, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _num(n),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: _t(17, _white), textDirection: TextDirection.rtl, textAlign: TextAlign.right)),
              if (tag != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: _cyan.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
                  child: Text(tag, style: _t(11.5, _cyan, w: FontWeight.w600)),
                ),
              ],
            ],
          ),
          if (sub != null) ...[
            const SizedBox(height: 5),
            Text(sub, style: _t(13, _dim, w: FontWeight.w500, h: 1.6), textDirection: TextDirection.rtl, textAlign: TextAlign.right),
          ],
        ],
      ),
    );

/// فرع داخل صف: خط على اليمين بيبيّن إن اللي جوّه تابع للصف اللي فوقه.
Widget _spine(List<Widget> kids) => Container(
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.only(right: 14),
      decoration: const BoxDecoration(border: Border(right: BorderSide(color: _edge, width: 2))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: kids),
    );

/// مسار الإبصلمودية كما هو في الكود.
Widget chart() {
  return Container(
    color: _navy,
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('خريطة التنقل في الإبصلمودية', style: _t(20, _white, w: FontWeight.w800), textDirection: TextDirection.rtl, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text('زي ما الشاشات بتفتح واحدة ورا التانية', style: _t(12.5, _dim, w: FontWeight.w500), textDirection: TextDirection.rtl, textAlign: TextAlign.center),
        const SizedBox(height: 14),

        // الجذر
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: _blue.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cyan, width: 1.6),
          ),
          child: Column(
            children: [
              Text('الإبصلمودية', style: _t(22, _white, w: FontWeight.w800), textDirection: TextDirection.rtl),
              Text('التسبحة السنوية والكيهكية · 43 مدخل · 800 مقطع', style: _t(12.5, _dim, w: FontWeight.w500), textDirection: TextDirection.rtl),
            ],
          ),
        ),

        _arrow(),

        // فرع جانبي: البحث
        _box(
          title: 'بحث في ألحان الإبصلمودية',
          tag: 'فرع جانبي',
          dashed: true,
          sub: 'بيدوّر في 43 مدخل + 800 عنوان مقطع (أقصى 80 نتيجة)\n'
              'النتيجة بتفتح المدخل على المقطع اللي اتلاقى بالظبط',
        ),

        _label('٤ صفوف أساسية · دول اللي بيتفتحوا من الشاشة دي'),

        // ١) تسبحة اليوم وتحتها مسارها
        _mainCard('١', 'تسبحة يوم الأحد', tag: 'بيتغير مع اليوم',
            sub: 'ألحان اليوم بالترتيب الطقسي\nالعنوان من اليوم الطقسي: بعد 5م القاهرة بيعتبر بكرة'),
        _spine([
          _arrow(label: 'بيفتح'),
          _box(
            title: 'قايمة الأيام السبعة',
            tag: '7',
            sub: 'اليوم الحالي عليه علامة «اليوم ·» (الأحد هنا)',
            child: _daysWrap(),
          ),
          _arrow(label: 'بيفتح'),
          _box(
            title: 'شاشة اليوم الواحد',
            tag: '10–27 لحن',
            sub: 'ألحانه بالترتيب، والضغط على أي لحن بيفتح المدخل الأصلي على المقطع ده',
          ),
          _arrow(label: 'بيفتح'),
          _box(title: 'شاشة اللحن', tag: 'تحت', accent: _cyan, sub: 'هي هي آخر كل المسارات، مفصّلة تحت'),
        ]),

        const SizedBox(height: 14),

        // ٢) اضف قديسين
        _mainCard('٢', 'اضف قديسين', tag: '30', sub: '30 ذكصولوجية (ps-07)\nبيفتح: شاشة اللحن على قايمة الـ 30 مقطع'),
        const SizedBox(height: 10),

        // ٣) ذكصولوجيات المناسبات والأعياد
        _mainCard('٣', 'ذكصولوجيات المناسبات والأعياد', tag: '39', sub: '39 لحنًا (ps-08)\nبيفتح: شاشة اللحن على قايمة الـ 39 مقطع'),
        const SizedBox(height: 10),

        // ٤) إبصاليات المناسبات والأعياد
        _mainCard('٤', 'إبصاليات المناسبات والأعياد', tag: '11', sub: '11 إبصالية (ps-09)\nبيفتح: شاشة اللحن على قايمة الـ 11 مقطع'),

        _label('أقسام تانية · 38 مدخل في 7 مجموعات'),

        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _edge, width: 1.2),
          ),
          child: Column(
            children: [
              _groupRow('التسبحة السنوية', '1', sub: 'التسبحة السنوية · 16 مقطعًا'),
              _groupRow('الثيؤطوكيات', '1', sub: 'ختام الثيؤطوكيات والطلبات · مقطعان'),
              _groupRow('الذكصولوجيات', '1', sub: 'ذكصولوجيات باكر · 8 مقاطع'),
              _groupRow('أرباع الناقوس', '1', sub: 'أرباع الناقوس · 34 مقطعًا'),
              _groupRow('تسبحة كيهك', '9', sub: 'كيهك 1…9 · من 7 لـ 19 مقطعًا'),
              _groupRow('دلال شهر كيهك', '12', sub: 'من 2 لـ 12 مقطعًا'),
              _groupRow('الدفنار', '13', sub: '12 شهر × 30 يومًا + النسيء 6 أيام'),
            ],
          ),
        ),
        _arrow(label: 'كل مدخل فيهم بيفتح شاشة اللحن'),

        // شاشة اللحن مفصّلة
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cyan, width: 1.6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(width: 4, height: 18, decoration: BoxDecoration(color: _cyan, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('شاشة اللحن', style: _t(17, _white), textDirection: TextDirection.rtl, textAlign: TextAlign.right),
                  ),
                  Text('آخر كل المسارات', style: _t(11.5, _cyan, w: FontWeight.w600)),
                ],
              ),
              const SizedBox(height: 10),
              // شريط العنوان
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(color: _navy, borderRadius: BorderRadius.circular(10), border: Border.all(color: _edge)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('اسم المدخل', style: _t(13.5, _white), textDirection: TextDirection.rtl, textAlign: TextAlign.right),
                    ),
                    Icon(Icons.chevron_left, size: 18, color: _dim),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // دروب داون
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(color: _navy, borderRadius: BorderRadius.circular(10), border: Border.all(color: _cyan.withValues(alpha: 0.5))),
                child: Row(
                  children: [
                    Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: _cyan),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text('دروب داون: كل مقاطع المدخل مرقّمة', style: _t(13, _white, w: FontWeight.w600), textDirection: TextDirection.rtl, textAlign: TextAlign.right),
                    ),
                    Text('N', style: _t(12, _cyan, w: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // ورقة النص
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(color: const Color(0xFFF4F6FA), borderRadius: BorderRadius.circular(10)),
                child: Column(
                  children: [
                    Text('عنوان المقطع بالأحمر', style: _t(14, const Color(0xFFC62828), w: FontWeight.w800), textDirection: TextDirection.rtl, textAlign: TextAlign.center),
                    const SizedBox(height: 6),
                    Text('نص اللحن: فقرات، كل فقرة في سطر', style: _t(12.5, const Color(0xFF1F2430), w: FontWeight.w500), textDirection: TextDirection.rtl, textAlign: TextAlign.center),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // شريط التنقل
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(color: _navy, borderRadius: BorderRadius.circular(10), border: Border.all(color: _edge)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('السابق', style: _t(12.5, _dim, w: FontWeight.w600)),
                    Text('١ / ٢', style: _t(12.5, _white, w: FontWeight.w700)),
                    Text('التالي', style: _t(12.5, _white, w: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void main() {
  testWidgets('psalmody map chart', (tester) async {
    await tester.runAsync(() async {
      await loadCairo();
    });
    tester.view.physicalSize = const Size(1000, 6400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(child: chart()),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/map-chart.png'));
  });
}
