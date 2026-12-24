import 'dart:ui' show ImageFilter;
import '../newui/v3/reader_grid.dart';
import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';
import 'package:flutter/rendering.dart';

import '../agpeya_player.dart';
import '../agpeya/agpeya_timeline.dart';
import '../hosted_audio.dart';
import '../reader_images.dart';
import '../app_state.dart';
import '../offline.dart';
import '../bible.dart';
import '../reading_plan.dart' show arNum, uiNum;
import '../content/models.dart';
import '../content/agpeya_content.dart';
import '../content/agpeya_sentences.dart';
import '../content/local_content.dart';
import '../content/store.dart';
import '../widgets.dart';
import 'daily_readings_screen.dart';
import 'psalmody_screen.dart';
import '../widgets/prayer_options.dart';
import '../newui/glass_button.dart';
import '../newui/v3/v3.dart';
import '../newui/widgets.dart' show NxPressable;
import '../newui/tokens.dart' show Nx;

/// صف في قايمة تحريرية: رقم، عنوان، وصف، حالة.
/// صور هيدر الصلوات: رمزية (فجر، نار، صليب، غروب، قمر، ستار، قنديل، نجمة)، من غير وجوه.
/// للرندر بس: يستبدل صور الهيدر.
Map<String, String>? debugHeaderImages;
double? debugHeaderRatio;
double? debugHeaderAnchor;

String? entryHeaderImage(ContentEntry e) {
  if (e.moduleId != 'agpeya') return null;
  final o = debugHeaderImages?[e.id];
  if (o != null) return o;
  const m = {
    'agpeya-prime': 'ap_prime', 'agpeya-terce': 'ap_terce', 'agpeya-sext': 'ap_sext', 'agpeya-none': 'ap_none',
    'agpeya-vespers': 'ap_vespers', 'agpeya-compline': 'ap_compline', 'agpeya-veil': 'ap_veil',
    'agpeya-night1': 'ap_midnight', 'agpeya-night2': 'ap_midnight2', 'agpeya-night3': 'ap_midnight3',
  };
  final f = m[e.id];
  return f == null ? null : 'assets/img/$f.jpg';
}

/// نقطة ربط القص رأسيا لكل صورة (-1 فوق، 0 وسط) عشان ما يتقطعش راس ولا هالة.
const Map<String, double> _headerAnchorY = {
  'agpeya-prime': -1.0, 'agpeya-terce': -1.0, 'agpeya-sext': -1.0, 'agpeya-none': -1.0,
  'agpeya-vespers': -1.0, 'agpeya-compline': -0.2, 'agpeya-veil': -0.5,
  'agpeya-night1': -1.0, 'agpeya-night2': -0.6, 'agpeya-night3': -0.2,
};

/// هيدرات مصمّمة كاملة (الاسم والنص جوّه الصورة).
/// فاضية عن قصد: الملفات (assets/img/hdr_*_full.jpg) مش موجودة في المستودع
/// ولا في البناء، فالهيدر كان بيطلع مربع فاضي بعرض الشريط. كل ساعة بقت
/// تستخدم هيدر النص (الاسم + العنوان الفرعي). لو ماركو رجّع البانرات،
/// ترجع القايمة زي ما كانت وخلاص.
const Map<String, String> _fullBanner = {};

class EntryRow extends StatelessWidget {
  final ContentEntry entry;
  final bool last;
  final VoidCallback onTap;
  const EntryRow({super.key, required this.entry, required this.onTap, this.last = false});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: V3Pressable(
          onTap: onTap,
          builder: (pressed) => V3GlassBox(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: V3Claude.shell(radius: 18, pressed: pressed),
            child: Row(
          children: [
            if (entryHeaderImage(entry) != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Image.asset(entryHeaderImage(entry)!, width: 56, height: 56, fit: BoxFit.cover),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.title, style: TextStyle(color: fg, fontSize: 16.5, fontWeight: FontWeight.w600)),
                  if (entry.subtitle != null)
                    Text(entry.subtitle!, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12)),
                  if (last)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text('آخر ما فتحت', style: TextStyle(color: cyan, fontSize: 11, fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
            ),
            if (ContentStore.isMarked(entry.id)) const Padding(padding: EdgeInsets.only(left: 8), child: Icon(Icons.bookmark, color: cyan, size: 18)),
            if (!entry.hasText)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text('قيد التوثيق', style: TextStyle(color: fg.withValues(alpha: 0.45), fontSize: 10.5)),
              ),
            const Icon(Icons.chevron_left, color: cyan, size: 22),
          ],
            ),
          ),
      ),
    );
  }
}

/// شاشة قسم عامة: قايمة العناصر أو حالة القسم لو لسه ما فيهوش عناصر.
class ModuleScreen extends StatefulWidget {
  final ContentModule module;
  const ModuleScreen({super.key, required this.module});

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    if (m.id == 'psalmody') return PsalmodyScreen(module: m);
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final q = _q.text.trim();
    final list = m.entries.where((e) => q.isEmpty || e.title.contains(q) || (e.subtitle?.contains(q) ?? false)).toList();
    return Scaffold(
      body: _V3Backdrop(
        child: SafeArea(
          child: Column(
            children: [
              _V3TopBar(title: m.title),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    _V3GlassCard(
                      radius: Nx.rCard,
                      strength: 0.65,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: cyan.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(color: cyan.withValues(alpha: 0.22)),
                            ),
                            child: Icon(m.icon, color: cyan, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.title, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 4),
                                Text(m.subtitle, style: TextStyle(color: fg.withValues(alpha: 0.72), fontSize: 12, height: 1.5)),
                                const SizedBox(height: 8),
                                Text('${m.categories.length} أقسام • ${m.entries.length} عناصر',
                                    style: const TextStyle(color: cyan, fontSize: 10.5, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (m.id == 'readings') ...[
                      NxPressable(ripple: true, 
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DailyReadingsScreen()),
                        ),
                        child: FlatSurface(
                          child: Row(
                            children: [
                              const Icon(Icons.today, color: cyan, size: 22),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('قراءات اليوم', style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                                    Text('القطمارس والسنكسار من المحتوى المخزّن', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12)),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_left, color: cyan, size: 22),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (m.entries.isEmpty) ...[
                      const _Label('الأقسام'),
                      for (final c in m.categories)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)))),
                          child: Row(children: [
                            Expanded(child: Text(c.title, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w600))),
                            Text('قيد التوثيق', style: TextStyle(color: fg.withValues(alpha: 0.45), fontSize: 10.5)),
                          ]),
                        ),
                      const SizedBox(height: 16),
                      _StateNote(module: m),
                    ] else ...[
                      if (m.searchable)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _V3GlassCard(
                            radius: Nx.rCard,
                            strength: 0.55,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            child: TextField(
                              controller: _q,
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(color: fg, fontSize: 14),
                              decoration: InputDecoration(
                                isDense: true,
                                hintText: 'بحث',
                                hintStyle: TextStyle(color: fg.withValues(alpha: 0.5)),
                                prefixIcon: const Icon(Icons.search, color: cyan, size: 20),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ),
                      for (final category in m.categories)
                        if (list.any((e) => e.category == category.id)) ...[
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 4, end: 4, top: 8, bottom: 8),
                            child: Row(children: [
                              Container(width: 3, height: 17, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))),
                              const SizedBox(width: 8),
                              Expanded(child: Text(category.title, style: TextStyle(color: fg.withValues(alpha: 0.88), fontSize: 13, fontWeight: FontWeight.w800))),
                              Text('${list.where((e) => e.category == category.id).length}', style: TextStyle(color: fg.withValues(alpha: 0.42), fontSize: 11)),
                            ]),
                          ),
                          for (final e in list.where((entry) => entry.category == category.id))
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              child: EntryRow(
                                key: ValueKey(e.id),
                                entry: e,
                                last: e.id == ContentStore.lastEntry(m.id),
                                onTap: () async {
                                  await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e)));
                                  if (mounted) setState(() {});
                                },
                              ),
                            ),
                        ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String t;
  const _Label(this.t);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(t, style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
      );
}

class _StateNote extends StatelessWidget {
  final ContentModule module;
  const _StateNote({required this.module});
  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: cyan.withValues(alpha: 0.8), width: 2.5)),
      ),
      child: Text(
        'الهيكل والأقسام جاهزة. المحتوى: غير متوفر حاليًا، لأن كل نص لازم يتضاف بعد التوثيق.\n'
        'البحث: ${module.searchable ? 'هيشتغل أول ما تتضاف النصوص' : 'مش مطلوب في هذا القسم'}.\n'
        'الصوت: لسه مفيش تسجيلات مضافة لهذا القسم.',
        style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 12.5, height: 1.8),
      ),
    );
  }
}

/// شاشة عنصر: قارئ جاهز للنص، وبيانات المصدر، وعلامة مرجعية.
class EntryScreen extends StatefulWidget {
  final ContentEntry entry;
  const EntryScreen({super.key, required this.entry});

  @override
  State<EntryScreen> createState() => _EntryScreenState();
}

