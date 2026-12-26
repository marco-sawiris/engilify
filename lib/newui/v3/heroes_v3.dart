import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;

import '../../app_state.dart';
import '../../content/heroes_content.dart';
import 'books_v3.dart' show V3LayoutBar;
import 'font_sheet_v3.dart' show V3FontSheet;
import 'reader_top_bar.dart';
import 'player_bar_v3.dart' show V3PlayerBar, V3MiniPlayerBar;
import 'v3.dart';

/// حلقة واحدة في القايمة. الداتا دي مؤقتة لحد ما ييجي index ساوند كلاود
/// من ماركو (عناوين + مدد + ملفات) — ساعتها بس بتتربط بالصوت.
class V3HeroEpisode {
  final String title;
  final String duration;
  const V3HeroEpisode(this.title, this.duration);
}



/// تاب «أبطال وأميرات»: اختيارين بس — أبطال الكتاب المقدس وأميراته.
/// أيقونة البطل/الملكة: سيلويت أبيض بنلوّنه بلون التطبيق (srcIn).
class HeroGlyph extends StatelessWidget {
  final bool queen;
  final double h;
  const HeroGlyph({super.key, required this.queen, required this.h});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: h,
        height: h,
        child: Image.asset(
          queen ? 'assets/heroes/queen.png' : 'assets/heroes/hero_boy.png',
          color: V3.cyan,
          colorBlendMode: BlendMode.srcIn,
          filterQuality: FilterQuality.high,
        ),
      );
}

/// أغلفة الحلقات: الأصل من الشبكة. ولو الغلاف موجود كـasset (زي رندر
/// التيست) بنستخدمه هو عشان يبان في الرندر من غير شبكة.
class HeroCovers {
  static Set<String>? _paths;

  static Future<void> load() async {
    try {
      final m = await AssetManifest.loadFromAssetBundle(rootBundle);
      _paths = m.listAssets().toSet();
    } catch (_) {
      _paths = const {};
    }
  }

  /// 'https://…/07.jpg' → 'assets/heroes/covers/07.jpg' لو موجود.
  static String? localFor(String url) {
    final name = url.split('/').last;
    final p = 'assets/heroes/covers/$name';
    return (_paths?.contains(p) ?? false) ? p : null;
  }
}

class V3HeroesPage extends StatelessWidget {
  final ValueChanged<int>? onNav;
  const V3HeroesPage({super.key, this.onNav});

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
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                    V3.h(18), V3.h(8), V3.h(18), V3.h(16)),
                child: Column(children: [
                  const Center(
                    child: V3PillHead(
                        title: 'أبطال وأميرات',
                        sub: 'حكايات من الكتاب المقدس'),
                  ),
                  SizedBox(height: V3.h(18)),
                  // مربعين كبار واحد فوق التاني (ماركو ٢٦/١٢).
                  Expanded(
                    child: _Choice(
                      title: 'أبطال الكتاب المقدس',
                      onTap: () => Navigator.of(context).push(v3Route(
                          context,
                          const V3HeroesListPage(
                              kind: 'أبطال الكتاب المقدس',
                              section: 'heroes'))),
                    ),
                  ),
                  SizedBox(height: V3.h(12)),
                  Expanded(
                    child: _Choice(
                      title: 'أميرات الكتاب المقدس',
                      crown: true,
                      onTap: () => Navigator.of(context).push(v3Route(
                          context,
                          const V3HeroesListPage(
                              kind: 'أميرات الكتاب المقدس',
                              section: 'heroines'))),
                    ),
                  ),
                ]),
              ),
            ),
            V3Nav(active: 4, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  final String title;
  final bool crown;
  final VoidCallback onTap;
  const _Choice({
    required this.title,
    this.crown = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // مربع كبير: الأيقونة في النص والاسم تحتها، بنفس ستايل الكروت الزجاجية.
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(builder: (c, box) {
          final side = box.maxWidth.isFinite ? box.maxWidth : V3.h(300);
          return V3Pressable(
            glass: false,
            onTap: onTap,
            builder: (p) => V3GlassBox(
              padding: EdgeInsets.all(V3.h(14)),
              decoration: V3Claude.row(radius: 22, pressed: p),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  HeroGlyph(queen: crown, h: side * 0.40),
                  SizedBox(height: V3.h(14)),
                  Text(title,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: V3.ui(15, FontWeight.w700, V3.ink),
                      maxLines: 2),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// تاج بخط رفيع بلون التطبيق (مفيش أيقونة تاج جاهزة في Material هنا).
/// ولد بطل: راس بقناع بطل وبرنص ورا الكتاف — نفس ستايل التاج
/// (خط رفيع، نفس لون التطبيق، نفس الحجم البصري) ومقروء وهو صغير.


/// قايمة الشخصيات: بنفس أشكال عرض الكتاب المقدس (مستطيلات/قائمة/مربعات/شبكة).
class V3HeroesListPage extends StatefulWidget {
  final String kind;

  /// heroes أو heroines.
  final String section;

  /// وضع العرض الابتدائي (compact / list / squares / grid).
  final String initialLayout;
  const V3HeroesListPage(
      {super.key,
      required this.kind,
      this.section = 'heroes',
      this.initialLayout = 'compact'});

  @override
  State<V3HeroesListPage> createState() => _V3HeroesListPageState();
}

class _V3HeroesListPageState extends State<V3HeroesListPage> {
  String _layout = 'compact';
  List<HeroEpisode>? _items;

  // نفس أعمدة أوضاع الكتاب المقدس: مستطيلات ٢ / قائمة ٢ / مربعات ٤ / شبكة ٥.
  int get _cols => switch (_layout) {
        'squares' => 4,
        'grid' => 5,
        _ => 2,
      };

  @override
  void initState() {
    super.initState();
    _layout = widget.initialLayout;
    HeroCovers.load().then((_) {
      if (mounted) setState(() {});
    });
    HeroesContent.load(widget.section).then((v) {
      if (mounted) setState(() => _items = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: items == null
                  ? Center(
                      child: CircularProgressIndicator(
                          color: V3.cyan, strokeWidth: 2))
                  : ListView(
                      padding: EdgeInsets.fromLTRB(
                          V3.h(18), V3.h(8), V3.h(18), V3.h(120)),
                      children: [
                        Row(children: [
                          V3IconBtn(Icons.chevron_left_rounded,
                              onTap: () => Navigator.maybePop(context)),
                          const Spacer(),
                          V3PillHead(
                              title: widget.kind,
                              sub: '${items.length} شخصية'),
                          const Spacer(),
                          const SizedBox(width: 34),
                        ]),
                        SizedBox(height: V3.h(12)),
                        V3LayoutBar(
                          layout: _layout,
                          onPick: (k) => setState(() => _layout = k),
                          expand: true,
                        ),
                        SizedBox(height: V3.h(14)),
                        LayoutBuilder(builder: (c, box) {
                          const gap = 8.0;
                          final cols = _cols;
                          final w =
                              (box.maxWidth - gap * (cols - 1)) / cols;
                          final h = _layout == 'grid'
                              ? w * 1.12
                              : _layout == 'squares'
                                  ? w * 1.12
                                  : V3.h(96);
                          return Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: [
                              for (final ep in items)
                                SizedBox(
                                  width: w,
                                  height: h,
                                  child: _CharacterCard(
                                    ep: ep,
                                    dense: cols >= 4,
                                    crown:
                                        widget.section == 'heroines',
                                  ),
                                ),
                            ],
                          );
                        }),
                      ],
                    ),
            ),
            const V3Nav(active: 4),
          ]),
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  final HeroEpisode ep;
  final bool dense;

  /// الأميرات بتاج والأبطال بولد بطل (ماركو ٢٦/١٢).
  final bool crown;
  const _CharacterCard(
      {required this.ep, this.dense = false, this.crown = false});

  Widget _label() => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          HeroGlyph(queen: crown, h: dense ? V3.h(20) : V3.h(24)),
          SizedBox(height: V3.h(6)),
          // في الشبكة الأعمدة ضيقة، فالعنوان بيصغر نفسه بدل ما يتقطع نص كلمة.
          if (dense)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(ep.title,
                  maxLines: 1,
                  style: V3.ui(11, FontWeight.w700, V3.ink)),
            )
          else
            Text(ep.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: V3.ui(12.5, FontWeight.w700, V3.ink)),
          SizedBox(height: V3.h(2)),
          Text(ep.durationLabel, style: V3.ui(9.5, FontWeight.w500, V3.ink3)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    // كارت السفر نفسه: صورة الغلاف بتملا الكارت والاسم فوقها (GlassImageButton).
    // لحد ما صور ساوند كلاود توصل، الكارت بيبقى زجاج بنفس المقاس والحواف.
    final cover = ep.cover;
    if (cover != null && cover.isNotEmpty) {
      final img = HeroCovers.localFor(cover) != null
          ? AssetImage(HeroCovers.localFor(cover)!) as ImageProvider
          : cover.startsWith('http')
              ? NetworkImage(cover)
              : AssetImage('assets/heroes/covers/$cover') as ImageProvider;
      // نفس كارت السفر: الصورة مالية الكارت، تظليل تحت، والاسم والمدة عليه.
      return V3Pressable(
        glass: false,
        onTap: () => Navigator.of(context)
            .push(v3Route(context, V3HeroStoryPage(episode: ep))),
        builder: (p) => ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(fit: StackFit.expand, children: [
            Image(
              image: img,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.medium,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.45, 1.0],
                  colors: [
                    const Color(0x000A1526),
                    const Color(0xE60A1526).withValues(
                        alpha: p ? 0.95 : 0.90),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(4, 4, 4, dense ? 5 : 7),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _label(),
                ),
              ),
            ),
            // إطار رفيع زي كروت الأسفار.
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: V3.cardLine, width: 0.9),
              ),
            ),
          ]),
        ),
      );
    }
    return LayoutBuilder(builder: (c, box) {
      final w = box.maxWidth.isFinite ? box.maxWidth : V3.h(120);
      final pad = dense ? 6.0 : 10.0;
      return V3Pressable(
        glass: false,
        onTap: () => Navigator.of(context)
            .push(v3Route(context, V3HeroStoryPage(episode: ep))),
        builder: (p) => V3GlassBox(
          padding: EdgeInsets.all(pad),
          decoration: V3Claude.row(radius: 14, pressed: p),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: SizedBox(width: w - pad * 2, child: _label()),
          ),
        ),
      );
    });
  }
}

