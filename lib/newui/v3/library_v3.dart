import 'package:flutter/material.dart';

import 'v3.dart';

/// العلامات: حالة فاضية أو قائمة محفوظات.
class V3Bookmarks extends StatelessWidget {
  final VoidCallback? onBack;
  final ValueChanged<int>? onItem;
  final int navActive;
  final ValueChanged<int>? onNav;
  /// زرار «افتح الكتاب المقدس» في الحالة الفاضية.
  final VoidCallback? onOpenBible;
  /// (المرجع، السطر التحتي)
  final List<(String, String)> items;
  /// حذف علامة من جوه القايمة (٢٥/١٢) — الزرار في القراية والرئيسية بقى
  /// يفتح القايمة بدل ما يمسح.
  final ValueChanged<int>? onDelete;
  const V3Bookmarks({
    this.onBack,
    this.onItem,
    this.navActive = 4,
    this.onNav, this.onOpenBible, this.onDelete, super.key,
    this.items = const []});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    Flexible(
                        flex: 5,
                        child: V3PillHead(
                          title: 'العلامات',
                          sub: items.isEmpty
                              ? null
                              : isolateDigits('${items.length} محفوظة'),
                        )),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ]),
                  const SizedBox(height: 16),
                  if (items.isEmpty)
                    V3GlassBox(
                      padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(22), V3.h(18), V3.h(22)),
                      decoration: V3.card(strong: true),
                      child: Column(children: [
                        V3ClaudeRound(Icons.bookmark_border_rounded,
                            size: 52, onTap: onOpenBible),
                        const SizedBox(height: 12),
                        Text('لسه مفيش علامات', style: V3.ui(15, FontWeight.w700, V3.ink)),
                        const SizedBox(height: 4),
                        Text(
                            'اضغط أيقونة العلامة أثناء القراءة عشان تحفظ الإصحاح وترجع له بسهولة.',
                            textAlign: TextAlign.center,
                            style: V3.ui(11.5, FontWeight.w500, V3.ink2, h: 1.75)),
                        const SizedBox(height: 14),
                        V3Claude(
                            text: 'افتح الكتاب المقدس',
                            icon: Icons.menu_book_rounded,
                            height: V3.h(38),
                            onTap: onOpenBible),
                      ]),
                    )
                  else
                    for (var bi = 0; bi < items.length; bi++) ...[
                      V3Pressable(
                        glass: false,
                        onTap: onItem == null ? null : () => onItem!(bi),
                        builder: (p) => V3GlassBox(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                        decoration: V3Claude.row(radius: 8, pressed: p),
                        child: Row(children: [
                          V3BareIcon(
                            box: 34,
                            child: Icon(Icons.bookmark_rounded, size: V3.h(24), color: V3.cyan),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(western(items[bi].$1), style: V3.ui(13.5, FontWeight.w700, V3.ink)),
                              const SizedBox(height: 2),
                              Text(western(items[bi].$2), style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                            ]),
                          ),
                          if (onDelete != null)
                            V3Pressable(
                              glass: false,
                              radius: 8,
                              onTap: () => onDelete!(bi),
                              builder: (pp) => Padding(
                                padding: const EdgeInsets.all(4),
                                child: Icon(Icons.delete_outline_rounded,
                                    size: 19,
                                    color: pp ? V3.cyan : V3.ink3),
                              ),
                            ),
                          Icon(Icons.chevron_right_rounded, size: 20, color: V3.ink3),
                        ]),
                      ),
                      ),
                      const SizedBox(height: 8),
                    ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// الإحصائيات: أرقام السمع والقراءة.
class V3Stats extends StatelessWidget {
  final VoidCallback? onBack;
  final ValueChanged<int>? onItem;
  final int navActive;
  final ValueChanged<int>? onNav;
  final int todayMinutes;
  final double totalHours;
  final int streakDays;
  final int readChapters;
  final int totalChapters;

  /// دقايق السمع في آخر ٧ أيام (الأقدم الأول، وآخرهم النهاردة).
  final List<int> weekMinutes;