class _EntryScreenState extends State<EntryScreen> {
  List<ContentSection>? _loaded;
  final _acc = GlobalKey<SectionAccordionState>();
  List<GlobalKey> _keys = [];
  final _scroll = ScrollController();

  /// مفتاح البلوك المظلل الحالي، عشان نقدر نوديه نص الشاشة.
  final _activeBlockKey = GlobalKey();

  /// آخر مرة المستخدم سحب/لمس بنفسه. المتابعة التلقائية بتقف ٣ ثواني بعدها
  /// وبعدين ترجع لوحدها (ماركو، ١٣ ديسمبر).
  DateTime? _userScrollAt;
  static const Duration _followPause = Duration(seconds: 3);
  bool get _followAllowed =>
      _userScrollAt == null ||
      DateTime.now().difference(_userScrollAt!) >= _followPause;

  /// أي سحب بإيد المستخدم بيوقف متابعة الصوت شوية، عشان الشاشة ما تخطفش منه
  /// مكانه (شكوى ماركو، ١٣ ديسمبر).
  void _onUserScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.userScrollDirection != ScrollDirection.idle) {
      _userScrollAt = DateTime.now();
    }
  }

  /// البلوك المظلل في نص الشاشة، بحركة ناعمة ومقصوصة على مدى السكرول.
  void _centerActiveBlock() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final ro = _activeBlockKey.currentContext?.findRenderObject();
      if (ro == null) return;
      final vp = RenderAbstractViewport.of(ro);
      final off = vp.getOffsetToReveal(ro, 0.5).offset;
      final max = _scroll.position.maxScrollExtent;
      final target = off.clamp(0.0, max);
      if ((target - _scroll.position.pixels).abs() < 1) return;
      _scroll.animateTo(target,
          duration: const Duration(milliseconds: 420), curve: Curves.easeOut);
    });
  }

  /// ينزل على الجزء i بموضع محسوب من الـRenderObject بتاعه (مش ensureVisible):
  /// بنجيب إزاحة الجزء جوه الـviewport ونحرّك الـcontroller عليها مباشرة.
  /// ولو الجزء ظاهر بالكامل في الشاشة أصلًا، مفيش حركة خالص — أقل تحريك ممكن.
  void _reveal(int i) {
    if (!mounted || i < 0 || i >= _keys.length) return;
    final ro = _keys[i].currentContext?.findRenderObject();
    if (ro == null || !_scroll.hasClients) return;
    final vp = RenderAbstractViewport.of(ro);
    final off = vp.getOffsetToReveal(ro, 0.0).offset;
    final pos = _scroll.position;
    final h = ro is RenderBox ? ro.size.height : 0.0;
    final fullyVisible =
        pos.pixels <= off + 0.5 && pos.pixels + pos.viewportDimension >= off + h - 0.5;
    if (fullyVisible) return;
    final max = pos.maxScrollExtent;
    final target = off.clamp(0.0, max);
    if ((target - pos.pixels).abs() < 1) return;
    _scroll.animateTo(target,
        duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
  }
  int _cur = 0;

  @override
  void initState() {
    super.initState();
    ContentStore.setLast(widget.entry.moduleId, widget.entry.id);
    _scroll.addListener(_onUserScroll);
    _load();
    if (widget.entry.moduleId == 'agpeya') {
      AgpeyaTimings.load();
      AgpeyaPlayer.instance.downloading.addListener(_onDownload);
      AgpeyaPlayer.instance.downloadError.addListener(_onDownload);
      AgpeyaPlayer.instance.localLinks.addListener(_onDownload);
      AgpeyaPlayer.instance.streamingLink.addListener(_onDownload);
      AgpeyaPlayer.instance.probeTick.addListener(_onDownload);
      // المدة بتيجي بعد التحميل/التهيئة، والتقدير بيعتمد عليها.
      AgpeyaPlayer.instance.duration.addListener(_onDownload);
      AgpeyaPlayer.instance.position.addListener(_onAudioPos);
      // توقيتات الأجبية (الشكل الجديد: عنصر لكل فقرة) — بتحمّل مرة واحدة.
      AgpeyaTimings.load();
      // فحص الساعة: متخزنة ولا لأ وحجمها — عشان الاختيار يبان بالحجم الصح.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final pl = AgpeyaPlayer.instance;
        final l = pl.links[widget.entry.id] ??
            (pl.readerName.isEmpty ? null : agpeyaUrlFor(pl.readerName, widget.entry.id));
        if (l != null) pl.probe(l);
      });
    }
  }

  int _audioPart = -1;

  /// المستخدم سحب بإيده أو دوس على بلوك: بنوقف متابعة الصوت فورًا، لأن
  /// المتابعة كانت بترجّعه لأول المزمور كل ما الصوت يدخل جزء جديد
  /// (شكوى ماركو، ١٣ ديسمبر). بترجع تلقائي أول ما الصوت يتشغّل من جديد.
  bool _wasPlaying = false;

  /// آخر جزء الشاشة نزلت عليه مع الصوت (عشان مايتنزّلش لنفس الجزء مرتين).
  int _followed = -1;

  /// بلوكات الساعة على مستوى الفقرات: قايمة بدايات لكل فقرة معروضة.
  /// المصدر: توقيتات مقاسة للتسجيل اللي شغال، وإلا قايمة agpeya_timings.json
  /// (الشكل الجديد: عنصر لكل فقرة). الشرط في الحالتين: الطول = عدد الفقرات
  /// المعروضة بالظبط، وإلا مفيش بلوكات ومفيش تظليل ولا نقل صوت.
  /// خط زمني كامل للساعة: كل جملة ليها بداية. المصدر: مراسي الأقسام المقاسة
  /// + توقيتات الجمل المقاسة، والباقي بيتحسب بالتناسب مع طول النص بينهم.
  /// (lib/agpeya/agpeya_timeline.dart)
  ResolvedTimeline? _tl;
  String _tlKey = '';

  ResolvedTimeline? get _timeline {
    final secs = _loaded ?? widget.entry.sections;
    if (secs.isEmpty) return null;
    final p = AgpeyaPlayer.instance;
    final url = p.url.value ?? '';
    final dur = p.duration.value.inMilliseconds;
    final key = '${widget.entry.id}|$url|$dur|${secs.length}';
    if (key == _tlKey) return _tl;
    _tlKey = key;
    final tl = resolveTimeline(
      sections: AgpeyaSentenceBlocks.perSection(secs),
      // مرساة الأقسام القديمة (kAgpeyaMeasuredStarts) اتشالت ١٩/١٢: كانت
      // بتقفل نهاية كل قسم قبل بداية اللي بعده بـ٣–٣٧ ث، فالتظليل يتأخر.
      // التوقيتات الجديدة (agpeya_timings.json) بلوك-بلوك وكافية.
      sectionStarts: null,
      blockStarts: url.isEmpty ? null : AgpeyaTimings.blockStartsFor(widget.entry.id, url),
      durationMs: dur > 0 ? dur : null,
    );
    // الأقسام المتكررة (كيريي إليسون ٤١ مرة: نص قصير ووقت طويل): وزن الحروف
    // مالوش معنى فيها، فبنلغى تلوين الجملة ونظلل القسم كله.
    if (tl != null) {
      final offs = AgpeyaSentenceBlocks.of(secs).sectionOffsets;
      for (var i = 0; i < secs.length && i < offs.length; i++) {
        if (secs[i].repeat <= 0) continue;
        final end = i + 1 < offs.length ? offs[i + 1] : tl.starts.length;
        for (var k = offs[i]; k < end && k < tl.starts.length; k++) {
          tl.quality[k] = BlockQuality.interpolated;
          tl.errMs[k] = -1;
        }
      }
    }
    _tl = tl;
    return _tl;
  }

  /// التسجيل الحالي للساعة دي (لو القارئ الحالي عنده تسجيل لها).
  String? get _entryLink {
    final p = AgpeyaPlayer.instance;
    return p.links[widget.entry.id] ??
        (p.readerName.isEmpty ? null : agpeyaUrlFor(p.readerName, widget.entry.id));
  }

  /// البانر يظهر لما التسجيل اللي شغال مالوش جدول مقاس — حتى قبل ما المدة
  /// تتحمّل، لأن انتظار المدة كان بيخلي المستخدم يشوف الشاشة من غير أي إشارة
  /// إن التوقيت تقديري.
  bool get _needsEstimateBanner {
    if (_timeline?.estimated ?? false) return true;
    final l = _entryLink;
    if (l == null) return false; // مفيش تسجيل خالص: مفيش كلام عن توقيت
    return AgpeyaTimings.blockStartsFor(widget.entry.id, l) == null;
  }

  int _activeBlock = -1;

  /// الجزء اللي فيه البلوك ده (عشان تظليل الجزء يفضل متسق مع البلوك).
  int _sectionOfBlock(int block) {
    final secs = _loaded ?? widget.entry.sections;
    if (secs.isEmpty) return -1;
    final b = AgpeyaSentenceBlocks.of(secs);
    for (var i = 0; i < b.sectionOffsets.length; i++) {
      if (block < b.sectionOffsets[i] + b.sectionCounts[i]) return i;
    }
    return secs.length - 1;
  }

  /// الدوس على بلوك = نقل الصوت لبدايته. البلوك اللي مالوش توقيت (-1)
  /// مش بينقل لمكان غلط.
  void _tapBlock(int block) {
    if (block < 0) return;
    final tl = _timeline;
    if (tl == null || block >= tl.starts.length) return;
    final sec = _sectionOfBlock(block);
    // وضع تقديري (تسجيل من غير أي قياس): بننقل لبداية القسم بس.
    final idx = tl.estimated ? (sec >= 0 ? _firstBlockOfSection(sec) : -1) : block;
    final target = (idx >= 0 && idx < tl.starts.length) ? tl.starts[idx] : -1;
    // الدوس على بلوك بيظلله وينقل الصوت لبدايته وبس — مفيش أي سكرول.
    // (باج ماركو ١٣ ديسمبر: الصفحة كانت بتطلع لفوق لأول الجزء/الساعة، لأن
    // الدوس كان بينده jumpTo اللي بيعمل animateTo لموضع الجزء من أوله.)
    _userScrollAt = DateTime.now();
    if (sec >= 0) _followed = sec;
    if (target < 0) {
      // الجزء ده مش موجود في التلاوة دي (زي المقدمة في تسجيل بيبدأ من المزمور الأول).
      setState(() => _cur = sec >= 0 ? sec : _cur);
      if (sec >= 0) _acc.currentState?.jumpTo(sec);
      _notRecordedHint();
      if (!AgpeyaPlayer.instance.playing.value &&
          AgpeyaPlayer.instance.downloading.value == null &&
          sec >= 0) {
        _startFromPart(sec);
      }
      return;
    }
    var ms = target;
    if (!tl.estimated && tl.quality[block] == BlockQuality.interpolated && ms > 400) ms -= 400;
    setState(() {
      _activeBlock = tl.colorBlock(block) ? block : -1;
      if (sec >= 0) _cur = sec;
    });
    _pendingPart = sec >= 0 ? sec : null;
    final p = AgpeyaPlayer.instance;
    if (p.isThis(widget.entry.id)) {
      p.seekTo(Duration(milliseconds: ms));
    } else {
      p.startAtMs = ms;
    }
    // جملة اتلمست ومفيش صوت شغال: القراءة تبدأ من الجزء اللي فيه الجملة دي.
    if (!p.playing.value && p.downloading.value == null && sec >= 0) _startFromPart(sec);
  }

  int _firstBlockOfSection(int sec) {
    final secs = _loaded ?? widget.entry.sections;
    if (secs.isEmpty || sec < 0 || sec >= secs.length) return 0;
    return AgpeyaSentenceBlocks.of(secs).sectionOffsets[sec];
  }

  bool _hintShown = false;
  void _notRecordedHint() {
    if (_hintShown || !mounted) return;
    _hintShown = true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('الجزء ده مش موجود في التسجيل ده'), duration: Duration(seconds: 3)),
    );
  }

  // حدود الأجزاء التقديرية (من طول النص على مدة الملف) وكاش على المفتاح.
  List<int>? _estStarts;
  int _estKey = 0;

  /// حدود الأجزاء: التقدير من نص كل جزء على مدة الملف.
  /// توقيتات assets/agpeya_timings.json مش لكل قارئ وطلعت غلط على التسجيلات،
  /// فمش بنستخدمها هنا — أول ما تيجي توقيتات متقاسة لكل قارئ تبقى هي الأساس.
  /// أول جزء موجود فعلاً في التسجيل. للملفات اللي بتبدأ من أول مزمور،
  /// الأجزاء اللي قبل أول مزمور (مقدمة كل ساعة، الصلاة الربانية، صلاة الشكر،
  /// المزمور الخمسون، بدء الصلاة) مش في التسجيل خالص.
  int _audioFirst(List<ContentSection> secs) {
    final p = AgpeyaPlayer.instance;
    if (!agpeyaStartsAtFirstPsalm(p.url.value ?? "")) return 0;
    final first = RegExp(r'^\(\s*1\s*\)');
    for (var i = 0; i < secs.length; i++) {
      final t = secs[i].title.trim();
      if (t.contains('المزمور') && first.hasMatch(t)) return i;
    }
    for (var i = 0; i < secs.length; i++) {
      if (secs[i].title.contains('المزمور')) return i;
    }
    return 0;
  }

  /// بدايات الأجزاء بالمللي ثانية. الأجزاء اللي مش في التسجيل بتبقى -1.
  /// الحساب: طول نص كل جزء موجود ÷ مجموع أطوالهم × (مدة الملف − مدة المقدمة الصوتية)،
  /// والأول بيبدأ من أول ثانية كلام.
  List<int>? get _partStarts {
    final p = AgpeyaPlayer.instance;
    if (!p.isThis(widget.entry.id)) return null;
    final durMs = p.duration.value.inMilliseconds;
    if (durMs <= 0) return null;
    final secs = _loaded ?? widget.entry.sections;
    if (secs.isEmpty) return null;
    // توقيتات مقاسة من الصوت نفسه (أولوية) — مفيش تقدير لو موجودة.
    final measured = agpeyaMeasuredStarts(p.url.value ?? "");
    if (measured != null && measured.length == secs.length) {
      final key0 = durMs * 31 + secs.length + 999331;
      if (_estStarts != null && _estKey == key0) return _estStarts;
      _estStarts = measured;
      _estKey = key0;
      return measured;
    }
    final first = _audioFirst(secs);
    final head = agpeyaSpeechStartMs(p.url.value ?? "").clamp(0, durMs ~/ 2);
    final key = durMs * 31 + secs.length + first * 7919 + head;
    if (_estStarts != null && _estKey == key) return _estStarts;
    final weights = <int>[
      for (var i = first; i < secs.length; i++)
        secs[i].paragraphs.fold<int>(0, (a, t) => a + t.length).clamp(1, 1 << 30)
    ];
    final span = durMs - head;
    final est = AgpeyaTimings.estimateStarts(weights, span);
    final out = List<int>.filled(secs.length, -1);
    if (est != null) {
      for (var i = 0; i < est.length; i++) {
        out[first + i] = head + est[i];
      }
    }
    _estStarts = out;
    _estKey = key;
    return out;
  }

  int _partAt(Duration pos) {
    final st = _partStarts;
    if (st == null) return -1;
    var i = -1;
    final ms = pos.inMilliseconds;
    for (var k = 0; k < st.length; k++) {
      if (st[k] >= 0 && ms >= st[k]) i = k;
    }
    return i;
  }

  /// تلوين الجزء اللي الصوت واقف فيه — من غير أي قفز أو تمرير تلقائي.
  void _onAudioPos() {
    final e = widget.entry;
    final p = AgpeyaPlayer.instance;
    if (!p.isThis(e.id)) return;
    // جزء مطلوب من لمس المستخدم: أول ما مدة الملف تبقى معروفة بنحسب بداية
    // الجزء وننقل الصوت عليها مرة واحدة.
    final want = _wantPart;
    if (want != null) {
      final wantSt = _partStarts;
      if (wantSt != null && want < wantSt.length) {
        _wantPart = null;
        if (wantSt[want] > 0 &&
            (p.position.value.inMilliseconds - wantSt[want]).abs() > 2500) {
          p.seekTo(Duration(milliseconds: wantSt[want]));
          return;
        }
      }
    }
    final tl = _timeline;
    if (tl != null && !tl.estimated) {
      final b = tl.indexAt(p.position.value.inMilliseconds);
      // سياسة التظليل: الجملة بتتلوّن بس لو هامش خطأها ≤ ٢٥ ثانية. غير كده
      // بنظلل القسم كله (playingIndex) وما بنأكدش إن جملة معيّنة بتتقال.
      final shown = (b >= 0 && tl.colorBlock(b)) ? b : -1;
      if (shown != _activeBlock) {
        _activeBlock = shown;
        if (mounted) setState(() {});
        // البلوك الجديد يتودّي نص الشاشة — إلا لو المستخدم لسه بيسحب.
        if (mounted && shown >= 0 && _followAllowed) _centerActiveBlock();
      }
    }
    final i = _partAt(p.position.value);
    if (i < 0 || i == _audioPart) return;
    _audioPart = i;
    // المستخدم فتح جزء والصوت لسه ما وصلوش: التظليل يفضل على اللي فتحه.
    if (_pendingPart != null) {
      if (i < _pendingPart!) return;
      _pendingPart = null;
    }
    if (mounted) setState(() => _cur = i);
    // الشاشة تتابع اللي بيتقرأ: أول ما الصوت يدخل جزء جديد، الجزء ده بيتفتح
    // والصف بيتنزّل عليه لوحده — ماركو ماينزلش يدوس على اللي بعده.
    // آخر جزء في الصلاة مفيش بعده، فالتشغيل بيقف عنده ومابيكمّلش للساعة اللي بعدها.
    final playing = p.playing.value;
    _wasPlaying = playing;
    if (playing && i != _followed && _followAllowed) {
      _followed = i;
      _acc.currentState?.jumpTo(i);
      // الجسم المفتوح بياخد حجمه على AnimatedSize (240ms) فالضبط الأول بيطلع
      // بمقاس قديم؛ بنعيده مرة واحدة بعد ما يستقر.
      Future<void>.delayed(const Duration(milliseconds: 320), () {
        if (mounted && _followed == i) _acc.currentState?.jumpTo(i);
      });
    }
  }

  @override
  void dispose() {
    if (widget.entry.moduleId == 'agpeya') {
      AgpeyaPlayer.instance.position.removeListener(_onAudioPos);
      AgpeyaPlayer.instance.downloading.removeListener(_onDownload);
      AgpeyaPlayer.instance.downloadError.removeListener(_onDownload);
      AgpeyaPlayer.instance.localLinks.removeListener(_onDownload);
      AgpeyaPlayer.instance.streamingLink.removeListener(_onDownload);
      AgpeyaPlayer.instance.probeTick.removeListener(_onDownload);
      AgpeyaPlayer.instance.duration.removeListener(_onDownload);
      _scroll.dispose();
    }
    super.dispose();
  }

  /// موضع السحب اليدوي على شريط التقدّم (بالمللي ثانية)، أو null لو مفيش سحب.
  double? _dragMs;

  String _fmtDur(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours;
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  /// شريط الاستماع في صلاة الأجبية: تشغيل/إيقاف، موضع التشغيل، والجزء الشغال.
  Widget _agpeyaBar(ContentEntry e, List<ContentSection> secs, Color fg, bool fabMode) {
    final p = AgpeyaPlayer.instance;
    // الرابط بييجي من شاشة الأجبية، ولو الشاشة دي اتفتحت من مكان تاني بيتحسب من القارئ المختار.
    final link = p.links[e.id] ?? (p.readerName.isEmpty ? null : agpeyaUrlFor(p.readerName, e.id));
    // القارئ المختار مالوش تسجيل للساعة: سطر واضح وزرار يغيّر القارئ، مش اختفاء صامت.
    if (link == null) {
      return Container(
        padding: EdgeInsets.fromLTRB(12, 8, fabMode ? 78 : 12, 8),
        decoration: const BoxDecoration(
          color: Color(0xFF071B3B),
          border: Border(top: BorderSide(color: Colors.white12)),
        ),
        child: Row(children: [
          const Icon(Icons.mic_off_rounded, color: Colors.white54, size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('لا يتوفر تسجيل بالصوت المختار.',
                maxLines: 2,
                style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4)),
          ),
          NxButton(
            label: 'اختار قارئ تاني',
            em: 13,
            onTap: _showReaderSheet,
          ),
        ]),
      );
    }
    return ValueListenableBuilder<String?>(
      valueListenable: p.url,
      builder: (_, curUrl, __) => ValueListenableBuilder<bool>(
        valueListenable: p.playing,
        builder: (_, on, __) => ValueListenableBuilder<Duration>(
          valueListenable: p.position,
          builder: (_, pos, __) => ValueListenableBuilder<Duration>(
            valueListenable: p.duration,
            builder: (_, dur, __) {
              final mine = curUrl == link;
              final dl = p.downloading.value;
              final dlErr = p.downloadError.value == link;
              final hasLocal = p.localLinks.value.contains(link);
              final streaming = mine && p.streamingLink.value == link;
              // قبل أي تشغيل: اختار تنزيل ولا بث. مفيش تنزيل بيبدأ لوحده.
              final choice = !mine && dl == null && !dlErr && !hasLocal;
              final noteSeen = AppState.prefs.getBool('agpeya_dl_note_seen') ?? false;
              final pct = dl == null ? 0 : (dl * 100).round().clamp(0, 100);
              final bytes = OfflineStore.totalOf(link).value;
              final mbTotal = bytes == null ? null : (bytes / 1048576).round();
              final mbNow = bytes == null || dl == null
                  ? null
                  : ((bytes * dl.clamp(0.0, 1.0)) / 1048576).toStringAsFixed(1);
              final now = _dragMs != null
                  ? Duration(milliseconds: _dragMs!.round())
                  : (mine ? pos : Duration.zero);
              final total = mine ? dur : Duration.zero;
              final frac = dl != null
                  ? dl.clamp(0.0, 1.0)
                  : total.inMilliseconds == 0
                      ? 0.0
                      : (now.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
              final part = _partAt(now);

              final String headline = dl != null
                  ? (mbTotal == null ? 'بيتنزّل $pct٪' : 'بيتنزّل $pct٪ · $mbNow من $mbTotal ميجا')
                  : dlErr
                      ? 'التنزيل مكملش'
                      : streaming
                          ? 'بث مباشر'
                          : part >= 0 && part < secs.length
                              ? 'دلوقتي: ${secs[part].title}'
                              : 'استماع: ${e.title}';

              Widget leading() {
                if (dl != null) {
                  return SizedBox(
                    width: 52,
                    height: 52,
                    child: CustomPaint(
                      painter: ProgressRingPainter(frac),
                      child: const Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white70),
                        ),
                      ),
                    ),
                  );
                }
                if (dlErr) {
                  return NxPressable(
                    onTap: () => p.retryDownload(),
                    child: SizedBox(
                      width: 52,
                      height: 52,
                      child: CustomPaint(
                        painter: ProgressRingPainter(0),
                        child: const Center(child: Icon(Icons.refresh_rounded, color: cyan, size: 26)),
                      ),
                    ),
                  );
                }
                if (choice) {
                  return const SizedBox(
                    width: 52,
                    height: 52,
                    child: Center(child: Icon(Icons.headphones_rounded, color: cyan, size: 26)),
                  );
                }
                return NxPressable(
                  onTap: () => _playAgpeya(e, link),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: CustomPaint(
                      painter: ProgressRingPainter(frac),
                      child: Center(
                        child: Icon(
                          mine && on ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                );
              }

              Widget sub() {
                if (dl != null) {
                  return Text(
                    noteSeen
                        ? 'بينزل من النت — استنى يخلص وشغّل عادي'
                        : 'الساعة بتتنزّل مرة واحدة وتشتغل بعدها أوفلاين',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: cyan.withValues(alpha: 0.9), fontSize: 11.5),
                  );
                }
                if (dlErr) {
                  return const Text('اتأكد من النت وجرّب تاني',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Color(0xFFFF8A80), fontSize: 11.5));
                }
                if (choice) {
                  return Text('تحميل واستماع أوفلاين، أو بث مباشر',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 11.5, height: 1.35));
                }
                if (streaming) {
                  return Text('حمّل الساعة واستمع أوفلاين لتجربة أفضل',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: cyan.withValues(alpha: 0.9), fontSize: 11.5, height: 1.35));
                }
                return Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('${_fmtDur(now)} / ${_fmtDur(total)}',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 11.5)),
                    if (hasLocal)
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.offline_pin_outlined, color: Color(0xFF6BE3A2), size: 13),
                        const SizedBox(width: 4),
                        Text(mbTotal == null ? 'جاهز أوفلاين' : 'جاهز أوفلاين · $mbTotal ميجا',
                            style: const TextStyle(
                                color: Color(0xFF6BE3A2), fontSize: 11, fontWeight: FontWeight.w700)),
                      ]),
                  ],
                );
              }

              Widget bottom() {
                if (dl != null) {
                  return SizedBox(
                    height: 24,
                    child: Center(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: dl.clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation(cyan),
                        ),
                      ),
                    ),
                  );
                }
                if (dlErr) {
                  return SizedBox(
                    height: 24,
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbShape: SliderComponentShape.noThumb,
                        overlayShape: SliderComponentShape.noOverlay,
                        activeTrackColor: Colors.transparent,
                        inactiveTrackColor: Colors.white12,
                      ),
                      // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                      child: const Slider(value: 0, max: 1, onChanged: null),
                    ),
                  );
                }
                if (choice) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Row(children: [
                      Expanded(
                        child: Center(
                          child: NxButton(
                            label: mbTotal == null ? 'تحميل الساعة' : 'تحميل $mbTotal ميجا',
                            em: 13,
                            onTap: () => _playAgpeya(e, link, mode: 'download'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Center(
                          child: NxButton(
                            label: 'اسمع من غير تحميل',
                            em: 13,
                            onTap: () => _playAgpeya(e, link, mode: 'stream'),
                          ),
                        ),
                      ),
                    ]),
                  );
                }
                if (streaming) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 4),
                    child: Row(children: [
                      GlassSurface(
                        em: 12,
                        onTap: () => _playAgpeya(e, link, mode: 'download'),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.download_rounded, size: 16, color: cyan),
                            SizedBox(width: 6),
                            Text('تحميل واستماع أوفلاين',
                                style: TextStyle(fontFamily: 'Cairo', color: cyan, fontSize: 12, fontWeight: FontWeight.w800)),
                          ]),
                        ),
                      ),
                    ]),
                  );
                }
                return SizedBox(
                  height: 24,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                      overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                      activeTrackColor: cyan,
                      inactiveTrackColor: Colors.white24,
                      thumbColor: Colors.white,
                    ),
                    // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                    child: Slider(
                      value: total.inMilliseconds == 0
                          ? 0
                          : now.inMilliseconds.toDouble().clamp(0, total.inMilliseconds.toDouble()),
                      max: total.inMilliseconds == 0 ? 1 : total.inMilliseconds.toDouble(),
                      onChanged: total.inMilliseconds == 0 || !mine
                          ? null
                          : (v) => setState(() => _dragMs = v),
                      onChangeEnd: total.inMilliseconds == 0 || !mine
                          ? null
                          : (v) {
                              p.seekTo(Duration(milliseconds: v.round()));
                              setState(() => _dragMs = null);
                            },
                    ),
                  ),
                );
              }

              return Container(
                padding: EdgeInsets.fromLTRB(12, 4, fabMode ? 78 : 12, 4),
                decoration: const BoxDecoration(
                  color: Color(0xFF071B3B),
                  border: Border(top: BorderSide(color: Colors.white12)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    leading(),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(headline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        sub(),
                      ]),
                    ),
                    if (dlErr)
                      NxButton(
                        label: 'جرّب تاني',
                        em: 13,
                        onTap: () => p.retryDownload(),
                      )
                    else
                      _V3IconButton(
                        tooltip: 'تغيير القارئ',
                        icon: const Icon(Icons.record_voice_over_outlined, color: Colors.white70, size: 20),
                        onPressed: _showReaderSheet,
                      ),
                  ]),
                  bottom(),
                ]),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _load() async {
    final s = LocalContent.has(widget.entry.moduleId)
        ? await LocalContent.sections(widget.entry.moduleId, widget.entry.id)
        : await AgpeyaContent.sections(widget.entry.id);
    if (mounted && s != null && s.isNotEmpty) setState(() => _loaded = s);
  }

  void _onDownload() {
    if (mounted) setState(() {});
  }

  /// قايمة القرّاء: التبديل بيحافظ على نفس الصلاة ونفس الموضع.
  /// القراء مرتبين بطول الاسم المعروض: الأقصر الأول.
  static List<String> _readersByLength() => agpeyaReadersByLength();

  void _showReaderSheet() =>
      showAgpeyaReaderSheet(context, onChanged: () => setState(() {}));

  /// الضغط على جزء بينقل الصوت لبدايته — على التقدير من نص الجزء —
  /// ولو مفيش صوت شغال بيبدأ يقرأ من الجزء ده (زي الإنجيل).
  void _seekToPart(int i) {
    if (i < 0) return;
    setState(() => _cur = i);
    _pendingPart = i;
    final st = _partStarts;
    final p = AgpeyaPlayer.instance;
    if (st != null && i < st.length) {
      if (!p.isThis(widget.entry.id)) {
        // لسه مفيش صوت للساعة دي: بنسجّل الجزء اللي المستخدم فتحه، والتشغيل
        // هيبدأ من أول الجزء ده بدل ما يكمّل من آخر موضع محفوظ.
        p.startAtMs = st[i] > 0 ? st[i] : null;
      } else if (st[i] >= 0) {
        p.seekTo(Duration(milliseconds: st[i]));
      }
    }
    if (!p.playing.value && p.downloading.value == null) _startFromPart(i);
  }

  /// جزء مطلوب بعد ما الصوت يحمّل: بدايات الأجزاء مابتتحسبش قبل ما مدة
  /// الملف تبقى معروفة، فالبداية بتتسجّل هنا وتتنفّذ أول ما المدة توصل.
  int? _wantPart;

  /// يبدأ قراءة الساعة من الجزء [i]: نفس اللي بيحصل لما تدوس على جزء في
  /// الإنجيل — الصوت يشتغل من الجزء ده والنص يتفتح عليه.
  Future<void> _startFromPart(int i) async {
    final e = widget.entry;
    final p = AgpeyaPlayer.instance;
    final link =
        p.links[e.id] ?? (p.readerName.isEmpty ? null : agpeyaUrlFor(p.readerName, e.id));
    if (link == null) return; // مفيش تسجيل للقارئ المختار: الشريط بيقولها
    _wantPart = i;
    final measured = agpeyaMeasuredStarts(link);
    final st = _partStarts;
    final ms = measured != null && i < measured.length
        ? measured[i]
        : (st != null && i < st.length ? st[i] : -1);
    if (ms > 0) {
      p.startAtMs = ms;
      _wantPart = null;
    }
    await _playAgpeya(e, link);
  }

  /// الجزء اللي المستخدم فتحه قبل ما الصوت يشتغل — التظليل بيفضل عليه لحد
  /// ما الصوت يوصل بدايته، عشان مايقفزش لحظة على آخر الجزء اللي قبله.
  int? _pendingPart;

  final Set<String> _psalmNoticeOk = {};

  /// رسالة قبل التشغيل للتسجيلات اللي بتبدأ من المزمور الأول (مرة واحدة لكل ملف).
  Future<bool> _confirmPsalmStart(String link) async {
    if (!agpeyaStartsAtFirstPsalm(link) || _psalmNoticeOk.contains(link)) return true;
    if (!mounted) return false;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF0B2247),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GlassTokens.cardRadius)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.info_outline_rounded, color: cyan, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('الصلاة تبدأ من المزمور الأول',
                    style: TextStyle(
                        color: textOn(AppState.baseBg()), fontSize: 15.5, fontWeight: FontWeight.w800)),
              ),
            ]),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NxButton(
                label: 'تمام',
                em: 14,
                onTap: () => Navigator.pop(ctx, true),
              ),
            ),
          ]),
        ),
      ),
    );
    if (ok != true) return false;
    _psalmNoticeOk.add(link);
    return true;
  }

  /// تشغيل صوت الأجبية من شاشة الصلاة: رسالة الأول لو الملف بيبدأ من المزامير،
  /// وبعدين التشغيل يبدأ من أول الملف (التسجيل نفسه بيبدأ بالمزمور الأول).
  Future<void> _playAgpeya(ContentEntry e, String link, {String mode = 'toggle'}) async {
    final p = AgpeyaPlayer.instance;
    if (!await _confirmPsalmStart(link)) return;
    if (mode == 'download') {
      await p.downloadAndPlay(link: link, entry: e.id, name: e.title);
    } else if (mode == 'stream') {
      await p.playStreaming(link: link, entry: e.id, name: e.title);
    } else {
      await p.toggle(link: link, entry: e.id, name: e.title);
    }
  }

  void _go(int i, List<ContentSection> secs) {
    if (i < 0 || i >= secs.length) return;
    setState(() => _cur = i);
    _acc.currentState?.jumpTo(i);
    _pendingPart = i;
    final st = _partStarts;
    if (st == null || i >= st.length || st[i] < 0) return;
    final p = AgpeyaPlayer.instance;
    if (p.isThis(widget.entry.id)) {
      p.seekTo(Duration(milliseconds: st[i]));
    } else {
      p.startAtMs = st[i];
    }
  }

  /// شريط تحت القارئ: الجزء اللي بعده بزر واضح، والسابق جنبه، ورقم الجزء الحالي.
  /// اللمس على الشاشة نفسه مش بينقل جزء، عشان مفيش تنقل بالغلط أثناء الصلاة.
  Widget _pager(List<ContentSection> secs, Color fg, bool fabMode) {
    final next = _cur + 1 < secs.length ? _cur + 1 : -1;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, fabMode ? 78 : 12, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0B2247).withValues(alpha: 0.94),
        border: const Border(top: BorderSide(color: Colors.white12)),
      ),
      child: Row(children: [
        if (fabMode) _pagerInfo(secs, fg),
        if (fabMode) const SizedBox(width: 12),
        if (next >= 0)
          Expanded(
            child: GlassLens(
              radius: BorderRadius.circular(100),
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              onTap: () => _go(next, secs),
              caustic: false,
              innerRim: false,
              sheen: false,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.arrow_back, color: cyan, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text('التالي: ${secs[next].title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w800)),
                ),
              ]),
            ),
          )
        else
          Expanded(
            child: Text('آخر جزء في الصلاة', style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 13.5)),
          ),
        if (!fabMode) const SizedBox(width: 12),
        if (!fabMode) _pagerInfo(secs, fg),
      ]),
    );
  }

  Widget _pagerInfo(List<ContentSection> secs, Color fg) => SizedBox(
      width: 78,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text('${uiNum(_cur + 1)} / ${uiNum(secs.length)}',
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
        if (_cur > 0)
          NxPressable(ripple: true, 
            onTap: () => _go(_cur - 1, secs),
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(children: [
                Text('السابق', style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 12)),
                Icon(Icons.arrow_forward, color: fg.withValues(alpha: 0.75), size: 16),
              ]),
            ),
          ),
      ])));

  @override
  Widget build(BuildContext context) {
    final e = widget.entry;
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final marked = ContentStore.isMarked(e.id);
    final secs = _loaded ?? e.sections;
    if (_keys.length != secs.length) _keys = List.generate(secs.length, (_) => GlobalKey());
    final nav = AppState.partNav.value;
    // في صلاة الأجبية الزر العائم بيتشال: شريط الاستماع وشريط التالي/السابق
    // بياخدوا العرض كله، والتنقل بين الأجزاء موجود في الشريط العلوي.
    final showFab = nav == 'fab' && secs.length > 1 && e.moduleId != 'agpeya';
    return Scaffold(
      floatingActionButton: showFab ? _PartsFab(sections: secs, current: _cur, onPick: (i) => _acc.currentState?.jumpTo(i)) : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      body: _V3Backdrop(
        child: SafeArea(
          child: Column(
            children: [
              _V3TopBar(
                title: e.title,
                actions: [
                  if (secs.length > 1)
                    _V3IconButton(
                      tooltip: 'طريقة التنقل بين الأجزاء',
                      icon: Icon(nav == 'fab' ? Icons.view_list_outlined : Icons.linear_scale, color: fg),
                      onPressed: () => setState(() => AppState.setPartNav(nav == 'fab' ? 'chips' : 'fab')),
                    ),
                  if (e.moduleId == 'agpeya')
                    _V3IconButton(
                      tooltip: 'عِش الأجواء: الخط والخلفية والأصوات',
                      icon: Icon(Icons.spa_outlined, color: fg),
                      onPressed: () => showPrayerOptionsSheet(context),
                    ),
                  _V3IconButton(
                    icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border, color: marked ? cyan : fg),
                    onPressed: () async {
                      await ContentStore.toggleMark(e.id);
                      if (mounted) setState(() {});
                    },
                  ),
                ],
              ),
              if (nav == 'chips' && secs.length > 1)
                _PartChips(sections: secs, current: _cur, onPick: (i) => _go(i, secs)),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  // مسافة تحت المحتوى قد نص الشاشة عشان آخر بلوك يقدر يطلع
                  // يقف في نص الشاشة (ماركو، ١٣ ديسمبر).
                  padding: EdgeInsets.fromLTRB(
                      16, 8, 16, 90 + MediaQuery.sizeOf(context).height * 0.5),
                  // الأجزاء كلها مبنية (كلها عناوين مقفولة إلا اللي بيتقرأ)، عشان
                  // الشاشة تقدر تنزل على الجزء اللي الصوت دخل فيه وهي مقفولة.
                  cacheExtent: 6000,
                  children: [
                    FlatEntryHeader(entry: e),
                    if ((_loaded ?? e.sections).isNotEmpty)
                      SectionAccordion(
                          emphasize: e.moduleId == 'agpeya',
                          key: _acc,
                          sections: _loaded ?? e.sections,
                          keys: _keys,
                          playingIndex: e.moduleId == 'agpeya'
                              ? _partAt(AgpeyaPlayer.instance.position.value)
                              : -1,
                          onPick: e.moduleId == 'agpeya' ? _seekToPart : null,
                          onReveal: _reveal,
                          onUserTouch: () => _userScrollAt = DateTime.now(),
                          activeBlock: _activeBlock,
                          activeBlockKey: _activeBlockKey,
                          onTapBlock: e.moduleId == 'agpeya' ? _tapBlock : null,
                          onOpenChanged: (i) => setState(() => _cur = i < 0 ? _cur : i))
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(border: Border(right: BorderSide(color: cyan.withValues(alpha: 0.8), width: 2.5))),
                        child: Text(
                          'نص هذه الصلاة غير متوفر حاليًا. الشاشة والقارئ جاهزين، والنص هيتضاف بعد التوثيق.\n'
                          'الصوت: ${e.hasAudio ? 'متوفر' : 'لسه غير متوفر'}.',
                          style: TextStyle(color: fg.withValues(alpha: 0.8), fontSize: 13.5, height: 1.9),
                        ),
                      ),
                    if ((_loaded ?? e.sections).isNotEmpty && !e.hasText && _loaded == null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'الأجزاء اللي فوق جاهزة كقايمة. النصوص نفسها لسه قيد التوثيق، وهتظهر في مكانها أول ما تتوثق.',
                        style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12, height: 1.8),
                      ),
                    ],
                  ],
                ),
              ),
              // وضع تقريبي: التسجيل ده مالوش أي قياسات، فالتنقل على مستوى
              // الأقسام بس — بنقولها للمستخدم بدل ما نوهمه بدقة مش موجودة.
              if (e.moduleId == 'agpeya' && _needsEstimateBanner)
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  color: const Color(0xFF3A2A05).withValues(alpha: 0.9),
                  child: const Row(children: [
                    Icon(Icons.info_outline_rounded, color: Color(0xFFFFD166), size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text('توقيت التسجيل ده تقريبي: مفيش قياسات للتسجيل ده، فالتنقل بين الأجزاء تقديري لحد ما يتقاس.',
                          style: TextStyle(color: Color(0xFFFFE9AE), fontSize: 12.5, height: 1.5)),
                    ),
                  ]),
                ),
              if (e.moduleId == 'agpeya') _agpeyaBar(e, secs, fg, showFab),
              if (secs.length > 1) _pager(secs, fg, showFab),
            ],
          ),
        ),
      ),
    );
  }
}