/// مشغل الحلقة: تشغيل/إيقاف + شريط تقدم + الوقت. الصوت من رابط المانيفست.
class _HeroPlayerBar extends StatefulWidget {
  final HeroEpisode ep;
  final ValueChanged<Duration>? onPos;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback? onList;
  final VoidCallback? onCollapse;
  final ValueChanged<bool>? onPlaying;
  final bool autoPlay;
  const _HeroPlayerBar(
      {super.key,
      required this.ep,
      this.onPos,
      this.onPrev,
      this.onNext,
      this.onList,
      this.onCollapse,
      this.onPlaying,
      this.autoPlay = false});

  @override
  State<_HeroPlayerBar> createState() => _HeroPlayerBarState();
}

class _HeroPlayerBarState extends State<_HeroPlayerBar> {
  final AudioPlayer _p = AudioPlayer();
  Duration _pos = Duration.zero;
  Duration _dur = Duration.zero;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    final ms = widget.ep.durMs;
    if (ms != null) _dur = Duration(milliseconds: ms);
    _p.onPositionChanged.listen((d) {
      if (mounted) {
        setState(() => _pos = d);
        widget.onPos?.call(d);
      }
    });
    _p.onDurationChanged.listen((d) {
      if (mounted && d.inMilliseconds > 0) setState(() => _dur = d);
    });
    _p.onPlayerStateChanged.listen((st) {
      if (mounted) {
        setState(() => _playing = st == PlayerState.playing);
        widget.onPlaying?.call(_playing);
      }
    });
    _p.onPlayerComplete.listen((_) {
      if (!mounted) return;
      // الافتراضي: نقف عند آخر الحكاية. لو «النقل التلقائي» مفتوح،
      // ندخل على اللي بعدها ونكمّل (ماركو ٢٦/١٢).
      if (AppState.heroAutoNext.value && widget.onNext != null) {
        widget.onNext!();
        return;
      }
      setState(() {
        _playing = false;
        _pos = Duration.zero;
      });
    });
  }

  @override
  void didUpdateWidget(covariant _HeroPlayerBar old) {
    super.didUpdateWidget(old);
    // حكاية تانية: نصفّر المشغل ونبدأ من أولها لو جاي من «التالي/السابق»
    // أو من القايمة (نفس سلوك مشغل الأجبية).
    if (old.ep.id != widget.ep.id) {
      _p.stop();
      _loaded = false;
      setState(() {
        _pos = Duration.zero;
        _playing = false;
      });
      if (widget.autoPlay) {
        final url = widget.ep.audio;
        if (url != null && url.isNotEmpty) _start(url, Duration.zero);
      }
    }
  }

  @override
  void dispose() {
    _p.dispose();
    super.dispose();
  }

  static String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  /// هل المصدر اتحمّل في المشغل فعلًا؟ (resume على مشغل فاضي مبيعملش حاجة)
  bool _loaded = false;

  /// التشغيل/الإيقاف من البار المطوي.
  Future<void> toggle() => _toggle();

  /// الوقت اللي فات والمدة الكلية — للبار المطوي.
  String get nowLabel => _fmt(_pos);
  String get totalLabel => _fmt(Duration(
      milliseconds: _dur.inMilliseconds == 0
          ? (widget.ep.durMs ?? 0)
          : _dur.inMilliseconds));

  Future<void> _toggle() async {
    final url = widget.ep.audio;
    if (url == null || url.isEmpty) return;
    if (_playing) {
      await _p.pause();
    } else if (_loaded) {
      await _p.resume();
    } else {
      await _start(url, _pos);
    }
  }

  /// يبدأ التشغيل من موضع معيّن — حتى لو المشغل لسه ما اشتغلش خالص.
  Future<void> _start(String url, Duration at) async {
    _loaded = true;
    setState(() => _pos = at);
    widget.onPos?.call(at);
    await _p.play(UrlSource(url), position: at);
  }

  /// دوسة على سطر: نبدأ من بداية السطر ده ونكمّل.
  Future<void> playFrom(Duration at) async {
    final url = widget.ep.audio;
    if (url == null || url.isEmpty) return;
    if (_playing) await _p.pause();
    await _start(url, at);
  }

  @override
  Widget build(BuildContext context) {
    final total = _dur.inMilliseconds == 0
        ? (widget.ep.durMs ?? 0)
        : _dur.inMilliseconds;
    final frac = total == 0
        ? 0.0
        : (_pos.inMilliseconds / total).clamp(0.0, 1.0).toDouble();
    final has = (widget.ep.audio ?? '').isNotEmpty;
    // نفس مشغل الأجبية بالظبط (نفس الكومبوننت والأحجام)، وزيادة عليه
    // زرار «الحكايات» بس (ماركو ٢٦/١٢).
    return Padding(
      padding: EdgeInsets.fromLTRB(V3.h(10), 0, V3.h(10), V3.h(10)),
      child: V3PlayerBar(
        multiplyGlass: true,
        playing: _playing,
        onListen: has ? _toggle : null,
        // الاسم بيظهر في مكان واحد بس: شريط القصص فوق المشغل
        // (ماركو ٢٦/١٢).
        statusText: has ? '' : 'مفيش تسجيل للحكاية دي',
        onCollapse: widget.onCollapse,
        progress: frac,
        nowPos: _fmt(_pos),
        totalPos: _fmt(Duration(milliseconds: total)),
        onSeek: has
            ? (f) {
                final target =
                    Duration(milliseconds: (f * total).round());
                setState(() => _pos = target);
                widget.onPos?.call(target);
                if (_loaded) _p.seek(target);
              }
            : null,
        prevLabel: 'السابق',
        nextLabel: 'التالي',
        hasPrev: widget.onPrev != null,
        hasNext: widget.onNext != null,
        onPrev: widget.onPrev,
        onNext: widget.onNext,
        onList: widget.onList,
      ),
    );
  }
}

