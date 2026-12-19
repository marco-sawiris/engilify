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
  const V3Bookmarks({
    this.onBack,
    this.onItem,
    this.navActive = 4,
    this.onNav, this.onOpenBible, super.key, this.items = const []});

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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: [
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
                    Container(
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
                        onTap: onItem == null ? null : () => onItem!(bi),
                        builder: (p) => Container(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                        decoration: V3Claude.row(radius: 16, pressed: p),
                        child: Row(children: [
                          Container(
                            width: 34,
                            height: V3.h(34),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(11),
                              color: V3.cyan.withValues(alpha: 0.10),
                              border: Border.all(color: V3.cyan.withValues(alpha: 0.40)),
                            ),
                            child: const Icon(Icons.bookmark_rounded, size: 17, color: V3.cyan),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(western(items[bi].$1), style: V3.ui(13.5, FontWeight.w700, V3.ink)),
                              const SizedBox(height: 2),
                              Text(western(items[bi].$2), style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                            ]),
                          ),
                          const Icon(Icons.chevron_right_rounded, size: 20, color: V3.ink3),
                        ]),
                      ),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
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
  });

  Widget _tile(String label, String value, IconData icon) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: V3.card(radius: 18),
          child: Column(children: [
            Container(
              width: 34,
              height: V3.h(34),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                color: V3.cyan.withValues(alpha: 0.10),
                border: Border.all(color: V3.cyan.withValues(alpha: 0.40)),
              ),
              child: Icon(icon, size: 18, color: V3.cyan),
            ),
            const SizedBox(height: 8),
            Text(isolateDigits(value), style: V3.ui(17, FontWeight.w800, V3.ink)),
            const SizedBox(height: 2),
            Text(label, style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
          ]),
        ),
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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: [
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
                  Row(children: [
                    _tile(unitOf(todayMinutes, 'دقيقة النهاردة', 'دقيقتان النهاردة', 'دقائق النهاردة'),
                        '$todayMinutes', Icons.timer_outlined),
                    const SizedBox(width: 10),
                    _tile(unitOf(totalHours.round(), 'ساعة السمع', 'ساعتان السمع', 'ساعات السمع'),
                        '${totalHours.round()}', Icons.headphones_rounded),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    _tile(unitOf(streakDays, 'يوم متتالي', 'يومان متتاليان', 'أيام متتالية'),
                        '$streakDays', Icons.local_fire_department_rounded),
                    const SizedBox(width: 10),
                    _tile(unitOf(readChapters, 'إصحاح مقروء', 'إصحاحان مقروءان', 'إصحاحات مقروءة'),
                        '$readChapters', Icons.menu_book_rounded),
                  ]),
                  const SizedBox(height: 12),
                  Container(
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
                          valueColor: const AlwaysStoppedAnimation(V3.cyan),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                          '${isolateDigits('$readChapters')} من ${arCount(totalChapters, 'أصحاح واحد', 'أصحاحين', 'أصحاحات', 'أصحاحًا')}',
                          style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                    ]),
                  ),
                ],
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
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: [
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
                      return Container(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3Claude.shell(radius: 18),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Container(
                            width: 34,
                            height: V3.h(34),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(11),
                              color: V3.cyan.withValues(alpha: 0.10),
                              border: Border.all(color: V3.cyan.withValues(alpha: 0.40)),
                            ),
                            child: const Icon(Icons.event_available_rounded,
                                size: 18, color: V3.cyan),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(western(p.$1), style: V3.ui(14.5, FontWeight.w700, V3.ink)),
                              const SizedBox(height: 3),
                              Text(western(p.$2), style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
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
                          V3ClaudeChip(arCount(p.$3, 'يوم واحد', 'يومان', 'أيام', 'يومًا')),
                        ]),
                      ]),
                    );
                    }),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