/// أقسام الصلاة كصفوف قابلة للفتح: رقم، عنوان، سهم بيلف. القسم المفتوح بيعرض النص بخط كبير.
class SectionAccordion extends StatefulWidget {
  final List<ContentSection> sections;
  final int initiallyOpen;
  final List<GlobalKey>? keys;
  final ValueChanged<int>? onOpenChanged;
  final bool emphasize;
  /// رقم الجزء اللي الصوت واقف فيه دلوقتي (من توقيتات الأجبية)، أو -1 لو مفيش توقيتات.
  final int playingIndex;

  /// رقم البلوك (فقرة) اللي الصوت واقف فيه دلوقتي على مستوى الساعة كلها،
  /// أو -1 لو مفيش توقيتات على مستوى الفقرات.
  final int activeBlock;

  /// الدوس على بلوك = نقل الصوت لبدايته.
  final ValueChanged<int>? onTapBlock;

  /// مفتاح البلوك المظلل — بيتحط على البلوك النشط بس، عشان نقدر نوديه نص الشاشة.
  final Key? activeBlockKey;

  /// لما المستخدم يفتح جزء: ننقل الصوت لبدايته لو التوقيتات موجودة.
  final ValueChanged<int>? onPick;

  /// النزول على جزء: الشاشة اللي فيها القايمة هي اللي بتعرف تتحكم في
  /// الـScrollController بتاعها، فبنسيب النزول ليها.
  final ValueChanged<int>? onReveal;