/// قراية الحلقة: النص كامل، سطر ورا سطر.
/// كلمة في فقرة: سطرها في ملف التوقيت، ترتيبها جوه السطر، ونصها.
class HeroWord {
  final int li;
  final int k;
  final String t;
  const HeroWord(this.li, this.k, this.t);
}

/// نتيجة ضبط الكسر: مقاس الخط، عرض النص، الكسر المضاف لكل فقرة،
/// وعدد كلمات كل سطر بعد الضبط.
class HeroFit {
  final double size;
  final double width;
  final List<Set<int>> brk;
  final int count;
  final int bad;
  final int total;
  final List<List<int>> counts;

  /// ستايل النص اللي اتقاس بيه — هو نفسه اللي بيترسم.
  final TextStyle base;
  final String fam;
  final FontWeight weight;
  final double scale;

  const HeroFit(this.size, this.width, this.brk, this.count, this.bad,
      this.total, this.counts, this.base, this.fam, this.weight, this.scale);

  static const List<double> sizes = [14.0, 13.8, 13.6, 13.4, 13.2];
  static const List<double> widthFactors = [1.0, 0.98, 0.96, 0.94, 0.92];

  /// أقل عرض مقبول لآخر سطر في الفقرة (نسبة من عرض النص).
  static const double lastLineMin = 0.22;

  /// فقرات: ٢–٣ جمل، أو أقل لو الجملة طويلة.
  static List<List<int>> paragraphs(
      List<String> sentences, List<List<String>> timing) {
    final out = <List<int>>[];
    var cur = <int>[];
    var chars = 0;
    for (var i = 0; i < sentences.length; i++) {
      final len = (i < timing.length)
          ? timing[i].fold<int>(0, (a, w) => a + w.length + 1)
          : sentences[i].length;
      cur.add(i);
      chars += len;
      if (i == sentences.length - 1 ||
          cur.length >= 3 ||
          (cur.length >= 2 && chars >= 150) ||
          chars >= 240) {
        out.add(cur);
        cur = <int>[];
        chars = 0;
      }
    }
    if (cur.isNotEmpty) out.add(cur);
    return out;
  }

  static List<HeroWord> words(
      List<String> sentences, List<List<String>> timing, List<int> para) {
    final out = <HeroWord>[];
    for (final i in para) {
      final ws = (i < timing.length) ? timing[i] : sentences[i].split(' ');
      for (var k = 0; k < ws.length; k++) {
        out.add(HeroWord(i, k, ws[k]));
      }
    }
    return out;
  }

  /// سبانز الفقرة + بداية كل كلمة بالحرف (للتظليل والدوسة والقياس).
  static (TextSpan, List<int>) spans(
      List<HeroWord> ws, TextStyle base, Set<int> brk, int curLi, int curK,
      {List<int> soft = const [], Color? accent, Color? ink}) {
    final spans = <InlineSpan>[];
    final starts = <int>[];
    var off = 0;
    for (var n = 0; n < ws.length; n++) {
      final w = ws[n];
      if (brk.contains(n)) {
        spans.add(TextSpan(text: '\n', style: base));
        off += 1;
      }
      starts.add(off);
      final on = w.li == curLi && w.k == curK;
      final txt = (n == ws.length - 1 || brk.contains(n + 1))
          ? w.t
          : '${w.t} ';
      off += txt.length;
      if (on && accent != null) {
        spans.add(TextSpan(
          text: txt,
          style: base.copyWith(
            color: accent,
            backgroundColor:
                accent.withValues(alpha: soft.contains(w.li) ? 0.12 : 0.22),
          ),
        ));
      } else {
        spans.add(TextSpan(text: txt, style: base));
      }
    }
    return (TextSpan(style: base, children: spans), starts);
  }

  static TextPainter _painter(TextSpan span, double width) => TextPainter(
        text: span,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.start,
      )..layout(maxWidth: width);

  /// سطور العرض الفعلية للفقرة: كل سطر وأرقام كلماته.
  static List<List<int>> lines(
      List<HeroWord> ws, TextStyle base, double width, Set<int> brk) {
    final (span, starts) = spans(ws, base, brk, -1, -1);
    final tp = _painter(span, width);
    final byStart = <int, List<int>>{};
    for (var n = 0; n < ws.length; n++) {
      final r = tp.getLineBoundary(TextPosition(offset: starts[n]));
      byStart.putIfAbsent(r.start, () => <int>[]).add(n);
    }
    final keys = byStart.keys.toList()..sort();
    return [for (final k in keys) byStart[k]!];
  }

  static double _widthOf(
      List<HeroWord> ws, List<int> line, TextStyle base) {
    final txt = line.map((n) => ws[n].t).join(' ');
    return _painter(TextSpan(text: txt, style: base), 10000).width;
  }

