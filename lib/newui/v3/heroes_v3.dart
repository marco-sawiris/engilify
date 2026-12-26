import 'dart:async';
import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;

import '../../app_state.dart';
import '../../content/heroes_content.dart';
import 'books_v3.dart' show V3LayoutBar;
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
  final bool autoPlay;
  const _HeroPlayerBar(
      {super.key,
      required this.ep,
      this.onPos,
      this.onPrev,
      this.onNext,
      this.onList,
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
      if (mounted) setState(() => _playing = st == PlayerState.playing);
    });
    _p.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _playing = false;
          _pos = Duration.zero;
        });
      }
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

  Widget _miniBtn(IconData icon, VoidCallback? onTap) => GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: V3.h(4)),
          child: Icon(icon,
              size: V3.h(20), color: onTap == null ? V3.ink3 : V3.ink2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final total = _dur.inMilliseconds == 0
        ? (widget.ep.durMs ?? 0)
        : _dur.inMilliseconds;
    final frac = total == 0
        ? 0.0
        : (_pos.inMilliseconds / total).clamp(0.0, 1.0).toDouble();
    final has = (widget.ep.audio ?? '').isNotEmpty;
    return Padding(
      padding: EdgeInsets.fromLTRB(V3.h(18), 0, V3.h(18), V3.h(12)),
      child: V3GlassBox(
        padding: EdgeInsets.symmetric(horizontal: V3.h(10), vertical: V3.h(6)),
        decoration: V3Claude.row(radius: 18),
        child: Row(children: [
          _miniBtn(Icons.skip_previous_rounded, widget.onPrev),
          GestureDetector(
            onTap: has ? _toggle : null,
            child: Container(
              width: V3.h(38),
              height: V3.h(38),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: V3.cyan.withValues(alpha: has ? 0.16 : 0.06),
                border: Border.all(color: V3.cyan.withValues(alpha: 0.45)),
              ),
              child: Icon(
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: has ? V3.cyan : V3.ink3,
                size: V3.h(22),
              ),
            ),
          ),
          SizedBox(width: V3.h(10)),
          Text(_fmt(_pos), style: V3.ui(10, FontWeight.w600, V3.ink3)),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 2.5,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: V3.h(6)),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                activeTrackColor: V3.cyan,
                inactiveTrackColor: V3.veil(0.18),
                thumbColor: V3.cyan,
              ),
              child: Slider(
                value: frac,
                onChanged: has
                    ? (v) {
                        final target = Duration(
                            milliseconds: (v * total).round());
                        setState(() => _pos = target);
                        widget.onPos?.call(target);
                        // مشغل لسه ما اشتغلش: بنحفظ المكان، والتشغيل
                        // هيبدأ منه (مش resume على مشغل فاضي).
                        if (_loaded) _p.seek(target);
                      }
                    : null,
              ),
            ),
          ),
          Text(_fmt(Duration(milliseconds: total)),
              style: V3.ui(10, FontWeight.w600, V3.ink3)),
          _miniBtn(Icons.skip_next_rounded, widget.onNext),
          _miniBtn(Icons.list_rounded, widget.onList),
        ]),
      ),
    );
  }
}

/// قراية الحلقة: النص كامل، سطر ورا سطر.
/// خلفية صفحة القراية: ألوان وتدرجات من ألوان التطبيق بس (ماركو ٢٦/١٢).
/// الاختيار محفوظ في الإعدادات زي باقي إعدادات القراية.
class HeroBg {
  static const String def = 'g1';

  static const Map<String, List<Color>> options = {
    'g1': [Color(0xFF0A1526), Color(0xFF16233C)],
    'g2': [Color(0xFF0B1220), Color(0xFF1B2A46)],
    'g3': [Color(0xFF071018), Color(0xFF12283A)],
    's1': [Color(0xFF0A1526)],
    's2': [Color(0xFF0B1220)],
    's3': [Color(0xFF16233C)],
  };

  static const List<String> solids = ['s1', 's2', 's3'];
  static const List<String> grads = ['g1', 'g2', 'g3'];

  static final ValueNotifier<String> id = ValueNotifier<String>(def);

  static void load() {
    final v = AppState.prefs.getString('hero_bg');
    if (v != null && options.containsKey(v)) id.value = v;
  }

  static void set(String k) {
    if (!options.containsKey(k)) return;
    id.value = k;
    AppState.prefs.setString('hero_bg', k);
  }

  static BoxDecoration decoration(String k) {
    final c = options[k] ?? options[def]!;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: c.length == 1 ? [c.first, c.first] : c,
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

  const V3HeroStoryPage({
    super.key,
    required this.episode,
    this.debugPosMs,
    this.debugTick = false,
    this.debugOpenList = false,
  });

  @override
  State<V3HeroStoryPage> createState() => _V3HeroStoryPageState();
}

class _V3HeroStoryPageState extends State<V3HeroStoryPage> {
  final GlobalKey<_HeroPlayerBarState> _bar = GlobalKey<_HeroPlayerBarState>();
  HeroTimings? _t;
  Duration _pos = Duration.zero;
  Timer? _dbg;
  List<HeroEpisode> _all = const [];
  int _idx = 0;
  bool _auto = false;

  HeroEpisode get episode =>
      (_all.isNotEmpty && _idx < _all.length) ? _all[_idx] : widget.episode;

  /// القسم الحالي من الحكاية المفتوحة.
  String get _section => episode.id.startsWith('q') ? 'heroines' : 'heroes';