  /// المستخدم دوس على جزء بنفسه — مش عايزين الشاشة تنطّ لأول الجزء.
  final VoidCallback? onUserTouch;

  const SectionAccordion({super.key, required this.sections, this.initiallyOpen = 0, this.keys, this.onOpenChanged, this.emphasize = false, this.playingIndex = -1, this.onPick, this.activeBlock = -1, this.activeBlockKey, this.onTapBlock, this.onReveal, this.onUserTouch});

  @override
  State<SectionAccordion> createState() => SectionAccordionState();
}

bool _isDoxology(String p) {
  final s = p.trimLeft();
  if (s.startsWith('ذوكصاصى') || s.startsWith('تين أووأوشت') || s.startsWith('نسجد لك أيها المسيح مع')) return true;
  return s.startsWith('(') && (s.startsWith('(ذوكصابتري') || s.startsWith('( ذوكصابتري') || s.startsWith('(كي نين') || s.startsWith('( كي نين'));
}

List<Widget> _body(
  ContentSection sec,
  Color fg, {
  bool emphasize = false,
  int blockOffset = 0,
  int activeBlock = -1,
  Key? activeKey,
  ValueChanged<int>? onTapBlock,
}) {
  // حجم ونوع الخط من نفس إعدادات قارئ الكتاب، عشان الاختيار يفضل واحد في الاتنين.
  final fs = AppState.fontScale.value;
  final ff = AppState.verseFontFamily;
  final lines = <String>[...sec.paragraphs];
  final r = sec.scripture;
  if (r != null && Bible.validReference(r.book, r.chapter)) {
    final vs = Bible.books[r.book].chapters[r.chapter - 1];
    for (var v = r.from < 1 ? 1 : r.from; v <= r.to && v <= vs.length; v++) {
      lines.add('${arNum(v)}  ${AppState.stripTashkeel(vs[v - 1])}');
    }
  }
  if (lines.isEmpty) {
    return [Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('النص قيد التوثيق', style: TextStyle(color: fg.withValues(alpha: 0.5), fontSize: 14)))];
  }
  // البلوك = جملة: بتتظلل لوحدها مع الصوت، والدوس عليها بينقل الصوت
  // لبدايتها (زي الآية في قارئ الإنجيل). الفقرات اللي بعدها (آيات مرجع كتابي
  // أو نص قيد التوثيق) مش بلوكات متوقتة.
  final paras = sec.paragraphs.length;
  var j = -1;
  var block = blockOffset - 1;
  return [
    for (final p in lines) ...[
      () {
        final isPara = ++j < paras;
        if (!isPara) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              p,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: fg, fontSize: 19 * fs, height: 2, fontFamily: ff),
            ),
          );
        }
        final parts = agpeyaSentences(p);
        final first = block + 1;
        block += parts.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var k = 0; k < parts.length; k++) ...[
              KeyedSubtree(
                key: first + k == activeBlock ? activeKey : null,
                child: NxPressable(glass: true, borderRadius: BorderRadius.circular(10), 
                behavior: HitTestBehavior.opaque,
                onTap: onTapBlock == null ? null : () => onTapBlock(first + k),
                child: Container(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
                  decoration: glassStrip(BoxDecoration(
                    color: first + k == activeBlock
                        ? cyan.withValues(alpha: 0.14)
                        : null,
                    borderRadius: BorderRadius.circular(10),
                    border: Border(
                      right: BorderSide(
                        color: first + k == activeBlock
                            ? cyan
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  )),
                  child: Text(
                    parts[k],
                    textDirection: TextDirection.rtl,
                    style: emphasize && _isDoxology(parts[k])
                        ? TextStyle(
                            color: first + k == activeBlock
                                ? Colors.white
                                : cyan,
                            fontSize: 19 * fs,
                            height: 2,
                            fontWeight: FontWeight.w800,
                            fontFamily: ff,
                          )
                        : TextStyle(
                            color: first + k == activeBlock
                                ? Colors.white
                                : fg,
                            fontSize: 19 * fs,
                            height: 2,
                            fontFamily: ff,
                          ),
                  ),
                ),
              ),
              ),
            ],
          ],
        );
      }(),
    ],
    if (sec.repeat > 0) RepeatCounter(total: sec.repeat, step: 3, lines: sec.paragraphs),
  ];
}