  /// بنقيس الكسر الحقيقي على عرض الكارت: لو سطر طلع بكلمة واحدة بننزّل
  /// كلمة من السطر اللي قبله، ولو آخر سطر طلع قصير أوي بنعمل نفس الحاجة؛
  /// وأي كسر بيزوّد المشكلة بنرجّعه. ولو لسه فيه مشكلة بنجرّب مقاس أصغر
  /// شوية أو عرض أضيق (ماركو ٢٦/١٢: «مفيش كلمة لوحدها في سطر»).
  static HeroFit compute(
      List<String> sentences, List<List<String>> timing, double width,
      {String fam = 'amiri',
      FontWeight weight = FontWeight.w500,
      double scale = 1.0}) {
    final paras = paragraphs(sentences, timing);
    HeroFit? best;
    for (final s in sizes) {
      for (final wf in widthFactors) {
        final w = width * wf;
        final base = V3.ui(s * scale, weight, V3.ink, h: 1.62)
            .copyWith(fontFamily: fam);
        final brks = <Set<int>>[];
        final counts = <List<int>>[];
        var bad = 0;
        var total = 0;
        for (final p in paras) {
          final ws = words(sentences, timing, p);
          var b = <int>{};
          var ls = ws.isEmpty ? <List<int>>[] : lines(ws, base, w, b);
          var guard = 0;
          while (ls.isNotEmpty && guard < 6) {
            guard++;
            final s0 = ls.where((l) => l.length == 1).length;
            int? target;
            for (var j = 1; j < ls.length; j++) {
              if (ls[j].length == 1) {
                target = ls[j].first - 1;
                break;
              }
            }
            if (target == null && ls.length > 1) {
              final last = ls.last;
              if (_widthOf(ws, last, base) < w * lastLineMin &&
                  ls[ls.length - 2].length > 2) {
                // آخر سطر قصير: ننزّل كلمة، ولو لسه قصير نجرب كلمتين
                // وتلاتة، وبنقبل أول واحدة من غير أي سطر بكلمة واحدة.
                for (var k = 1; k <= 3; k++) {
                  final t2 = last.first - k;
                  if (t2 <= 0) break;
                  final b2 = {...b, t2};
                  final ls2 = lines(ws, base, w, b2);
                  if (ls2.where((l) => l.length == 1).isNotEmpty) continue;
                  if (ls2.last.length < 2) continue;
                  if (_widthOf(ws, ls2.last, base) <=
                      _widthOf(ws, last, base)) {
                    continue;
                  }
                  target = t2;
                  break;
                }
              }
            }
            if (target == null || target <= 0) break;
            final b2 = {...b, target};
            final ls2 = lines(ws, base, w, b2);
            // الكسر ده زوّد المشكلة؟ نرجّعه.
            if (ls2.where((l) => l.length == 1).length > s0) break;
            b = b2;
            ls = ls2;
          }
          bad += ls.where((l) => l.length == 1).length;
          total += ls.length;
          brks.add(b);
          counts.add([for (final l in ls) l.length]);
        }
        final f = HeroFit(
            s, w, brks, paras.length, bad, total, counts, base, fam, weight, scale);
        if (best == null || f.bad < best.bad) best = f;
        if (bad == 0) return f;
      }
    }
    return best!;
  }
}

/// خلفية صفحة القراية: ألوان وتدرجات من ألوان التطبيق بس (ماركو ٢٦/١٢).
/// الاختيار محفوظ في الإعدادات زي باقي إعدادات القراية.
class HeroBg {
  /// كل خلفيات الكتاب المقدس اللونية (من غير الصور والفيديو) — نفس
  /// اللي في شاشة الكتاب المقدس (ماركو ٢٦/١٢).
  /// تدرجات زيادة خاصة بصفحة الحكاية، من عائلة ألوان التطبيق (كحلي/لبني/
  /// سماوي غامق) — ماركو ٢٦/١٢: «كمّل التدرجات».
  static const List<BgTheme> extra = [
    BgTheme(
        id: 'h-g1',
        label: 'تدرج كحلي داكن',
        color: Color(0xFF071B3B),
        color2: Color(0xFF0A1628),
        credit: ''),
    BgTheme(
        id: 'h-g2',
        label: 'تدرج سماوي',
        color: Color(0xFF20C7E8),
        color2: Color(0xFF0A1628),
        credit: ''),
    BgTheme(
        id: 'h-g3',
        label: 'تدرج كحلي فاتح',
        color: Color(0xFF0A1628),
        color2: Color(0xFF2A4A7A),
        credit: ''),
    BgTheme(
        id: 'h-g4',
        label: 'تدرج أسود كحلي',
        color: Color(0xFF050505),
        color2: Color(0xFF071B3B),
        credit: ''),
  ];

  /// ألوان الكتاب المقدس اللونية اللي ليها قيم ألوان فعلية (من غير الصور
  /// والفيديو والتدرج الناعم اللي مفيش له ألوان) + تدرجات الصفحة الزيادة.
  static List<BgTheme> get all => [
        for (final b in AppState.backgrounds)
          if (b.asset == null && b.video == null && !b.soft && b.color != null)
            b,
        ...extra,
      ];

  static List<BgTheme> get solids => [
        for (final b in all)
          if (b.color != null && b.color2 == null && !b.soft) b,
      ];

  static List<BgTheme> get grads => [
        for (final b in all)
          if (b.color2 != null || b.soft) b,
      ];

  static String get def => all.isEmpty ? 'c-navy' : all.first.id;

  static BgTheme _of(String k) => all.firstWhere((b) => b.id == k,
      orElse: () => all.isEmpty
          ? const BgTheme(
              id: 'c-navy', label: 'كحلي سادة', color: Color(0xFF0A1526), credit: '')
          : all.first);

  static final ValueNotifier<String> id = ValueNotifier<String>('c-navy');

  static void load() {
    final v = AppState.prefs.getString('hero_bg');
    if (v != null && all.any((b) => b.id == v)) {
      id.value = v;
    } else if (all.isNotEmpty) {
      id.value = all.first.id;
    }
  }

  static void set(String k) {
    if (!all.any((b) => b.id == k)) return;
    id.value = k;
    AppState.prefs.setString('hero_bg', k);
  }

  static Color lastOf(String k) {
    final b = _of(k);
    return b.color2 ?? b.color ?? const Color(0xFF16233C);
  }

  static BoxDecoration decoration(String k) {
    final b = _of(k);
    final c1 = b.color ?? const Color(0xFF0A1526);
    final c2 = b.color2;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: c2 == null ? [c1, c1] : [c1, c2],
      ),
    );
  }
}

/// توقيتات الحلقة كلمة-كلمة (من assets/heroes/<قسم>/timings/NN.json).
class HeroTimings {
  final List<List<int>> words; // توقيت كل كلمة بالمللي لكل سطر
  final List<List<String>> lines; // كلمات كل سطر زي ما هي في ملف التوقيت
  final List<int> estimated; // أرقام السطور اللي توقيتها مُقدَّر
  final int matchPct;

  const HeroTimings(this.words, this.lines, this.estimated, this.matchPct);

  static final Map<String, HeroTimings?> _cache = {};