  @override
  void initState() {
    super.initState();
    HeroBg.load();
    final start = widget.debugPosMs;
    if (start != null) _pos = Duration(milliseconds: start);
    if (widget.debugTick) {
      _dbg = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (mounted) {
          setState(() => _pos += const Duration(milliseconds: 250));
        }
      });
    }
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
    });
  }

  @override
  void dispose() {
    _dbg?.cancel();
    super.dispose();
  }

  void _loadTimings() {
    HeroTimings.load(
            widget.episode.id.startsWith('q') ? 'heroines' : 'abtal',
            widget.episode.id.split('-').last)
        .then((v) {
      if (mounted) setState(() => _t = v);
    });
  }

  /// ننقل لحكاية تانية في نفس السلسلة ونبدأ من أولها (زي مشغل الأجبية).
  void _goToEpisode(int i) {
    if (i < 0 || i >= _all.length || i == _idx) return;
    setState(() {
      _idx = i;
      _pos = Duration.zero;
      _t = null;
      _auto = true;
    });
    _loadTimings();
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

  /// دوسة على السطر = نبدأ القراية من أول السطر ده (ماركو ٢٦/١٢).
  Widget _tappable(int i, Widget child, HeroTimings? t) {
    final times = (t != null && i < t.words.length) ? t.words[i] : const <int>[];
    if (times.isEmpty || (episode.audio ?? '').isEmpty) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final at = Duration(milliseconds: times.first);
        setState(() => _pos = at);
        _bar.currentState?.playFrom(at);
      },
      child: child,
    );
  }

  Widget _line(int i, String text, HeroTimings? t) {
    final base = V3.ui(14, FontWeight.w500, V3.ink, h: 1.9);
    if (t == null || i >= t.words.length) {
      return Text(text,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.start,
          style: base);
    }
    final (curLine, curWord) = _at;
    final words = text.split(' ');
    final soft = t.estimated.contains(i);
    return Text.rich(
      TextSpan(
        children: [
          for (var k = 0; k < words.length; k++)
            TextSpan(
              text: k == words.length - 1 ? words[k] : '${words[k]} ',
              // النص كله بلون واحد مقروء، والكلمة اللي بتتقرا بس هي
              // اللي بتتلوّن — مش بنبهّت باقي النص عشان القراية تفضل مريحة.
              style: base.copyWith(
                color: (i == curLine && k == curWord) ? V3.cyan : V3.ink,
                fontWeight: (i == curLine && k == curWord)
                    ? FontWeight.w800
                    : FontWeight.w500,
                backgroundColor: (i == curLine && k == curWord)
                    ? V3.cyan.withValues(alpha: soft ? 0.12 : 0.22)
                    : null,
              ),
            ),
        ],
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.start,
    );
  }

  /// شيت اختيار خلفية القراية: ألوان ثابتة + تدرجات.
  void _bgSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF0F1B2E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (c) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(16), V3.h(18), V3.h(24)),
          child: ValueListenableBuilder<String>(
            valueListenable: HeroBg.id,
            builder: (c, cur, __) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('خلفية القراية',
                    style: V3.ui(15, FontWeight.w800, V3.ink)),
                SizedBox(height: V3.h(12)),
                Text('ألوان', style: V3.ui(12, FontWeight.w700, V3.ink3)),
                SizedBox(height: V3.h(8)),
                Row(children: [
                  for (final k in HeroBg.solids) ...[
                    _bgDot(k, cur),
                    SizedBox(width: V3.h(10)),
                  ],
                ]),
                SizedBox(height: V3.h(14)),
                Text('تدرجات', style: V3.ui(12, FontWeight.w700, V3.ink3)),
                SizedBox(height: V3.h(8)),
                Row(children: [
                  for (final k in HeroBg.grads) ...[
                    _bgDot(k, cur),
                    SizedBox(width: V3.h(10)),
                  ],
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bgDot(String k, String cur) {
    final on = k == cur;
    return GestureDetector(
      onTap: () {
        HeroBg.set(k);
        setState(() {});
      },
      child: Container(
        width: V3.h(56),
        height: V3.h(40),
        decoration: HeroBg.decoration(k).copyWith(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: on ? V3.cyan : V3.veil(0.25), width: on ? 2 : 1),
        ),
      ),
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
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                      V3.h(18), V3.h(8), V3.h(18), V3.h(120)),
                  children: [
                    Row(children: [
                      V3IconBtn(Icons.chevron_left_rounded,
                          onTap: () => Navigator.maybePop(context)),
                      const Spacer(),
                      V3PillHead(
                          title: episode.title, sub: episode.durationLabel),
                      const Spacer(),
                      V3IconBtn(Icons.palette_outlined,
                          onTap: () => _bgSheet(context)),
                    ]),
                    SizedBox(height: V3.h(14)),
                    V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                      decoration: V3.card(strong: true),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < episode.lines.length; i++)
                            _tappable(
                              i,
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _line(i, episode.lines[i], _t),
                              ),
                              _t,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _HeroPlayerBar(
                key: _bar,
                ep: episode,
                autoPlay: _auto,
                onPrev: _idx > 0 ? () => _goToEpisode(_idx - 1) : null,
                onNext:
                    _idx + 1 < _all.length ? () => _goToEpisode(_idx + 1) : null,
                onList: () => _storyList(context),
                onPos: (d) {
                  if (mounted && !widget.debugTick) setState(() => _pos = d);
                },
              ),
            ]),
          ),
          ),
        ),
      ),
    );
  }
}