/// عدّاد الرد الجماعي: مستطيل عريض بيعرض السطر اللي لازم يتقال دلوقتي والعدد المتبقي.
/// كل ضغطة = ٣ كيريي: بتنقص ٣ وبتنقل للسطر اللي بعده. الأسطر ١-٣ بتتكرر ٤ مرات (١٢ ضغطة)،
/// بعدها سطر الـ٣ كيريي (ضغطة ١٣)، وآخر سطر (كيريي مرتين) هو الباقي: النهاية.
class RepeatCounter extends StatefulWidget {
  final int total;
  final int step;
  final List<String> lines;
  const RepeatCounter({super.key, required this.total, this.step = 3, this.lines = const []});

  @override
  State<RepeatCounter> createState() => _RepeatCounterState();
}

class _RepeatCounterState extends State<RepeatCounter> {
  int taps = 0;

  int get _maxTaps => widget.total ~/ widget.step;
  int get left => widget.total - taps * widget.step;
  bool get done => taps >= _maxTaps;

  String get _line {
    final l = widget.lines;
    if (l.isEmpty) return '';
    if (l.length < 5) return l[taps % l.length];
    if (done) return l[4];
    if (taps < _maxTaps - 1) return l[taps % 3];
    return l[3];
  }

  @override
  Widget build(BuildContext context) {
    String ar(int n) => '$n';
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Column(children: [
        SizedBox(
          width: double.infinity,
          child: Material(
            color: done ? cyan.withValues(alpha: 0.3) : cyan,
            borderRadius: BorderRadius.circular(GlassTokens.buttonRadius),
            child: NxPressable(
              borderRadius: BorderRadius.circular(14),
              onTap: done ? null : () => setState(() => taps++),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(done ? 'النهاية' : 'قُل الآن', style: const TextStyle(color: deepNavy, fontSize: 13, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text('المتبقي ${ar(left)}', style: const TextStyle(color: deepNavy, fontSize: 15, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 8),
                  Text(_line.replaceAll('يا رب ارحم', 'يا\u00A0رب\u00A0ارحم'), style: const TextStyle(color: deepNavy, fontSize: 20, fontWeight: FontWeight.w700, height: 1.7)),
                  const SizedBox(height: 4),
                  Text(done ? 'خلصت ٤١' : 'اضغط بعد كل سطر (−٣)', style: TextStyle(color: deepNavy.withValues(alpha: 0.7), fontSize: 12.5)),
                ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class SectionAccordionState extends State<SectionAccordion> {
  late int open = widget.initiallyOpen;

  // نص الصلاة بيتبع نفس إعدادات الخط بتاعة القارئ، فأي تغيير يعيد الرسم.
  void _onFont() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    AppState.fontScale.addListener(_onFont);
    AppState.fontFamily.addListener(_onFont);
  }

  @override
  void dispose() {
    AppState.fontScale.removeListener(_onFont);
    AppState.fontFamily.removeListener(_onFont);
    super.dispose();
  }

  /// افتح الجزء i وانزل له على طول.
  Future<void> jumpTo(int i) async {
    setState(() => open = i);
    widget.onOpenChanged?.call(i);
    // القسم اللي قبله بيتقفل بحركة AnimatedSize، والقياس قبل ما الحركة تخلص
    // بيطلّع مكان غلط (بينزل ناقص فتظهر آخر جملة من القسم اللي قبله).
    await Future<void>.delayed(const Duration(milliseconds: 290));
    if (!mounted) return;
    final k = widget.keys != null && i < widget.keys!.length ? widget.keys![i].currentContext : null;
    if (k != null && k.mounted) {
      await Scrollable.ensureVisible(k,
          alignment: 0.0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  void _ensure(int i) {
    if (!mounted) return;
    if (widget.onReveal != null) {
      widget.onReveal!(i);
      return;
    }
    final k = widget.keys != null && i < widget.keys!.length ? widget.keys![i].currentContext : null;
    if (k != null) {
      Scrollable.ensureVisible(k,
          alignment: 0.0, duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
    }
  }

  /// أول بلوك (جملة) لكل جزء على مستوى الساعة كلها.
  List<int> get _offsets => AgpeyaSentenceBlocks.of(widget.sections).sectionOffsets;

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    final offs = _offsets;
    String ar(int n) => '$n';
    return Column(
      children: [
        for (var i = 0; i < widget.sections.length; i++) ...[
          NxPressable(ripple: true, 
            key: widget.keys != null && i < widget.keys!.length ? widget.keys![i] : null,
            onTap: () {
              // الضغط بيوقّف متابعة الصوت بس، ومابيعملش سكرول بنفسه.
              widget.onUserTouch?.call();
              setState(() => open = open == i ? -1 : i);
              widget.onOpenChanged?.call(open);
              if (open == i) widget.onPick?.call(i);
            },
            child: Stack(children: [
              // الجزء اللي الصوت واقف فيه: خلفية هادية + شريط سماوي على الحرف،
              // من غير أي زيادة في الحجم فالنص مابيتزحزحش.
              if (i == widget.playingIndex)
                PositionedDirectional(
                  start: 0,
                  top: 8,
                  bottom: 8,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: i == widget.playingIndex ? cyan.withValues(alpha: 0.09) : null,
                  borderRadius: BorderRadius.circular(10),
                  border: Border(
                      bottom: BorderSide(
                          color: Colors.white.withValues(alpha: open == i ? 0.0 : 0.12))),
                ),
                child: Row(children: [
                  SizedBox(width: 30, child: Text(ar(i + 1), style: const TextStyle(color: cyan, fontSize: 14, fontWeight: FontWeight.w700))),
                  Expanded(
                      child: Text(widget.sections[i].title,
                          style: TextStyle(
                              color: i == widget.playingIndex ? cyan : fg,
                              fontSize: 16.5,
                              fontWeight: (open == i || i == widget.playingIndex) ? FontWeight.w800 : FontWeight.w600))),
                  AnimatedRotation(turns: open == i ? 0.5 : 0, duration: const Duration(milliseconds: 180), child: const Icon(Icons.keyboard_arrow_down, color: cyan, size: 26)),
                ]),
              ),
            ]),
          ),
          if (open == i)
            AnimatedSize(duration: const Duration(milliseconds: 240), curve: Curves.easeOutCubic, child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(0, 4, 12, 8),
              decoration: BoxDecoration(
                color: i == widget.playingIndex ? cyan.withValues(alpha: 0.05) : null,
                border: const Border(right: BorderSide(color: cyan, width: 2.5)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _body(
                  widget.sections[i],
                  fg,
                  emphasize: widget.emphasize,
                  blockOffset: i < offs.length ? offs[i] : 0,
                  activeBlock: widget.activeBlock,
                  activeKey: widget.activeBlockKey,
                  onTapBlock: widget.onTapBlock,
                ),
              ),
            ),
            ),
        ],
      ],
    );
  }
}

/// زر عايم: بيفتح قايمة أجزاء الصلاة، واللمس بينزل للجزء على طول.
class _PartsFab extends StatelessWidget {
  final List<ContentSection> sections;
  final int current;
  final ValueChanged<int> onPick;
  const _PartsFab({required this.sections, required this.current, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'أجزاء الصلاة',
      child: V3ClaudeRound(
        Icons.format_list_bulleted,
        size: 56,
        on: true,
        onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: const Color(0xFF0B2247),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(GlassTokens.sheetRadius))),
        builder: (ctx) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.7),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const SizedBox(height: 8),
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2))),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Align(alignment: Alignment.centerRight, child: Text('أجزاء الصلاة', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800))),
              ),
              Flexible(
                child: ListView(shrinkWrap: true, children: [
                  for (var i = 0; i < sections.length; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: i == current ? cyan.withValues(alpha: 0.16) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border(right: BorderSide(color: i == current ? cyan : Colors.transparent, width: 3)),
                      ),
                      child: DecoratedBox(
                               decoration: const BoxDecoration(),
                               child: ClipRRect(
                                 borderRadius: BorderRadius.circular(16),
                                 child: GlassListTile(
                            dense: true,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            leading: Text(uiNum(i + 1), style: const TextStyle(color: cyan, fontWeight: FontWeight.w700)),
                            title: Text(sections[i].title, style: TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: i == current ? FontWeight.w800 : FontWeight.w500)),
                            onTap: () {
                              Navigator.pop(ctx);
                              onPick(i);
                            },
                          ),
                               ),
                             ),
                    ),
                  const Divider(color: Colors.white12),
                  DecoratedBox(
                    decoration: const BoxDecoration(),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: GlassListTile(
                        dense: true,
                        leading: const Icon(Icons.list, color: cyan, size: 20),
                        title: const Text('قايمة الساعات', style: TextStyle(color: Colors.white, fontSize: 15.5)),
                        onTap: () {
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
      ),
    );
  }
}

/// شريط أجزاء أفقي ثابت فوق النص: اللمس بينزل للجزء.
class _PartChips extends StatelessWidget {
  final List<ContentSection> sections;
  final int current;
  final ValueChanged<int> onPick;
  const _PartChips({required this.sections, required this.current, required this.onPick});

  @override
  Widget build(BuildContext context) {
    // تبويبات مسطّحة: نص وتحته خط للمختار، بدون كبسولات ولا إطارات.
    return Container(
      height: 44,
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF)))),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 20),
        itemBuilder: (_, i) {
          final on = i == current;
          return NxPressable(glass: true, selected: on, borderRadius: BorderRadius.circular(16), 
            onTap: () => onPick(i),
            behavior: HitTestBehavior.opaque,
            child: Container(
              alignment: Alignment.center,
              decoration: glassStrip(BoxDecoration(border: Border(bottom: BorderSide(color: on ? cyan : Colors.transparent, width: 2.5)))),
              child: Text(sections[i].title, style: TextStyle(color: on ? cyan : const Color(0xB8FFFFFF), fontSize: 14, fontWeight: on ? FontWeight.w800 : FontWeight.w600)),
            ),
          );
        },
      ),
    );
  }
}

/// هيدر الصلاة المسطّح: الاسم والعنوان الفرعي بس، بدون صورة ولا إطار زجاجي.
class FlatEntryHeader extends StatelessWidget {
  final ContentEntry entry;
  const FlatEntryHeader({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final full = _fullBanner[entry.id];
    if (full != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AspectRatio(
          aspectRatio: 985 / 400,
          // البانرات المصمّمة (hdr_*_full.jpg) مش موجودة في المستودع ولا في
          // البناء، فبدل ما الهيدر يطلع مربع فاضي بنرجع لهيدر النص.
          child: Image.asset(
            full,
            fit: BoxFit.fill,
            width: double.infinity,
            errorBuilder: (context, _, __) => _textHeader(context),
          ),
        ),
      );
    }
    return _textHeader(context);
  }