  static Future<HeroTimings?> load(String section, String id) async {
    final key = '$section/$id';
    if (_cache.containsKey(key)) return _cache[key];
    try {
      final raw = await rootBundle
          .loadString('assets/heroes/${section == 'heroines' ? 'heroines' : 'abtal'}/timings/$id.json');
      final m = jsonDecode(raw) as Map<String, dynamic>;
      final words = [
        for (final w in (m['word_times_ms'] as List? ?? const []))
          [for (final t in (w as List)) (t as num).toInt()],
      ];
      final lines = [
        for (final b in (m['blocks'] as List? ?? const []))
          [for (final w in (b as List).skip(1)) w.toString()],
      ];
      final al = m['alignment'] as Map? ?? const {};
      final est = (al['estimated_lines'] as num?)?.toInt() ?? 0;
      final pct = (al['match_pct'] as num?)?.toInt() ?? 0;
      // أرقام السطور المقدّرة مش موجودة صريحة؛ بنعتبر آخر «est» سطر
      // مطابقتهم أضعف وبنخفّف تظليلهم.
      final estimated = <int>[
        if (est > 0) for (var i = words.length - est; i < words.length; i++) i,
      ];
      final t = HeroTimings(words, lines, estimated, pct);
      _cache[key] = t;
      return t;
    } catch (_) {
      _cache[key] = null;
      return null;
    }
  }
}

/// قراية الحلقة: النص كامل سطر ورا سطر، مع تظليل الكلمة اللي بتتقرا مع الصوت.
class V3HeroStoryPage extends StatefulWidget {
  final HeroEpisode episode;

  /// للرندرات بس: نبدأ من توقيت معيّن ونتقدّم لوحدنا من غير صوت.
  final int? debugPosMs;
  final bool debugTick;

  /// للرندرات بس: يفتح قايمة الحكايات أول ما الصفحة تظهر.
  final bool debugOpenList;

  /// للرندرات بس: يطبع فحص السطور (عدد الكلمات في كل سطر).
  final bool debugAudit;

  /// للرندرات بس: يبدأ والمشغل مطوي.
  final bool debugCollapsed;

  const V3HeroStoryPage({
    super.key,
    required this.episode,
    this.debugPosMs,
    this.debugTick = false,
    this.debugOpenList = false,
    this.debugAudit = false,
    this.debugCollapsed = false,
  });

  @override
  State<V3HeroStoryPage> createState() => _V3HeroStoryPageState();
}

