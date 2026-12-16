import 'package:flutter/material.dart';

import 'v3.dart';

/// شاشة الأجبية بالشكل المرجعي: شريط سواعي أفقي + كارت الساعة + صفوف الأقسام
/// + ميني بلير عائم + بار التنقل.
class V3Agpeya extends StatelessWidget {
  final List<String> hours;
  final int selectedHour;
  final String hourTitle;
  final String hourSub;
  final String fullDuration;
  final List<(String, String, int)> rows; // (عنوان، سطر تحت، نوع الأيقونة: 0 تشغيل، 1 سهم، 2 موجة)
  final bool playing;
  final String nowPos;
  final String totalPos;
  final double progress;

  /// الأفعال (فاضي = العنصر مش بيتضغط).
  final VoidCallback? onBack;
  final ValueChanged<int>? onHour;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;
  final VoidCallback? onSearch;
  final VoidCallback? onSettings;
  final ValueChanged<int>? onRow;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Agpeya({
    super.key,
    this.hours = const ['باكر', 'الثالثة', 'السادسة', 'التاسعة', 'الغروب', 'النوم', 'نصف الليل'],
    this.selectedHour = 1,
    this.hourTitle = 'صلاة الساعة الثالثة',
    this.hourSub = 'تذكار حلول الروح القدس · 18 دقيقة',
    this.fullDuration = '18:24',
    this.rows = const [],
    this.playing = true,
    this.nowPos = '04:12',
    this.totalPos = '18:24',
    this.progress = 0.23,
    this.onBack,
    this.onHour,
    this.onPlay,
    this.onPause,
    this.onSearch,
    this.onSettings,
    this.onRow,
    this.navActive = 2,
    this.onNav,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 92),
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: onBack,
                      child: const Icon(Icons.chevron_left_rounded,
                          size: 26, color: V3.ink2),
                    ),
                    const Spacer(),
                    const V3PillHead(title: 'الأجبية — صلوات السواعي', sub: 'صوت مسموع', sound: true),
                    const Spacer(),
                    GestureDetector(
                      onTap: onSearch,
                      child: const Icon(Icons.search_rounded, size: 21, color: V3.ink2),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: onSettings,
                      child: const Icon(Icons.settings_outlined, size: 21, color: V3.ink2),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Center(child: Text('شريط السواعي', style: V3.ui(13, FontWeight.w700, V3.ink))),
                  const SizedBox(height: 8),
                  // الشريط كله داخل الشاشة: Wrap مضغوط بدل سكرول بيقص
                  // أول وآخر شيبس (ملاحظة ماركو ١٦ ديسمبر).
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < hours.length; i++)
                        V3SelectChip(hours[i],
                            dense: true,
                            on: i == selectedHour,
                            onTap: onHour == null ? null : () => onHour!(i)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // كارت الساعة
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
                    decoration: V3.card(strong: true),
                    child: Column(children: [
                      Text(hourTitle, style: V3.ui(21, FontWeight.w800, V3.ink)),
                      const SizedBox(height: 6),
                      Text(hourSub, style: V3.ui(11.5, FontWeight.w500, V3.ink2)),
                      const SizedBox(height: 12),
                      V3Claude(
                        text: 'تشغيل الصلاة كاملة بصوت مسموع',
                        icon: Icons.play_arrow_rounded,
                        height: 46,
                        fontSize: 12.5,
                        fill: true,
                        onTap: onPlay,
                      ),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Icon(Icons.graphic_eq_rounded, size: 11, color: V3.cyan),
                        const SizedBox(width: 4),
                        Text('صوت مسموع', style: V3.ui(9.5, FontWeight.w500, V3.ink3)),
                        const SizedBox(width: 10),
                        Text(fullDuration, style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  for (var ri = 0; ri < rows.length; ri++) ...[
                    GestureDetector(
                      onTap: onRow == null ? null : () => onRow!(ri),
                      child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 11, 14, 11),
                      decoration: V3Claude.row(radius: 16),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(western(rows[ri].$1), style: V3.ui(14, FontWeight.w700, V3.ink)),
                            const SizedBox(height: 3),
                            Text(western(rows[ri].$2),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                          ]),
                        ),
                        const SizedBox(width: 10),
                        if (rows[ri].$3 == 0)
                          const V3ClaudeRound(Icons.play_arrow_rounded, size: 32)
                        else if (rows[ri].$3 == 1)
                          const Icon(Icons.chevron_right_rounded, size: 20, color: V3.ink3)
                        else
                          const Icon(Icons.graphic_eq_rounded, size: 18, color: V3.cyan),
                      ]),
                    ),
                    ),
                    const SizedBox(height: 9),
                  ],
                ],
              ),
            ),
            if (playing)
              Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E2138),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: V3.cardLine.withValues(alpha: 0.8)),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('قيد التشغيل · \u2066$nowPos / $totalPos\u2069',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: V3.ui(10.5, FontWeight.w600, V3.ink2)),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 3.5,
                          backgroundColor: const Color(0xFF12325A),
                          valueColor: const AlwaysStoppedAnimation(V3.cyan),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 10),
                  V3ClaudeRound(Icons.pause_rounded, size: 34, onTap: onPause),
                ]),
              ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
