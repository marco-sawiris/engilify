import 'package:flutter/material.dart';

import 'v3.dart';

/// شاشة الأجبية بالشكل المرجعي: شريط سواعي أفقي + كارت الساعة + صفوف الأقسام
/// + ميني بلير عائم + بار التنقل.
class V3Agpeya extends StatelessWidget {
  final List<String> hours;
  final int selectedHour;
  final String hourTitle;
  final String hourSub;

  /// شرائح تحت عنوان الساعة: «دلوقتي» / «آخر ما فتحت».
  final List<String> hourBadges;

  /// سطر توضيحي تحت الشرائح (زي «تسجيل واحد بيبدأ بالغروب وبعده النوم»).
  final String hourNote;
  final String fullDuration;
  final List<(String, String, int)> rows; // (عنوان، سطر تحت، نوع الأيقونة: 0 تشغيل، 1 سهم، 2 موجة)

  /// صف الصلاة اللي وقتها دلوقتي (شريحة «دلوقتي») — -1 = مفيش.
  final int nowRow;

  /// صف آخر صلاة اتفتحت (سطر «آخر ما فتحت») — -1 = مفيش.
  final int lastRow;

  /// ملاحظات تحت الصفوف: فهرس الصف → السطر (زي «تسجيل واحد بيبدأ بالغروب
  /// وبعده النوم»).
  final Map<int, String> notes;
  final bool playing;
  final String nowPos;
  final String totalPos;
  final double progress;

  /// القارئ المختار اللي الصوت هيشتغل بيه — والضغط عليه بيفتح اختيار القارئ.
  final String reader;
  final VoidCallback? onReader;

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
    this.hourBadges = const [],
    this.hourNote = '',
    this.fullDuration = '18:24',
    this.rows = const [],
    this.playing = true,
    this.nowPos = '04:12',
    this.totalPos = '18:24',
    this.progress = 0.23,
    this.reader = '',
    this.nowRow = -1,
    this.lastRow = -1,
    this.notes = const {},
    this.onReader,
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

  /// شريحة صغيرة تحت عنوان الصلاة.
  Widget _badge(String text, Color color, {bool strong = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: strong ? 0.16 : 0.08),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: color.withValues(alpha: strong ? 0.5 : 0.25)),
        ),
        child: Text(text,
            style: V3.ui(9.5, strong ? FontWeight.w800 : FontWeight.w600, color)),
      );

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
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    Expanded(
                        child: Center(
                            child: V3PillHead(
                                title: 'الأجبية',
                                sub: 'صلوات السواعي · صوت مسموع',
                                sound: true))),
                    V3IconBtn(Icons.search_rounded, onTap: onSearch),
                    const SizedBox(width: 12),
                    V3IconBtn(Icons.settings_outlined, onTap: onSettings),
                  ]),
                  const SizedBox(height: 14),
                  Center(child: Text('شريط السواعي', style: V3.ui(13, FontWeight.w700, V3.ink))),
                  const SizedBox(height: 8),
                  // الشريط كله داخل الشاشة: Wrap مضغوط بدل سكرول بيقص
                  // أول وآخر شيبس (ملاحظة ماركو ١٦ ديسمبر).
                  // شريط واحد بسكرول أفقي (مش Wrap): بيبدأ من باكر على اليمين
                  // والساعة المختارة بتفضل في النص.
                  SizedBox(
                    height: V3.h(40),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      controller: ScrollController(
                          initialScrollOffset:
                              ((selectedHour - 1).clamp(0, hours.length) * 72.0)),
                      itemCount: hours.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (_, i) => Center(
                        child: V3SelectChip(hours[i],
                            dense: true,
                            on: i == selectedHour,
                            onTap: onHour == null ? null : () => onHour!(i)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // كارت الساعة
                  V3GlassBox(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                    decoration: V3.card(strong: true),
                    child: Column(children: [
                      Text(hourTitle, style: V3.ui(21, FontWeight.w800, V3.ink)),
                      const SizedBox(height: 6),
                      Text(hourSub, style: V3.ui(11.5, FontWeight.w500, V3.ink2)),
                      // زي الشاشة القديمة بالحرف: «دلوقتي» شيبس زجاج خفيف بلون
                      // النص (مش سماوي)، و«آخر ما فتحت» نص سماوي من غير إطار.
                      if (hourBadges.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                for (final b in hourBadges)
                                  if (b == 'دلوقتي')
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.06),
                                        borderRadius: BorderRadius.circular(9),
                                        border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.14)),
                                      ),
                                      child: Text(b,
                                          style: V3.ui(9.5, FontWeight.w800,
                                              V3.ink.withValues(alpha: 0.8))),
                                    )
                                  else
                                    Text(b,
                                        style: V3.ui(11, FontWeight.w600,
                                            V3.cyan.withValues(alpha: 0.85))),
                              ]),
                        ),
                      if (hourNote.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(western(hourNote),
                              textAlign: TextAlign.center,
                              style: V3.ui(11, FontWeight.w500,
                                  V3.cyan.withValues(alpha: 0.8))),
                        ),
                      if (reader.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Center(
                          child: V3Pressable(
                            onTap: onReader,
                            builder: (p) => V3GlassBox(
                              padding: const EdgeInsets.fromLTRB(10, 5, 8, 5),
                              decoration: V3Claude.row(radius: 14, pressed: p),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.record_voice_over_rounded,
                                    size: 13, color: V3.cyan),
                                const SizedBox(width: 5),
                                Text('القارئ: $reader',
                                    style: V3.ui(11, FontWeight.w600, V3.ink2)),
                                const SizedBox(width: 3),
                                const Icon(Icons.expand_more_rounded,
                                    size: 15, color: V3.ink3),
                              ]),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      V3Claude(
                        text: 'تشغيل الصلاة كاملة بصوت مسموع',
                        icon: Icons.play_arrow_rounded,
                        height: V3.h(46),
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
                    V3Pressable(
                      onTap: onRow == null ? null : () => onRow!(ri),
                      builder: (p) => V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3Claude.row(radius: 16, pressed: p),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(western(rows[ri].$1), style: V3.ui(14, FontWeight.w700, V3.ink)),
                            const SizedBox(height: 3),
                            Text(western(rows[ri].$2),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                            if (ri == nowRow || ri == lastRow || notes[ri] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Wrap(spacing: 6, runSpacing: 4, children: [
                                  if (ri == nowRow)
                                    _badge('دلوقتي', V3.cyan, strong: true),
                                  if (ri == lastRow)
                                    _badge('آخر ما فتحت', V3.cyan),
                                  if (notes[ri] != null)
                                    Text(western(notes[ri]!),
                                        style: V3.ui(10, FontWeight.w500, V3.cyan)),
                                ]),
                              ),
                          ]),
                        ),
                        const SizedBox(width: 10),
                        if (rows[ri].$3 == 0)
                          V3ClaudeRound(Icons.play_arrow_rounded,
                              size: 32,
                              onTap: onRow == null ? null : () => onRow!(ri))
                        else if (rows[ri].$3 == 1)
                          const Icon(Icons.chevron_right_rounded, size: 20, color: V3.ink3)
                        else
                          const Icon(Icons.graphic_eq_rounded, size: 18, color: V3.cyan),
                      ]),
                    ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ]),
              ),
            ),
            if (playing)
              Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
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