class _V3HeroStoryPageState extends State<V3HeroStoryPage>
    with SingleTickerProviderStateMixin {
  final GlobalKey<_HeroPlayerBarState> _bar = GlobalKey<_HeroPlayerBarState>();
  HeroTimings? _t;
  HeroFit? _fitCache;
  bool _audited = false;
  Duration _pos = Duration.zero;
  Timer? _dbg;
  List<HeroEpisode> _all = const [];
  int _idx = 0;
  bool _auto = false;
  bool _collapsed = false;
  bool _playing = false;
  final ScrollController _strip = ScrollController();
  final ScrollController _read = ScrollController();
  late final AnimationController _blurCtl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 220));
  Timer? _stripIdle;
  bool _syncing = false;
  bool _canLeft = true;
  bool _canRight = false;

  HeroEpisode get episode =>
      (_all.isNotEmpty && _idx < _all.length) ? _all[_idx] : widget.episode;

  /// القسم الحالي من الحكاية المفتوحة.
  String get _section => episode.id.startsWith('q') ? 'heroines' : 'heroes';

  @override
  void initState() {
    super.initState();
    HeroBg.load();
    _collapsed = widget.debugCollapsed;
    final start = widget.debugPosMs;
    if (start != null) _pos = Duration(milliseconds: start);
    if (widget.debugTick) {
      _dbg = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (mounted) {
          setState(() => _pos += const Duration(milliseconds: 250));
        }
      });
    }
    _strip.addListener(_onStripScroll);
    _loadTimings();
    if (widget.debugOpenList) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _storyList(context);
      });
    }
    HeroesContent.load(
            widget.episode.id.startsWith('q') ? 'heroines' : 'heroes')
        .then((v) {
      if (!mounted) return;
      setState(() {
        _all = v;
        final i = v.indexWhere((e) => e.id == widget.episode.id);
        _idx = i < 0 ? 0 : i;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _centerStrip(_idx);
      });
    });
  }

  @override
  void dispose() {
    _dbg?.cancel();
    _stripIdle?.cancel();
    _strip.dispose();
    _read.dispose();
    _blurCtl.dispose();
    super.dispose();
  }

  /// بلور خفيف على شريط القصص وهو بيتسحب (ماركو ٢٦/١٢).
  void _onStripScroll() {
    _syncArrows();
    if (_syncing) return;
    if (_blurCtl.value < 1) _blurCtl.animateTo(1);
    _stripIdle?.cancel();
    _stripIdle = Timer(const Duration(milliseconds: 380), () {
      if (!mounted) return;
      _blurCtl.animateBack(0,
          duration: const Duration(milliseconds: 260));
      _snapStripToCenter();
    });
  }

  void _syncArrows() {
    if (!_strip.hasClients) return;
    final p = _strip.position;
    final l = p.pixels > 4;
    final r = p.pixels < p.maxScrollExtent - 4;
    if (l != _canLeft || r != _canRight) {
      setState(() {
        _canLeft = l;
        _canRight = r;
      });
    }
  }

  /// اللي في نص الشريط هو الحكاية الحالية.
  void _snapStripToCenter() {
    if (!_strip.hasClients || _all.isEmpty) return;
    final w = _strip.position.viewportDimension;
    final center = _strip.offset + w / 2;
    final i = (center / _itemW).floor().clamp(0, _all.length - 1);
    if (i != _idx) _goToEpisode(i);
  }

  double get _itemW => V3.h(108);

  void _centerStrip(int i) {
    if (!_strip.hasClients) return;
    final w = _strip.position.viewportDimension;
    final target = (i * _itemW + _itemW / 2 - w / 2)
        .clamp(0.0, _strip.position.maxScrollExtent);
    _syncing = true;
    _strip.jumpTo(target);
    _syncing = false;
  }

  /// ارتفاع سطر النص بالبكسل — من نفس الستايل المقاس.
  double _lineH(HeroFit fit) =>
      (fit.base.fontSize ?? 14) * (fit.base.height ?? 1.62);

  /// قد إيه من تحت المساحة لازم يتقص عشان آخر سطر يبان كامل: بنحسب حدود
  /// كل السطور من التقسيم المقاس، ونقص عند آخر حد سطر كامل فوق الحد
  /// السفلي للمساحة (ماركو ٢٦/١٢).
  (double, double) _masks(HeroFit fit, double offset, double viewH) {
    final lh = _lineH(fit);
    final gap = V3.h(20);
    var y = _padTop;
    double? firstAbove;
    var last = 0.0;
    for (final c in fit.counts) {
      for (var i = 0; i < c.length; i++) {
        final top = y + i * lh;
        final b = y + (i + 1) * lh;
        if (top >= offset - 0.01 && firstAbove == null) firstAbove = top;
        if (b <= offset + viewH + 0.01) last = b;
      }
      y += c.length * lh + gap;
    }
    // من فوق: نمسك لحد أول سطر كامل (بس لما نكون متزحلقين، عشان البادينج
    // في الأول يفضل ظاهر).
    final topMask = offset > 0.5 ? ((firstAbove ?? offset) - offset).clamp(0.0, viewH) : 0.0;
    final botMask = ((offset + viewH) - last).clamp(0.0, viewH);
    return (topMask, botMask);
  }

  /// مسافة واحدة فوق وتحت النص (ماركو ٢٦/١٢: نفس المستوى).
  double get _padTop => V3.h(28) + 15;

  /// شريط أسماء الحكايات فوق المشغل: بيتسحب للتنقل، والحالية مميزة.
  Widget _arrow(IconData icon, bool on, VoidCallback? tap) => IgnorePointer(
        ignoring: !on,
        child: GestureDetector(
          onTap: tap,
          child: Container(
            width: V3.h(34),
            height: V3.h(34),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? V3.cyan.withValues(alpha: 0.16) : Colors.transparent,
              border: on
                  ? Border.all(color: V3.cyan.withValues(alpha: 0.6), width: 1)
                  : null,
            ),
            child: Icon(icon,
                size: V3.h(24),
                color: on ? V3.cyan : V3.ink3.withValues(alpha: 0.22)),
          ),
        ),
      );

  Widget _storiesStrip() {
    if (_all.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: V3.h(34),
      child: Stack(children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: V3.h(34)),
          child: _stripList(),
        ),
        // سهمين ثابتين على الطرفين: بيسيبوا للتنقل حكاية ورا/قبل،
        // وبيبهتوا لو مفيش حكايات في الاتجاه ده (ماركو ٢٦/١٢).
        // RTL زي المشغل: «السابق» على اليمين بسهم لليمين، و«التالي» على
        // الشمال بسهم للشمال (ماركو ٢٦/١٢).
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          // الأيقونات دي بتتعكس تلقائيًا في RTL، فبنستخدم المقابل عشان
          // تطلع بسهم لليمين على اليمين وسهم للشمال على الشمال.
          child: _arrow(Icons.chevron_left_rounded, _canRight,
              _idx > 0 ? () => _goToEpisode(_idx - 1) : null),
        ),
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          child: _arrow(Icons.chevron_right_rounded, _canLeft,
              _idx + 1 < _all.length ? () => _goToEpisode(_idx + 1) : null),
        ),
      ]),
    );
  }

  Widget _stripList() {
    return SizedBox(
      height: V3.h(30),
      child: AnimatedBuilder(
        animation: _blurCtl,
        builder: (c, child) {
          final sigma = 2.4 * _blurCtl.value;
          if (sigma <= 0.05) return child!;
          return ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: child,
          );
        },
        child: ListView.builder(
          controller: _strip,
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: V3.h(10)),
          itemCount: _all.length,
          itemBuilder: (c, i) {
            final on = i == _idx;
            return GestureDetector(
              onTap: () => _goToEpisode(i),
              child: Container(
                width: _itemW,
                alignment: Alignment.center,
                margin: EdgeInsets.symmetric(horizontal: V3.h(2)),
                padding: EdgeInsets.symmetric(horizontal: V3.h(6)),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: on ? V3.cyan.withValues(alpha: 0.16) : null,
                  border: on
                      ? Border.all(color: V3.cyan, width: 1)
                      : null,
                ),
                child: Text(_all[i].title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: V3.ui(10.5,
                        on ? FontWeight.w800 : FontWeight.w600,
                        on ? V3.cyan : V3.ink3)),
              ),
            );
          },
        ),
      ),
    );
  }

  void _loadTimings() {
    HeroTimings.load(
            widget.episode.id.startsWith('q') ? 'heroines' : 'abtal',
            widget.episode.id.split('-').last)
        .then((v) {
      if (mounted) {
        setState(() {
          _t = v;
          _fitCache = null;
          _audited = false;
        });
      }
    });
  }

  /// ننقل لحكاية تانية في نفس السلسلة ونبدأ من أولها (زي مشغل الأجبية).
  void _goToEpisode(int i) {
    if (i < 0 || i >= _all.length || i == _idx) return;
    setState(() {
      _idx = i;
      _pos = Duration.zero;
      _t = null;
      _fitCache = null;
      _audited = false;
      _auto = true;
    });
    _loadTimings();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _centerStrip(i);
    });
  }

  /// قايمة الحكايات: مستويين زي الكتاب المقدس — السلسلة الأول، وبعدها
  /// الـ٣١ حكاية بأسمائها والمكان الحالي معلم عليه (ماركو ٢٦/١٢).
  Future<void> _storyList(BuildContext context) async {
    if (_all.isEmpty) {
      final v = await HeroesContent.load(_section);
      if (!mounted) return;
      setState(() {
        _all = v;
        final i = v.indexWhere((e) => e.id == widget.episode.id);
        _idx = i < 0 ? 0 : i;
      });
    }
    if (!mounted) return;
    String sec = _section;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0F1B2E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (c, setSheet) => SafeArea(
            top: false,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                    V3.h(16), V3.h(14), V3.h(16), V3.h(8)),
                child: Row(children: [
                  for (final k in const ['heroes', 'heroines']) ...[
                    Expanded(
                      child: V3Pressable(
                        glass: false,
                        radius: 12,
                        onTap: () async {
                          if (k == sec) return;
                          final v = await HeroesContent.load(k);
                          if (!mounted) return;
                          setSheet(() => sec = k);
                          setState(() {
                            _all = v;
                            _idx = 0;
                            _pos = Duration.zero;
                            _t = null;
                            _auto = true;
                          });
                          _loadTimings();
                        },
                        builder: (pressed) => Container(
                          padding: EdgeInsets.symmetric(vertical: V3.h(9)),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: k == sec
                                ? V3.cyan.withValues(alpha: 0.16)
                                : V3.veil(0.04),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: k == sec
                                    ? V3.cyan.withValues(alpha: 0.55)
                                    : V3.veil(0.10)),
                          ),
                          child: Text(
                              k == 'heroes' ? 'أبطال وحكايات' : 'أميرات وحكايات',
                              style: V3.ui(13, FontWeight.w700,
                                  k == sec ? V3.cyan : V3.ink)),
                        ),
                      ),
                    ),
                    SizedBox(width: V3.h(8)),
                  ],
                ]),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.fromLTRB(
                      V3.h(16), 0, V3.h(16), V3.h(16)),
                  itemCount: _all.length,
                  itemBuilder: (_, i) {
                    final on = i == _idx;
                    return V3Pressable(
                      glass: false,
                      radius: 10,
                      onTap: () {
                        Navigator.pop(c);
                        _goToEpisode(i);
                      },
                      builder: (pressed) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: EdgeInsets.symmetric(
                            horizontal: V3.h(12), vertical: V3.h(10)),
                        decoration: BoxDecoration(
                          color: on
                              ? V3.cyan.withValues(alpha: 0.14)
                              : V3.veil(0.04),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: on
                                  ? V3.cyan.withValues(alpha: 0.55)
                                  : V3.veil(0.10)),
                        ),
                        child: Row(children: [
                          Text('${i + 1}'.padLeft(2, '0'),
                              style: V3.ui(11, FontWeight.w600,
                                  on ? V3.cyan : V3.ink3)),
                          SizedBox(width: V3.h(10)),
                          Expanded(
                            child: Text(_all[i].title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: V3.ui(13.5, FontWeight.w700,
                                    on ? V3.cyan : V3.ink)),
                          ),
                          Text(_all[i].durationLabel,
                              style: V3.ui(10.5, FontWeight.w600, V3.ink3)),
                        ]),
                      ),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  /// (سطر، كلمة) اللي بيتقرا دلوقتي.
  (int, int) get _at {
    final t = _t;
    final ms = _pos.inMilliseconds;
    if (t == null) return (-1, -1);
    var li = -1;
    for (var i = 0; i < t.words.length; i++) {
      final w = t.words[i];
      if (w.isEmpty) continue;
      if (ms >= w.first) li = i;
    }
    if (li < 0) return (-1, -1);
    var wi = 0;
    for (var k = 0; k < t.words[li].length; k++) {
      if (ms >= t.words[li][k]) wi = k;
    }
    return (li, wi);
  }

  /// فقرات الحكاية الحالية: ٢–٣ جمل في الفقرة (أو حسب طولها).
  List<List<int>> get _paras =>
      HeroFit.paragraphs(episode.lines, _t?.lines ?? const []);

  /// ضبط الكسر على عرض الكارت الفعلي (متفشّي في الكاش لحد ما الحكاية تتغير).
  HeroFit _fit(double width) {
    final fam = AppState.verseFontFamily;
    final weight = AppState.verseWeight;
    final scale = AppState.fontScale.value;
    final hit = _fitCache;
    if (hit != null &&
        hit.width == width &&
        hit.fam == fam &&
        hit.weight == weight &&
        hit.scale == scale) {
      return hit;
    }
    final f = HeroFit.compute(episode.lines, _t?.lines ?? const [], width,
        fam: fam, weight: weight, scale: scale);
    _fitCache = f;
    return f;
  }

  /// فحص السطور للرندر: عدد الكلمات في كل سطر.
  void _audit(HeroFit fit) {
    for (var i = 0; i < fit.counts.length; i++) {
      for (var j = 0; j < fit.counts[i].length; j++) {
        print('AUDIT p$i line$j words=${fit.counts[i][j]}');
      }
    }
    print('AUDIT TOTAL lines=${fit.total} single=${fit.bad} '
        'size=${fit.size} width=${fit.width.toStringAsFixed(1)}');
  }

  /// فقرة واحدة كنص متصل: الكلمات بتلفّ لوحدها، والدوسة جوه الفقرة
  /// بتقرا من أول الجملة اللي فيها الدوسة (ماركو ٢٦/١٢).
  Widget _para(List<int> ls, int pi, HeroFit fit) {
    final base = fit.base;
    final t = _t;
    if (t == null) {
      return Padding(
        padding: EdgeInsets.only(bottom: V3.h(20)),
        child: Text(ls.map((i) => episode.lines[i]).join(' '),
            textScaler: TextScaler.noScaling,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.start,
            style: base),
      );
    }
    final ws = HeroFit.words(episode.lines, t.lines, ls);
    final (curLi, curK) = _at;
    final (span, starts) =
        HeroFit.spans(ws, base, fit.brk[pi], curLi, curK,
            soft: t.estimated, accent: V3.cyan, ink: V3.ink);
    final tp = TextPainter(
      text: span,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.start,
    )..layout(maxWidth: fit.width);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (d) {
        final p = tp.getPositionForOffset(d.localPosition);
        var idx = 0;
        for (var n = 0; n < starts.length; n++) {
          if (starts[n] <= p.offset) idx = n;
        }
        final li = ws[idx].li;
        final times = li < t.words.length ? t.words[li] : const <int>[];
        if (times.isEmpty || (episode.audio ?? '').isEmpty) return;
        final at = Duration(milliseconds: times.first);
        setState(() => _pos = at);
        _bar.currentState?.playFrom(at);
      },
      // المسافة بين الفقرات جوه منطقة الدوسة، فأي دوسة في الفراغ
      // بتحسب على أقرب جملة.
      child: Padding(
        padding: EdgeInsets.only(bottom: V3.h(20)),
        // RichText مش Text.rich: عشان اللي بيتقاس بالـTextPainter هو
        // بالظبط اللي بيترسم، من غير أي ستايل من فوق يغيّر العرض
        // (ماركو ٢٦/١٢: «الفحص لازم يقيس على نفس اللي بيتعرض»).
        child: RichText(
            text: span,
            textScaler: TextScaler.noScaling,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.start),
      ),
    );
  }

  /// شيت إعدادات القراية: الخط/الحجم من شيت الخط، والخلفية، والنقل
  /// التلقائي (ماركو ٢٦/١٢).
  void _bgSheet(BuildContext context) =>
      showHeroTopSheet(context, const V3HeroSettingsSheet());

  /// نص الحكاية نفسه (اللي بيتقص عند حد سطر كامل من تحت).
  Widget _textList(double width) {
    return ListView(
      controller: _read,
      padding: EdgeInsets.fromLTRB(V3.h(18), _padTop, V3.h(18), V3.h(28)),
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([
            AppState.fontScale,
            AppState.fontFamily,
            AppState.verseWeightValue,
          ]),
          builder: (c, _) => LayoutBuilder(builder: (c, box) {
            final paras = _paras;
            final fit = _fit(box.maxWidth);
            if (widget.debugAudit && !_audited) {
              _audited = true;
              _audit(fit);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < paras.length; i++)
                  _para(paras[i], i, fit),
              ],
            );
          }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // خلفية صفحة القراية: لون/تدرّج بألوان التطبيق بس، من غير أي صورة
        // (ماركو ٢٦/١٢: «يا لون يا إما تدرّج لوني فقط»).
        backgroundColor: const Color(0xFF0A1526),
        body: ValueListenableBuilder<String>(
          valueListenable: HeroBg.id,
          builder: (c, bgId, __) => Container(
          decoration: HeroBg.decoration(bgId),
          child: SafeArea(
            bottom: false,
            child: Column(children: [
              // نفس البار العلوي بتاع الكتاب المقدس بالظبط — نفس المكوّن
              // (V3ReaderTopBar) ونفس الترتيب والارتفاع، وثابت أثناء
              // السكرول (ماركو ٢٦/١٢).
              Padding(
                padding: EdgeInsets.fromLTRB(
                    V3.h(10), V3.h(8), V3.h(10), V3.h(6)),
                child: V3ReaderTopBar(
                  label1: episode.title,
                  // الخانة التانية اسم السلسلة، مش رقم (ماركو ٢٦/١٢).
                  label2: _section == 'heroines' ? 'أميرات' : 'أبطال',
                  icon2: Icons.collections_bookmark_rounded,
                  onTap1: () => _storyList(context),
                  onTap2: () => _storyList(context),
                  onBack: () => Navigator.maybePop(context),
                  trailingIcon: Icons.palette_outlined,
                  onTrailing: () => _bgSheet(context),
                ),
              ),
              // شريط أسماء الحكايات تحت البار العلوي على طول — فوق مش
              // تحت (ماركو ٢٦/١٢).
              _storiesStrip(),
              Expanded(
                child: Stack(children: [
                  LayoutBuilder(builder: (c, box) {
                    return AnimatedBuilder(
                      animation: _read,
                      builder: (c, _) {
                        final fit = _fit(box.maxWidth - V3.h(36));
                        final (tm, bm) = _read.hasClients
                            ? _masks(fit, _read.offset, box.maxHeight)
                            : (0.0, 0.0);
                        return ClipRect(
                          clipper: _BottomLineClipper(tm, bm),
                          child: _textList(box.maxWidth),
                        );
                      },
                    );
                  }),
                  // تلاشي رفيع فوق المشغل عشان آخر سطر ما يتقطعش بحدة
                  // وهو بيتزحلق (ماركو ٢٦/١٢).
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: V3.h(22),
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              HeroBg.lastOf(HeroBg.id.value)
                                  .withValues(alpha: 0),
                              HeroBg.lastOf(HeroBg.id.value),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
              // المشغل بيتقفل وينزل لبار رفيع زي الأجبية (ماركو ٢٦/١٢)،
              // والبار الكامل بيفضل في الشجرة (Offstage) عشان الصوت
              // ما يقفش وهو مطوي.
              if (_collapsed)
                V3MiniPlayerBar(
                  playing: _playing,
                  onListen: (episode.audio ?? '').isEmpty
                      ? null
                      : () => _bar.currentState?.toggle(),
                  title: episode.title,
                  nowPos: _bar.currentState?.nowLabel ?? '',
                  totalPos: _bar.currentState?.totalLabel ?? '',
                  onExpand: () => setState(() => _collapsed = false),
                ),
              Offstage(
                offstage: _collapsed,
                child: _HeroPlayerBar(
                  key: _bar,
                  ep: episode,
                  autoPlay: _auto,
                  onPrev: _idx > 0 ? () => _goToEpisode(_idx - 1) : null,
                  onNext: _idx + 1 < _all.length
                      ? () => _goToEpisode(_idx + 1)
                      : null,
                  onList: () => _storyList(context),
                  onCollapse: () => setState(() => _collapsed = true),
                  onPlaying: (v) {
                    if (mounted) setState(() => _playing = v);
                  },
                  onPos: (d) {
                    if (mounted && !widget.debugTick) setState(() => _pos = d);
                  },
                ),
              ),
            ]),
          ),
          ),
        ),
      ),
    );
  }
}