  /// أكثر الأسفار قراءة: (اسم السفر، عدد الإصحاحات المقروءة).
  final List<(String, int)> topBooks;

  /// هدف السمع اليومي بالدقايق.
  final int goalMinutes;

  /// عدد الأسفار اللي خلصت.
  final int completedBooks;
  const V3Stats({
    this.onBack,
    this.onItem,
    this.navActive = 4,
    this.onNav,
    super.key,
    this.todayMinutes = 0,
    this.totalHours = 0,
    this.streakDays = 0,
    this.readChapters = 0,
    this.totalChapters = 0,
    this.weekMinutes = const [],
    this.topBooks = const [],
    this.goalMinutes = 30,
    this.completedBooks = 0,
  });

  Widget _tile(String label, String value, IconData icon) => Expanded(
        child: V3GlassBox(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: V3.card(radius: 18),
          child: Column(children: [
            V3BareIcon(
              box: 34,
              child: Icon(icon, size: V3.h(24), color: V3.cyan),
            ),
            const SizedBox(height: 8),
            Text(isolateDigits(value), style: V3.ui(17, FontWeight.w800, V3.ink)),
            const SizedBox(height: 2),
            Text(label, style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
          ]),
        ),
      );

  static const _weekdayNames = [
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'
  ];

  /// حرف واحد لكل يوم جوه مربعات «أيام متتالية» (ماركو ٢٢/١٢):
  /// سبت/أحد/اتنين/تلات/أربع/خميس/جمعة = س/ح/ن/ث/ر/خ/ج.
  /// الترتيب زي DateTime.weekday (الاتنين = ١).
  static const _weekdayLetters = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];

