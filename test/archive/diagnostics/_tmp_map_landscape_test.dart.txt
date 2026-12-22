import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'player_test.dart' show loadCairo;

const Color _navy = Color(0xFF070D1C);
const Color _card = Color(0xFF0E1730);
const Color _card2 = Color(0xFF121D3A);
const Color _edge = Color(0xFF1E3A6E);
const Color _cyan = Color(0xFF35D0FF);
const Color _blue = Color(0xFF267AFF);
const Color _dim = Color(0xFF93A4C4);
const Color _white = Color(0xFFF2F6FF);

TextStyle _t(double s, Color c, {FontWeight w = FontWeight.w700, double h = 1.3}) => TextStyle(
    fontFamily: 'Cairo', fontSize: s, color: c, fontWeight: w, height: h, decoration: TextDecoration.none);

class Opt {
  final String label;
  final String? sub;
  final String? tag;
  final bool highlight;
  const Opt(this.label, {this.sub, this.tag, this.highlight = false});
}

Widget _optionBox(Opt o, int i) => Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: o.highlight ? _cyan : _edge, width: o.highlight ? 1.6 : 1.1),
      ),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: _blue.withValues(alpha: 0.3), shape: BoxShape.circle),
            child: Text('$i', style: _t(11.5, _white, w: FontWeight.w800)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(o.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: _t(15, _white)),
                if (o.sub != null)
                  Text(o.sub!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: _t(11.5, _dim, w: FontWeight.w500)),
              ],
            ),
          ),
          if (o.tag != null) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: _cyan.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
              child: Text(o.tag!, style: _t(10.5, _cyan, w: FontWeight.w700)),
            ),
          ],
        ],
      ),
    );

Widget _destBox(Opt o) => Container(
      height: 88,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: _card2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _blue.withValues(alpha: 0.55), width: 1.1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(o.label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: _t(14.5, _white)),
                if (o.sub != null)
                  Text(o.sub!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: _t(11.5, _dim, w: FontWeight.w500)),
              ],
            ),
          ),
          if (o.tag != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: _cyan.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
              child: Text(o.tag!, style: _t(11, _cyan, w: FontWeight.w800)),
            ),
          ],
        ],
      ),
    );

Widget _arrow({double? height}) => SizedBox(
      width: 44,
      height: height,
      child: const Directionality(
        textDirection: TextDirection.ltr,
        child: Icon(Icons.arrow_back_rounded, size: 24, color: Color(0xFF35D0FF)),
      ),
    );

