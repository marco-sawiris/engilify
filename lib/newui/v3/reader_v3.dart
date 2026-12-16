import 'package:flutter/material.dart';

import 'v3.dart';

/// شاشة القراءة بالشكل الجديد: pill علوي، شريط أصحاحات بشكل كلود،
/// نص كتابي بخط نسخي مع أرقام آيات، وشريط أدوات سفلي + ميني بلير.
class V3Reader extends StatelessWidget {
  final String book;
  final int chapter;
  final List<String> verses;
  final int chapters;
  final bool playing;
  final String nowPos;
  final String totalPos;
  final double progress;
  const V3Reader({
    super.key,
    required this.book,
    required this.chapter,
    required this.verses,
    this.chapters = 21,
    this.playing = true,
    this.nowPos = '02:41',
    this.totalPos = '06:08',
    this.progress = 0.44,
    this.bookmarked = false,
    this.onBack,
    this.onChapter,
    this.onBookmark,
    this.onListen,
    this.onCommentary,
    this.onHighlight,
    this.onFont,
    this.navActive = 1,
    this.onNav,
  });

  /// الأفعال (فاضي = العنصر مش بيتضغط).
  final bool bookmarked;
  final VoidCallback? onBack;
  final ValueChanged<int>? onChapter;
  final VoidCallback? onBookmark;
  final VoidCallback? onListen;
  final VoidCallback? onCommentary;
  final VoidCallback? onHighlight;
  final VoidCallback? onFont;
  final int navActive;
  final ValueChanged<int>? onNav;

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
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 96),
                children: [
                  Row(children: [
                    GestureDetector(
                      onTap: onBack,
                      child: const Icon(Icons.chevron_left_rounded,
                          size: 26, color: V3.ink2),
                    ),
                    const Spacer(),
                    V3PillHead(title: book, sub: 'الأصحاح ${isolateDigits('$chapter')}', sound: true),
                    const Spacer(),
                    GestureDetector(
                      onTap: onBookmark,
                      child: Icon(
                          bookmarked
                              ? Icons.bookmark_rounded
                              : Icons.bookmark_border_rounded,
                          size: 21,
                          color: bookmarked ? V3.cyan : V3.ink2),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.more_horiz_rounded, size: 21, color: V3.ink2),
                  ]),
                  const SizedBox(height: 12),
                  // شريط الأصحاحات بشكل كلود
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: chapters,
                      separatorBuilder: (_, __) => const SizedBox(width: 7),
                      itemBuilder: (_, i) => V3SelectChip('${i + 1}',
                          on: i + 1 == chapter,
                          onTap: onChapter == null ? null : () => onChapter!(i + 1)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                    decoration: V3.card(strong: true),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text('$book $chapter', style: V3.ui(16, FontWeight.w800, V3.ink)),
                      const SizedBox(height: 10),
                      for (var i = 0; i < verses.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          // الرقم في أول الآية على اليمين (زي المطبوع)، والنص
                          // بعدّه مضبوط الطرفين. Row أضمن من WidgetSpan في الـbidi.
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(isolateDigits('${i + 1}'),
                                    style: V3.ui(10.5, FontWeight.w700, V3.cyan)),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: RichText(
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.justify,
                                  text: TextSpan(
                                    style: V3.scripture
                                        .copyWith(fontSize: 17, height: 1.95),
                                    text: verses[i],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    V3Claude(text: 'التفسير', icon: Icons.menu_book_rounded, height: 38, onTap: onCommentary),
                    const SizedBox(width: 8),
                    V3Claude(text: 'تلوين', icon: Icons.brush_rounded, height: 38, onTap: onHighlight),
                    const Spacer(),
                    V3ClaudeRound(Icons.text_fields_rounded, size: 38, onTap: onFont),
                  ]),
                ],
              ),
            ),
            if (!playing)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: V3Claude(
                  text: 'استمع لهذا الأصحاح',
                  icon: Icons.play_arrow_rounded,
                  height: 44,
                  fontSize: 12.5,
                  fill: true,
                  onTap: onListen,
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
                  const V3ClaudeRound(Icons.pause_rounded, size: 34),
                ]),
              ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