/// شيت إعدادات القراية في صفحة الحكاية — نفس ألوان/تدرجات التطبيق،
/// ومفتاح «النقل التلقائي» (ماركو ٢٦/١٢).
class V3HeroSettingsSheet extends StatefulWidget {
  const V3HeroSettingsSheet({super.key});

  @override
  State<V3HeroSettingsSheet> createState() => _V3HeroSettingsSheetState();
}

class _V3HeroSettingsSheetState extends State<V3HeroSettingsSheet> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(16), V3.h(18), V3.h(24)),
      child: ValueListenableBuilder<String>(
        valueListenable: HeroBg.id,
        builder: (c, cur, __) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('إعدادات القراية',
                style: V3.ui(15, FontWeight.w800, V3.ink)),
            SizedBox(height: V3.h(12)),
            Text('ألوان', style: V3.ui(12, FontWeight.w700, V3.ink3)),
            SizedBox(height: V3.h(8)),
            _bgGrid(HeroBg.solids, cur),
            if (HeroBg.grads.isNotEmpty) ...[
              SizedBox(height: V3.h(10)),
              Text('تدرجات', style: V3.ui(12, FontWeight.w700, V3.ink3)),
              SizedBox(height: V3.h(8)),
              _bgGrid(HeroBg.grads, cur),
            ],
            SizedBox(height: V3.h(14)),
            // الخط والحجم من نفس شيت الكتاب المقدس.
            GestureDetector(
              onTap: () {
                final nav = Navigator.of(context);
                nav.pop();
                showHeroTopSheet(context, const V3FontSheet());
              },
              child: Row(children: [
                Icon(Icons.text_fields_rounded, size: 18, color: V3.cyan),
                SizedBox(width: V3.h(8)),
                Text('الخط والحجم',
                    style: V3.ui(13, FontWeight.w700, V3.ink)),
                const Spacer(),
                Icon(Icons.chevron_left_rounded, size: 18, color: V3.ink3),
              ]),
            ),
            SizedBox(height: V3.h(10)),
            Container(height: 1, color: V3.veil(0.12)),
            SizedBox(height: V3.h(6)),
            // النقل التلقائي: الافتراضي مقفول — الحكاية تخلص تقف
            // (ماركو ٢٦/١٢).
            ValueListenableBuilder<bool>(
              valueListenable: AppState.heroAutoNext,
              builder: (c, on, __) => Row(children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('النقل التلقائي',
                            style: V3.ui(13, FontWeight.w700, V3.ink)),
                        Text('لما الحكاية تخلص ينتقل للي بعدها ويكمّل',
                            style: V3.ui(10.5, FontWeight.w500, V3.ink3)),
                      ]),
                ),
                Switch(
                  value: on,
                  onChanged: (v) => AppState.setHeroAutoNext(v),
                  activeThumbColor: V3.cyan,
                  activeTrackColor: V3.cyan.withValues(alpha: 0.35),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// شبكة خلفيات مربعة ٤ في السطر — نفس مقاس شاشة الكتاب المقدس.
Widget _bgGrid(List<BgTheme> list, String cur) {
  if (list.isEmpty) return const SizedBox.shrink();
  return GridView.builder(
    shrinkWrap: true,
    padding: EdgeInsets.zero,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: list.length,
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4,
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      childAspectRatio: 1,
    ),
    itemBuilder: (c, i) => HeroBgDot(k: list[i].id, cur: cur),
  );
}