  /// هيدر النص: الاسم والعنوان الفرعي على سطح مسطّح (البديل لما مفيش بانر).
  Widget _textHeader(BuildContext context) {
    final img = entryHeaderImage(entry);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: FlatSurface(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
        child: SizedBox(
          width: double.infinity,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (img != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AspectRatio(aspectRatio: 1 / (debugHeaderRatio ?? 0.82), child: Image.asset(img, fit: BoxFit.cover, alignment: Alignment(0, debugHeaderAnchor ?? _headerAnchorY[entry.id] ?? -1.0), width: double.infinity)),
              ),
            Text(entry.title, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800)),
            if (entry.subtitle != null) ...[
              const SizedBox(height: 4),
              Text(entry.subtitle!, style: const TextStyle(color: Color(0xB8FFFFFF), fontSize: 13.5)),
            ],
          ]),
        ),
      ),
    );
  }
}


/// كارت على مادة زرار كلود (V3Claude.shell) — بديل NxGlassCard القديم.
/// نفس بارامترات النداء القديمة عشان الاستبدال يبقى آمن.
class _V3GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;

  /// مش مستخدمة — محفوظة عشان نداءات NxGlassCard القديمة (strength: 0.65) تفضل شغالة.
  final double strength;
  const _V3GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 18,
    this.onTap,
    this.strength = 1,
  });

  @override
  Widget build(BuildContext context) => V3Pressable(
        onTap: onTap,
        builder: (p) => V3GlassBox(
          padding: padding,
          decoration: V3Claude.shell(radius: radius, pressed: p),
          child: child,
        ),
      );
}