Widget page({
  required String num,
  required String screenTitle,
  required String screenSub,
  required List<Opt> options,
  required List<Opt> dests,
}) {
  final rows = <Widget>[
    // رأس الجدول
    Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(flex: 5, child: Text('الشاشة اللي قدامه', textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: _t(12.5, _dim))),
          const SizedBox(width: 44),
          Expanded(flex: 6, child: Text('اللي بيتفتح لما يدوس', textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: _t(12.5, _dim))),
        ],
      ),
    ),
  ];

  if (dests.length == 1 && options.length > 1) {
    final h = options.length * 96.0 - 8;
    rows.add(Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 5,
          child: Column(
            children: [
              for (var i = 0; i < options.length; i++)
                Padding(padding: const EdgeInsets.only(bottom: 8), child: _optionBox(options[i], i + 1)),
            ],
          ),
        ),
        _arrow(height: h),
        Expanded(
          flex: 6,
          child: SizedBox(
            height: h,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: _card2,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _blue.withValues(alpha: 0.55), width: 1.1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(dests.first.label,
                            textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: _t(17, _white, w: FontWeight.w800)),
                      ),
                      if (dests.first.tag != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: _cyan.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(20)),
                          child: Text(dests.first.tag!, style: _t(11, _cyan, w: FontWeight.w800)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (dests.first.sub != null)
                    Text(dests.first.sub!,
                        textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: _t(12.5, _dim, w: FontWeight.w500, h: 1.6)),
                  const SizedBox(height: 10),
                  Text('السبعة كلهم بيفتحوا نفس الشاشة، وكل يوم بيجيب ألحانه هو بس.',
                      textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: _t(12, _cyan, w: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ),
      ],
    ));
  } else {
    for (var i = 0; i < options.length; i++) {
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Expanded(flex: 5, child: _optionBox(options[i], i + 1)),
          _arrow(),
          Expanded(flex: 6, child: _destBox(i < dests.length ? dests[i] : const Opt(''))),
        ]),
      ));
    }
  }

  return Container(
    color: _navy,
    padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
              decoration: BoxDecoration(color: _blue.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(20)),
              child: Text('صورة $num', style: _t(13, _white, w: FontWeight.w800)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text('خريطة تنقل الإبصلمودية',
                  textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: _t(21, _white, w: FontWeight.w800)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                decoration: BoxDecoration(
                  color: _blue.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _cyan, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(screenTitle, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: _t(19, _white, w: FontWeight.w800)),
                    if (screenSub.isNotEmpty)
                      Text(screenSub, textDirection: TextDirection.rtl, textAlign: TextAlign.right, style: _t(12, _dim, w: FontWeight.w500)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 44),
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'اقرا من اليمين: الشاشة على اليمين، وكل صف فيها بيفتح اللي قصاده على الشمال',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: _t(12, _dim, w: FontWeight.w500, h: 1.5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...rows,
      ],
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadCairo();
  });

  Future<void> shot(WidgetTester tester, Widget w, String name) async {
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Directionality(textDirection: TextDirection.rtl, child: SingleChildScrollView(child: w)),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 600));
    });
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('render_phone/$name.png'));
  }

  testWidgets('map landscape pages', (tester) async {
    tester.view.physicalSize = const Size(2000, 1900);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    await shot(
      tester,
      page(
        num: '١ من ٥',
        screenTitle: 'شاشة الإبصلمودية',
        screenSub: '43 مدخل · 800 مقطع',
        options: const [
          Opt('بحث في ألحان الإبصلمودية', sub: '43 مدخل + 800 عنوان مقطع · أقصى 80 نتيجة', tag: 'فرع جانبي'),
          Opt('تسبحة يوم الأحد', sub: 'بيتغير مع اليوم الطقسي: بعد 5م القاهرة بيعتبر بكرة', highlight: true),
          Opt('اضف قديسين', sub: '30 ذكصولوجية'),
          Opt('ذكصولوجيات المناسبات والأعياد', sub: '39 لحنًا'),
          Opt('إبصاليات المناسبات والأعياد', sub: '11 إبصالية'),
          Opt('أقسام تانية', sub: '38 مدخل في 7 مجموعات'),
        ],
        dests: const [
          Opt('نتايج البحث', sub: 'بتفتح المدخل على المقطع اللي اتلاقى بالظبط'),
          Opt('قايمة الأيام السبعة', sub: '7 أيام · من 10 لـ 27 لحن', tag: 'صورة ٢'),
          Opt('شاشة اللحن — قايمة 30 مقطع', sub: 'نفس الشاشة اللي تحت في صورة ٥', tag: '30'),
          Opt('شاشة اللحن — قايمة 39 مقطع', sub: 'كل مقطع بياخدك لنصه', tag: '39'),
          Opt('شاشة اللحن — قايمة 11 مقطع', sub: 'نفس الشكل', tag: '11'),
          Opt('أقسام تانية', sub: '7 مجموعات، كل واحدة بتفتح شاشة اللحن', tag: 'صورة ٤'),
        ],
      ),
      'map-1',
    );

    await shot(
      tester,
      page(
        num: '٢ من ٥',
        screenTitle: 'قايمة الأيام السبعة',
        screenSub: 'جاية من صف «تسبحة يوم …» · اليوم الحالي عليه علامة «اليوم ·»',
        options: const [
          Opt('السبت', sub: '13 لحنًا'),
          Opt('الأحد', sub: '27 لحنًا · اليوم', highlight: true),
          Opt('الاثنين', sub: '12 لحنًا'),
          Opt('الثلاثاء', sub: '10 ألحان'),
          Opt('الأربعاء', sub: '10 ألحان'),
          Opt('الخميس', sub: '12 لحنًا'),
          Opt('الجمعة', sub: '10 ألحان'),
        ],
        dests: const [
          Opt('شاشة اليوم الواحد', sub: 'ألحان اليوم بالترتيب الطقسي، 10–27 صف، والضغط على أي لحن بيفتح المدخل الأصلي على المقطع ده', tag: 'صورة ٣'),
        ],
      ),
      'map-2',
    );

    await shot(
      tester,
      page(
        num: '٣ من ٥',
        screenTitle: 'شاشة اليوم الواحد',
        screenSub: 'عنوانها اسم اليوم، وجوّاها صفوف ألحانه',
        options: const [
          Opt('صفوف الألحان بالترتيب', sub: 'من 10 لـ 27 صف حسب اليوم'),
          Opt('اسم اللحن', sub: 'زي «لحن تين ثينو / قوموا يا بني النور»'),
          Opt('المقطع الأصلي', sub: 'الصف بيفتح المدخل بتاعه على نفس المقطع، مش نسخة تانية'),
        ],
        dests: const [
          Opt('شاشة اللحن', sub: 'بتفتح على المقطع اللي دوست عليه جوّه المدخل الأصلي', tag: 'صورة ٥'),
          Opt('شاشة اللحن', sub: 'نفس الشاشة، على المقطع ده'),
          Opt('شاشة اللحن', sub: 'نفس الشاشة، من غير أي تحويل'),
        ],
      ),
      'map-3',
    );

    await shot(
      tester,
      page(
        num: '٤ من ٥',
        screenTitle: 'أقسام تانية',
        screenSub: '38 مدخل في 7 مجموعات · جاية من آخر شاشة الإبصلمودية',
        options: const [
          Opt('التسبحة السنوية', sub: 'مدخل واحد · 16 مقطعًا'),
          Opt('الثيؤطوكيات', sub: 'مدخل واحد · ختام الثيؤطوكيات والطلبات، مقطعان'),
          Opt('الذكصولوجيات', sub: 'مدخل واحد · ذكصولوجيات باكر، 8 مقاطع'),
          Opt('أرباع الناقوس', sub: 'مدخل واحد · 34 مقطعًا'),
          Opt('تسبحة كيهك', sub: '9 مداخل · من 7 لـ 19 مقطعًا'),
          Opt('دلال شهر كيهك', sub: '12 مدخل · من 2 لـ 12 مقطعًا'),
          Opt('الدفنار', sub: '13 مدخل · 12 شهر × 30 يومًا + النسيء 6 أيام'),
        ],
        dests: const [
          Opt('شاشة اللحن', sub: 'كل مدخل في المجموعة بيفتح على قايمة مقاطعه', tag: 'صورة ٥'),
        ],
      ),
      'map-4',
    );

    await shot(
      tester,
      page(
        num: '٥ من ٥',
        screenTitle: 'شاشة اللحن',
        screenSub: 'آخر كل المسارات · عنوانها اسم المدخل',
        options: const [
          Opt('اسم المدخل', sub: 'ثابت في الشريط اللي فوق'),
          Opt('دروب داون المقاطع', sub: 'كل مقاطع المدخل مرقّمة، والضغط بينقلك'),
          Opt('ورقة النص', sub: 'عنوان المقطع بالأحمر، وتحته فقراته'),
          Opt('السابق / التالي', sub: 'تحت الورقة، ومعاهم «١ / ٢»'),
        ],
        dests: const [
          Opt('معناها: أنت جوّه أي مدخل', sub: 'المسار واحد مهما كان المدخل'),
          Opt('بتنقلك بين مقاطع نفس المدخل', sub: 'من غير رجوع للقايمة'),
          Opt('نص اللحن كامل', sub: 'الفقرة سطر، وفيه فواصل بصرية بين الفقرات'),
          Opt('مقطع واحد في المرة', sub: 'السابق والتالي بيفضلوا في نفس المدخل'),
        ],
      ),
      'map-5',
    );
  });
}