/// مربع لون/تدرج في شيت إعدادات القراية.
class HeroBgDot extends StatelessWidget {
  final String k;
  final String cur;
  const HeroBgDot({super.key, required this.k, required this.cur});

  @override
  Widget build(BuildContext context) {
    final on = k == cur;
    return GestureDetector(
      onTap: () => HeroBg.set(k),
      child: Container(
        decoration: HeroBg.decoration(k).copyWith(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: on ? V3.cyan : V3.veil(0.25), width: on ? 2 : 1),
        ),
      ),
    );
  }
}

/// شيتات صفحة القراية بتفتح من فوق وتنزل لتحت، مش bottom sheet
/// (ماركو ٢٦/١٢).
Future<void> showHeroTopSheet(BuildContext context, Widget child) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (c, a, sec) => Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(V3.h(12)),
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0F1B2E),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: V3.veil(0.14)),
              ),
              child: child,
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (c, anim, sec, ch) => SlideTransition(
      position: Tween<Offset>(
              begin: const Offset(0, -1), end: Offset.zero)
          .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: ch,
    ),
  );
}

/// بيقص الجزء اللي تحت آخر حد سطر كامل — فآخر حاجة بتتعرض دايمًا سطر
/// كامل، والمسافة الفاضلة تبقى هي الجاب فوق المشغل (ماركو ٢٦/١٢).
class _BottomLineClipper extends CustomClipper<Rect> {
  final double topMask;
  final double botMask;
  const _BottomLineClipper(this.topMask, this.botMask);

  @override
  Rect getClip(Size size) {
    final top = topMask.clamp(0.0, size.height);
    final bottom = (size.height - botMask).clamp(0.0, size.height);
    return Rect.fromLTRB(0, top, size.width, bottom < top ? top : bottom);
  }

  @override
  bool shouldReclip(_BottomLineClipper old) =>
      old.topMask != topMask || old.botMask != botMask;
}