/// زرار أيقونة على نفس مادة كلود — بديل NxGlassIconButton القديم.
class _V3IconButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  const _V3IconButton({required this.icon, this.onPressed, this.tooltip});

  @override
  Widget build(BuildContext context) {
    final btn = V3Pressable(
      onTap: onPressed,
      builder: (p) => V3GlassBox(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: V3Claude.shell(radius: 12, pressed: p),
        child: icon,
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}

/// خلفية v3 الموحّدة (أرضية غامقة) بدل تدرّج Nx القديم.
class _V3Backdrop extends StatelessWidget {
  final Widget child;
  const _V3Backdrop({required this.child});
  @override
  Widget build(BuildContext context) => ColoredBox(color: V3.ground, child: child);
}

/// هيدر v3: رجوع على اليمين، العنوان جنبه، والأفعال على الشمال،
/// بمسافة 18dp من حرف الشاشة (ماركو ١٧ ديسمبر: العنوان كان لازق في الحرف).
class _V3TopBar extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  const _V3TopBar({required this.title, this.actions = const []});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
        child: Row(children: [
          V3IconBtn(Icons.chevron_left_rounded, onTap: () => Navigator.maybePop(context)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: V3.ui(16, FontWeight.w800, V3.ink)),
          ),
          ...actions,
        ]),
      );
}