  /// هدف النهاردة: دايرة التقدّم + الدقايق.
  Widget _goalCard() {
    final pct = goalMinutes == 0
        ? 0.0
        : (todayMinutes / goalMinutes).clamp(0.0, 1.0).toDouble();
    final left = goalMinutes - todayMinutes;
    return V3GlassBox(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: V3.card(strong: true),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('هدف اليوم', style: V3.ui(13.5, FontWeight.w800, V3.ink)),
            const SizedBox(height: 4),
            Text(
                left > 0
                    ? 'فاضل ${isolateDigits('$left')} دقيقة وتكون خلّصت وعدك'
                    : 'خلّصت هدف النهاردة',
                style: V3.ui(11, FontWeight.w500, V3.ink3)),
          ]),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: V3.h(88),
          height: V3.h(88),
          child: Stack(alignment: Alignment.center, children: [
            SizedBox(
              width: V3.h(88),
              height: V3.h(88),
              child: CircularProgressIndicator(
                value: pct,
                strokeWidth: 6,
                backgroundColor: V3.veil(0.10),
                valueColor: AlwaysStoppedAnimation(V3.cyan),
              ),
            ),
            // النص كله جوه الدايرة (ماركو ٢٢/١٢: «18 دقيقة خارجة برة الدايرة»).
            SizedBox(
              width: V3.h(62),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(isolateDigits('$todayMinutes'),
                    style: V3.ui(19, FontWeight.w800, V3.ink)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('من ${isolateDigits('$goalMinutes')} دقيقة',
                      maxLines: 1,
                      style: V3.ui(9, FontWeight.w500, V3.ink3)),
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  /// مربع يوم واحد في «أيام متتالية» — وحرفه جواه (ماركو ٢٢/١٢):
  /// المربع الغامق (مفيش سمع) يفضل غامق والحرف بتاعه لسه باين.
  Widget _dayBox(int i) {
    final on = i < weekMinutes.length && weekMinutes[i] > 0;
    final wd = DateTime.now().subtract(Duration(days: 6 - i)).weekday;
    return Container(
      height: V3.h(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: on
            ? V3.cyan.withValues(alpha: 0.85)
            : V3.veil(0.08),
      ),
      // الحرف في نص المربع بالظبط أفقياً ورأسياً (ماركو ٢٢/١٢).
      child: Center(
        child: Text(
          _weekdayLetters[wd - 1],
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          style: V3.ui(9.5, FontWeight.w700,
                  on ? const Color(0xFF071B3B) : V3.ink.withValues(alpha: 0.9))
              .copyWith(height: 1.0),
        ),
      ),
    );
  }

  /// أيام متتالية + نقط آخر ٧ أيام.
  Widget _streakCard() => Expanded(
        child: V3GlassBox(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: V3.card(radius: 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('أيام متتالية', style: V3.ui(12, FontWeight.w700, V3.ink)),
              const Spacer(),
              Text(isolateDigits('$streakDays'),
                  style: V3.ui(17, FontWeight.w800, V3.cyan)),
            ]),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) const SizedBox(width: 4),
                  Expanded(child: _dayBox(i)),
                ],
              ],
            ),
          ]),
        ),
      );

  /// أكثر سفر قُرأ.
  Widget _topBookCard() {
    final top = topBooks.isEmpty ? ('', 0) : topBooks.first;
    return Expanded(
      child: V3GlassBox(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        decoration: V3.card(radius: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('أكثر سفر', style: V3.ui(12, FontWeight.w700, V3.ink)),
          const SizedBox(height: 10),
          Text(top.$1.isEmpty ? 'لسه مفيش' : top.$1,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: V3.ui(14, FontWeight.w800, V3.cyan)),
          const SizedBox(height: 3),
          Text(
              top.$2 == 0
                  ? 'ابدأ قراية أول إصحاح'
                  : '${isolateDigits('${top.$2}')} إصحاح مقروء',
              style: V3.ui(10, FontWeight.w500, V3.ink3)),
        ]),
      ),
    );
  }

  /// آخر ٧ أيام: أعمدة دقايق السمع.
  Widget _weekCard() {
    final maxV = weekMinutes.isEmpty
        ? 0
        : weekMinutes.reduce((a, b) => a > b ? a : b);
    final today = DateTime.now();
    return V3GlassBox(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: V3.card(strong: true),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('آخر ٧ أيام', style: V3.ui(13, FontWeight.w700, V3.ink)),
          const Spacer(),
          Text(
              '${isolateDigits('${weekMinutes.fold<int>(0, (a, b) => a + b)}')} دقيقة سمع',
              style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
        ]),
        const SizedBox(height: 10),
        SizedBox(
          height: V3.h(86),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: V3.h(56) *
                            (maxV == 0
                                ? 0.06
                                : (i < weekMinutes.length
                                        ? weekMinutes[i] / maxV
                                        : 0)
                                    .clamp(0.06, 1.0)),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          color: i == 6
                              ? V3.cyan
                              : V3.cyan.withValues(alpha: 0.45),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                          _weekdayNames[
                              today.subtract(Duration(days: 6 - i)).weekday - 1],
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          style: V3.ui(8, FontWeight.w500, V3.ink3)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ]),
    );
  }

  /// أكثر الأسفار قراءة: أعلى ٣ أسفار.
  Widget _topBooksCard() => V3GlassBox(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
        decoration: V3.card(radius: 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('أكثر الأسفار قراءة', style: V3.ui(13, FontWeight.w700, V3.ink)),
          const SizedBox(height: 4),
          for (var i = 0; i < topBooks.length && i < 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Text(topBooks[i].$1, style: V3.ui(12.5, FontWeight.w600, V3.ink2)),
                const Spacer(),
                Text('${isolateDigits('${topBooks[i].$2}')} إصحاح',
                    style: V3.ui(11, FontWeight.w600, V3.cyan)),
              ]),
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final pct = totalChapters == 0 ? 0.0 : readChapters / totalChapters;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    Flexible(
                        flex: 5,
                        child: V3PillHead(
                            title: 'الإحصائيات', sub: 'السمع والقراءة')),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ]),
                  const SizedBox(height: 14),
                  // هدف اليوم (ماركو ٢٢/١٢): دايرة التقدّم والدقايق الحقيقية.
                  _goalCard(),
                  const SizedBox(height: 10),
                  Row(children: [
                    _streakCard(),
                    const SizedBox(width: 10),
                    _topBookCard(),
                  ]),
                  const SizedBox(height: 10),
                  _weekCard(),
                  if (topBooks.length > 1) ...[
                    const SizedBox(height: 10),
                    _topBooksCard(),
                  ],
                  const SizedBox(height: 10),
                  // الدقايق والأيام المتتالية بقوا فوق في كروت الحالة،
                  // فمش بنكررهم هنا تاني.
                  Row(children: [
                    _tile(unitOf(totalHours.round(), 'ساعة السمع', 'ساعتان السمع', 'ساعات السمع'),
                        '${totalHours.round()}', Icons.headphones_rounded),
                    const SizedBox(width: 10),
                    _tile(unitOf(readChapters, 'إصحاح مقروء', 'إصحاحان مقروءان', 'إصحاحات مقروءة'),
                        '$readChapters', Icons.menu_book_rounded),
                  ]),
                  const SizedBox(height: 12),
                  V3GlassBox(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    decoration: V3.card(strong: true),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text('تقدّم القراءة', style: V3.ui(13, FontWeight.w700, V3.ink)),
                        const Spacer(),
                        Text(isolateDigits('${(pct * 100).round()}%'),
                            style: V3.ui(12.5, FontWeight.w700, V3.cyan)),
                      ]),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 6,
                          backgroundColor: const Color(0xFF12325A),
                          valueColor: AlwaysStoppedAnimation(V3.cyan),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                          '${isolateDigits('$readChapters')} من ${arCount(totalChapters, 'أصحاح واحد', 'أصحاحين', 'أصحاحات', 'أصحاحًا')}',
                          style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                    ]),
                  ),
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// خطة القراءة: كروت الخطط الحقيقية.
class V3Plan extends StatelessWidget {
  final VoidCallback? onBack;
  final ValueChanged<int>? onItem;
  final int navActive;
  final ValueChanged<int>? onNav;
  /// (العنوان، السطر التحتي، عدد الأيام)
  final List<(String, String, int)> plans;
  const V3Plan({
    this.onBack,
    this.onItem,
    this.navActive = 4,
    this.onNav,super.key, this.plans = const []});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    Flexible(
                        flex: 5,
                        child: V3PillHead(
                            title: 'خطة القراءة',
                            sub: arCount(plans.length, 'خطة واحدة', 'خطتان',
                                'خطط', 'خطة'))),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ]),
                  const SizedBox(height: 14),
                  for (var pi = 0; pi < plans.length; pi++) ...[
                    Builder(builder: (ctx) {
                      final p = plans[pi];
                      return V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      // كارت مسطح بخط فاصل رفيع تحته، مش زجاج (ماركو ٢١/١٢).
                      decoration: V3Claude.row(radius: 18),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          V3BareIcon(
                            box: 34,
                            child: Icon(Icons.event_available_rounded, size: V3.h(24), color: V3.cyan),
                          ),
                          const SizedBox(width: 10),
                          // عنوان الخطة ووصفها على سطر واحد (ماركو ٢١/١٢ —
                          // نفس التقويم والقراءات)، عشان ارتفاع الكارت يقل.
                          Expanded(
                            child: Row(children: [
                              Flexible(
                                child: Text(western(p.$1),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: V3.ui(14.5, FontWeight.w700, V3.ink)),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(western(p.$2),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                              ),
                            ]),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        Row(children: [
                          V3Claude(
                            text: 'ابدأ الخطة',
                            icon: Icons.play_arrow_rounded,
                            height: V3.h(34),
                            onTap: onItem == null ? null : () => onItem!(pi),
                          ),
                          const SizedBox(width: 8),
                          V3PlainTag(arCount(p.$3, 'يوم واحد', 'يومان', 'أيام', 'يومًا')),
                        ]),
                      ]),
                    );
                    }),
                    const SizedBox(height: 10),
                  ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
