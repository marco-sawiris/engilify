import 'package:flutter/material.dart';

import '../app_state.dart';
import 'tokens.dart';
import 'tools.dart';
import 'widgets.dart';

/// شاشة القراءة بالشكل الجديد.
/// الشريط العلوي ثابت أثناء التمرير: العنوان (سفر + إصحاح) على اليمين،
/// وبعده من اليمين للشمال: علامة مرجعية، أدوات القراءة، حجم الخط،
/// إعدادات القراءة، والرجوع آخر حاجة على الشمال.
/// كل زرار ليه وظيفة — مفيش زرار بلا وظيفة.
class NxReaderScreen extends StatelessWidget {
  final String bookName;
  final int chapter;
  final List<String> verses;
  final BgTheme? bg;

  final bool bookmarked;
  final bool tashkeel;
  /// خلفية فاتحة: النص يبقى كحلي غامق بدل الأبيض (حل «النص بيتلوّن حسب سطوع الخلفية»).
  final bool lightBackground;
  /// سكريم قوي تحت منطقة النص بس، والصورة تفضل باينة فوق وتحت.
  final bool strongScrim;
  /// تعميق الخلفية كلها (0 = زي ما هي، 1 = كحلي كامل). الصورة تفضل باينة كشكل.
  final double bgDim;
  final int activeVerse; // -1 = مفيش تحديد تلقائي
  final int? wordVerse; // الآية اللي فيها كلمة مميزة
  final int? wordIndex;

  final VoidCallback? onBack;
  final VoidCallback? onBookmark;
  final VoidCallback? onTools;
  final VoidCallback? onFont;
  final VoidCallback? onSettings;
  final VoidCallback? onSearch;
  final void Function(int verse)? onLongPressVerse;
  final void Function(int verse)? onTapVerse;

  const NxReaderScreen({
    super.key,
    required this.bookName,
    required this.chapter,
    required this.verses,
    this.bg,
    this.bookmarked = false,
    this.tashkeel = true,
    this.lightBackground = false,
    this.strongScrim = false,
    this.bgDim = 0,
    this.activeVerse = -1,
    this.wordVerse,
    this.wordIndex,
    this.onBack,
    this.onBookmark,
    this.onTools,
    this.onFont,
    this.onSettings,
    this.onSearch,
    this.onLongPressVerse,
    this.onTapVerse,
  });

  static final _tashkeelRe = RegExp('[\u0617-\u061A\u064B-\u0652\u0670\u06D6-\u06ED]');

  String _strip(String s) => s.replaceAll(_tashkeelRe, '');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navy,
      body: NxBackdrop(
        bg: bg,
        child: Stack(children: [
          // طبقة قراءة: تغميق هادي تحت النص عشان يفضل هو العنصر البصري الأول،
          // حتى على خلفية فاتحة زي الضباب. مش تغميق كامل: 0.58 فوق و0.34 في النص.
          if (bgDim > 0)
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(color: Nx.navy.withValues(alpha: bgDim)),
              ),
            ),
          if (bg != null && !lightBackground && !strongScrim)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Nx.navy.withValues(alpha: 0.58),
                        Nx.navyDeep.withValues(alpha: 0.34),
                        Nx.navyDeep.withValues(alpha: 0.46),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          if (strongScrim)
            Positioned(
              top: 64,
              bottom: 92,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Nx.navy.withValues(alpha: 0.0),
                        Nx.navy.withValues(alpha: 0.82),
                        Nx.navy.withValues(alpha: 0.82),
                        Nx.navy.withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.05, 0.95, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          SafeArea(
          bottom: false,
          child: Column(children: [
            _topBar(),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 120),
                itemCount: verses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _verse(i),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Center(
                child: NxToolsCapsule(
                  bookmarked: bookmarked,
                  onSearch: onSearch,
                  onBookmark: onBookmark,
                  onFont: onFont,
                  onSettings: onSettings,
                  onMore: onTools,
                ),
              ),
            ),
          ]),
          ),
        ]),
      ),
    );
  }

  Widget _topBar() => Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: Nx.gutter),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Nx.hair))),
        child: Row(children: [
          Expanded(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(bookName,
                  style: lightBackground ? Nx.h2.copyWith(color: Nx.navy) : Nx.h2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text('الإصحاح ${Nx.arDigits('$chapter')}',
                  style: lightBackground ? Nx.uiSmall.copyWith(color: Nx.navy.withValues(alpha: 0.75)) : Nx.uiSmall,
                  maxLines: 1),
            ]),
          ),
          NxIconButton(
              icon: bookmarked ? Icons.bookmark : Icons.bookmark_border,
              active: bookmarked,
              color: lightBackground ? Nx.navy : null,
              onTap: onBookmark),
          NxIconButton(icon: Icons.apps_rounded, color: lightBackground ? Nx.navy : null, onTap: onTools),
          NxIconButton(icon: Icons.text_fields, color: lightBackground ? Nx.navy : null, onTap: onFont),
          NxIconButton(icon: Icons.tune, color: lightBackground ? Nx.navy : null, onTap: onSettings),
          NxIconButton(icon: Icons.arrow_forward_rounded, color: lightBackground ? Nx.navy : null, onTap: onBack),
        ]),
      );

  Widget _verse(int i) {
    final active = i == activeVerse;
    final raw = verses[i];
    final text = tashkeel ? raw : _strip(raw);
    final words = text.split(' ');
    final ink = lightBackground ? Nx.navy : Nx.ink;
    return GestureDetector(
      onTap: onTapVerse == null ? null : () => onTapVerse!(i),
      onLongPress: onLongPressVerse == null ? null : () => onLongPressVerse!(i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Nx.rBtn),
          color: active ? Nx.cyan.withValues(alpha: 0.10) : Colors.transparent,
          border: Border.all(
              color: active ? Nx.cyan.withValues(alpha: 0.28) : Colors.transparent, width: 0.9),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 6),
              child: Text(Nx.arDigits('${i + 1}'),
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      height: 1.0,
                      color: lightBackground ? Nx.navy : Nx.cyan,
                      fontWeight: FontWeight.w700)),
            ),
            Expanded(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Text.rich(
                  TextSpan(children: [
                    for (var w = 0; w < words.length; w++)
                      TextSpan(
                        text: words[w] + (w == words.length - 1 ? '' : ' '),
                        style: (wordVerse == i && wordIndex == w)
                            ? TextStyle(backgroundColor: Nx.cyan.withValues(alpha: 0.22))
                            : null,
                      ),
                  ]),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: Nx.scripture(size: 21, height: 2.0).copyWith(
                    color: ink,
                    shadows: lightBackground
                        ? const []
                        : [
                            Shadow(
                                color: const Color(0xFF02091A).withValues(alpha: 0.80),
                                blurRadius: 7,
                                offset: const Offset(0, 1)),
                          ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