/// القرّاء مرتبين بطول الاسم المعروض: الأقصر الأول (ماركو ١٧/١٢).
/// الترتيب من الاسم نفسه مش من الـid، والاسمين اللي بنفس الطول بيفضلوا
/// بترتيبهم الأصلي عشان مايتنقلوش مع كل رسم.
List<String> agpeyaReadersByLength() {
  final names = kAgpeyaReaderSlug.keys.toList();
  final order = <String, int>{for (var i = 0; i < names.length; i++) names[i]: i};
  names.sort((a, b) {
    final byLen = a.length.compareTo(b.length);
    if (byLen != 0) return byLen;
    return (order[a] ?? 0).compareTo(order[b] ?? 0);
  });
  return names;
}

void showAgpeyaReaderSheet(BuildContext context, {VoidCallback? onChanged}) {
  final p = AgpeyaPlayer.instance;
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (ctx) => ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(GlassTokens.sheetRadius)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: GlassTokens.backdropBlur, sigmaY: GlassTokens.backdropBlur),
        child: Container(
          decoration: BoxDecoration(
            // زجاج شفاف (ماركو ٢٢/١٢): الخلفية بتبان وبتتبلر من ورا الشيت.
            color: const Color(0xFF07080A).withValues(alpha: 0.42),
            border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.18))),
          ),
          child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('اسمع الصلاة بصوت',
                  style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('التبديل بيحافظ على نفس الصلاة ونفس الموضع اللي واقف فيه.',
                  style: TextStyle(color: Colors.white60, fontSize: 12)),
              const SizedBox(height: 8),
              // شبكة قراء ٣ في السطر، الصورة فوق والاسم تحتها (ماركو ٢٢/١٢).
              // الاسم الأقصر الأول والأطول الأخير (ماركو ١٧/١٢)، والاسمين
              // اللي بنفس الطول بيفضلوا بترتيبهم الأصلي.
              V3ReaderGrid(
                // ترتيب ماركو الثابت (٢٢/١٢)، ٣ في السطر × صفين.
                names: const [
                  'بولس ملاك',
                  'برسوم القمص إسحق',
                  'ساتر ميخائيل',
                  'عادل ماهر',
                  'جرجس فلتاؤس',
                  'فريق الشهيد العظيم أبو فام',
                ],
                selected: p.readerName,
                avatarSize: 52,
                tileHeight: 104,
                perRow: 3,
                card: true,
                onPick: (name) async {
                  Navigator.pop(ctx);
                  await p.switchReader(name);
                  onChanged?.call();
                },
              ),
            ],
          ),
          ),
        ),
      ),
      ),
    ),
  );
}
