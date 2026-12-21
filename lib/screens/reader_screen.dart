import 'dart:async';
import 'dart:convert';
import 'package:video_player/video_player.dart';
import 'dart:ui' show ImageFilter;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';
import 'package:flutter/rendering.dart' show ScrollDirection, RenderProxyBox;
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../audio.dart';
import '../bible.dart';
import '../commentary.dart';
import '../glass.dart';
import '../newui/tokens.dart' show Nx;
import 'nx_port_button.dart';
import 'settings_screen.dart';
import '../offline.dart';
import '../media_bridge.dart';
import '../agpeya_player.dart';
import 'bible_screen.dart';
import '../highlights.dart';
import 'search_screen.dart';
import '../reading_plan.dart' show arNum, uiNum;
import '../tracks.dart';
import '../verse_card.dart';
import '../widgets.dart';
import '../widgets/bg_picker.dart';
import '../newui/widgets.dart' show NxGlassIconButton, NxGlassCard;
import '../newui/widgets.dart' show NxPressable;
import '../liquid_glass.dart' show RefGlass;
import '../book_abbr.dart';
import '../newui/v3/v3.dart';

/// للرندر بس: يفرض مجموعة قراء متاحين.
Set<String>? debugReaderAvailable;

class ReaderScreen extends StatefulWidget {
  final int bookIndex;
  final int chapter;
  final Track? track;

  /// اسم القارئ اللي الإصحاح ده مش متسجل بصوته (لما تيجي من قايمة إصحاحات
  /// لقارئ معيّن). بيفتح النص للقراءة وبيقول للمستخدم يسمع بصوت تاني.
  final String? missingAudioReader;

  /// لرندر المعاينة بس: يظهر التظليل على آية ومجموعة كلمات معيّنة.
  final int previewVerse;
  final int previewGroup;

  /// معاينة/اختبار: يبدأ مفصول عن الصوت (زرار الرجوع ظاهر).
  final bool previewDetached;
  final double previewShare;

  /// آية يفتح عندها (من موضع القراءة المحفوظ)، 0 = من البداية.
  final int startVerse;

  /// عند تبديل القارئ: كمّل من نفس الآية، وشغّل لو كان شغّال.
  final int resumeVerse;
  final bool autoPlay;

  const ReaderScreen({
    super.key,
    required this.bookIndex,
    required this.chapter,
    this.track,
    this.missingAudioReader,
    this.previewVerse = -1,
    this.previewGroup = 0,
    this.previewDetached = false,
    this.previewShare = 0,
    this.startVerse = 0,
    this.resumeVerse = -1,
    this.autoPlay = false,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scroll = ScrollController();
  PageController? _paraCtl;
  int _paraPage = 0;
  final Map<int, GlobalKey> _keys = {};
  ReaderAudio? _audio;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<void>? _stateSub;
  StreamSubscription<void>? _completeSub;
  Duration _pos = Duration.zero;
  int _lastMediaPush = 0;
  Duration _dur = Duration.zero;

  /// المدة اللي بنحسب بيها: مدة المشغّل لو معروفة، وإلا المدة من جدول
  /// assets/durations.json (الصوت المستضاف: السيرفر مابيدعمش Range فبيرجّع صفر).
  Duration get _effDur => Duration(
    milliseconds: AppState.effectiveMs(_dur.inMilliseconds, widget.track?.id),
  );
  bool _playing = false;
  double _speed = 1.0;
  Timer? _sleepTimer;
  DateTime? _sleepEnd;
  int _activeVerse = -1;
  int _activeGroup = 0;

  /// الفقرة النشِطة لما الإصحاح تقديري (مفيش توقيتات حقيقية).
  int _activePara = -1;
  final Set<int> _sel = {};
  bool _collapsed = false;
  bool get _selecting => _sel.isNotEmpty;

  bool _en = false;
  List<String>? get _enVerses =>
      Bible.englishChapter(widget.bookIndex, widget.chapter);
  List<String> get _verses => (_en && _enVerses != null)
      ? _enVerses!
      : Bible.books[widget.bookIndex].chapters[widget.chapter - 1];
  List<int>? get _realStarts {
    final key = widget.track?.syncKey;
    if (key == null) return null;
    final r = AppState.timings[key];
    // -1 في التوقيتات معناها آية من غير توقيت: بنسيب المزامنة للتقدير
    // بدل ما نعمل seek لوقت سالب أو نعلّم آية غلط.
    if (r == null || r.any((v) => v < 0)) return null;
    return r;
  }

  /// بداية كل آية: التوقيتات الحقيقية لو موجودة، وإلا تقدير بنسبة طول نص الآية
  /// على مدة الملف (تقريبي، بيخلّي النص يمشي مع الصوت في أي إصحاح).
  List<int>? _estCache;
  int _estKey = 0;
  bool get _syncApprox =>
      widget.track != null && _realStarts == null && _effDur.inMilliseconds > 0;
  List<int>? get _starts {
    final real = _realStarts;
    if (real != null) return real;
    final durMs = _effDur.inMilliseconds;
    if (widget.track == null || durMs == 0) return null;
    final key = durMs * 3 + (_en ? 1 : 0);
    if (_estCache != null && _estKey == key) return _estCache;
    final v = _verses;
    final lens = v.map((t) => t.length + 8).toList();
    final total = lens.fold<int>(0, (a, b) => a + b);
    final out = <int>[];
    var acc = 0;
    for (final l in lens) {
      out.add((acc * durMs / total).round());
      acc += l;
    }
    _estKey = key;
    return _estCache = out;
  }

  /// الليستة بتتبع الصوت لحد ما المستخدم يسحب بإيده؛ وقتها يظهر زرار الرجوع للآية الحالية.
  bool _following = true;

  /// آخر مرة المستخدم سحب بإيده. المتابعة بتقف ٣ ثواني بعدها وبعدين ترجع
  /// لوحدها (ماركو، ١٣ ديسمبر).
  DateTime? _userScrolledAt;
  static const Duration _followPause = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    _en = AppState.prefs.getBool('bible_lang_en') ?? false;
    AppState.savePosition(Bible.books[widget.bookIndex].name, widget.chapter);
    AppState.markRead(widget.bookIndex, widget.chapter);
    AppState.recordChapterOpen(widget.bookIndex, widget.chapter);
    Highlights.load();
    _collapsed = AppState.prefs.getBool('player_collapsed') ?? false;
    if (widget.previewVerse >= 0) {
      _activeVerse = widget.previewVerse;
      _activeGroup = widget.previewGroup;
      if (widget.previewDetached) {
        _following = false;
        _playing = true;
      }
    }
    if (widget.track != null) _initAudio();
    if (widget.startVerse > 1 && widget.startVerse <= _verses.length) {
      // الآية اللي فتحنا عندها بتتعلّم من أول لحظة (زي ما بيعمل الصوت وهو شغال)،
      // مش بس بنسكرول لها.
      _activeVerse = widget.startVerse - 1;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        // العناصر خارج الشاشة لسه ما اتبنتش: نقرّب بنسبة ثم نضبط.
        if (!_scroll.hasClients) return;
        final frac = (widget.startVerse - 1) / _verses.length;
        _scroll.jumpTo(
          (_scroll.position.maxScrollExtent * frac).clamp(
            0,
            _scroll.position.maxScrollExtent,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 60));
        if (mounted) _scrollTo(widget.startVerse - 1);
      });
    }
  }

  /// أول آية ظاهرة أعلى الشاشة دلوقتي.
  int _firstVisibleVerse() {
    if (!_scroll.hasClients) return 0;
    final vp = _scroll.position.context.storageContext.findRenderObject();
    if (vp is! RenderBox) return 0;
    final top = vp.localToGlobal(Offset.zero).dy;
    final ids = _keys.keys.toList()..sort();
    for (final i in ids) {
      final ro = _keys[i]!.currentContext?.findRenderObject();
      if (ro is RenderBox && ro.attached) {
        final y = ro.localToGlobal(Offset.zero).dy;
        if (y + ro.size.height / 2 >= top) return i;
      }
    }
    return 0;
  }

  /// الصوت الحالي بيتشغّل من ملف محلي (محمّل أوفلاين) ولا ستريم؟
  /// التنقل جوه الملف على السيرفرات اللي عندنا مستحيل لأنها مابتسمحش بـRange.
  bool _localSource = false;

  Future<void> _initAudio() async {
    final a = ReaderAudio();
    _audio = a;
    final src = widget.track!.audio;
    _localSource =
        !src.startsWith('http') || await OfflineStore.existing(src) != null;
    // الاشتراك قبل التحميل: الحدث بيطلع وقت setSource، ولو اتسجّل بعده بيفوت والمدة تفضل صفر
    a.player.onDurationChanged.listen((d) {
      if (mounted && d.inMilliseconds > 0) setState(() => _dur = d);
    });
    await a.load(widget.track!.audio);
    final d0 = await a.player.getDuration();
    if (mounted && d0 != null && d0.inMilliseconds > 0)
      setState(() => _dur = d0);
    _posSub = a.player.onPositionChanged.listen(_onPos);
    _completeSub = a.player.onPlayerComplete.listen((_) => _advanceChapter());
    _stateSub = a.player.onPlayerStateChanged.listen((s) {
      final on = s == PlayerState.playing;
      // الصوت الخلفي يشتغل مع القراءة ويقف معاها
      if (on) {
        final id = AppState.ambientId.value;
        if (id != 'none') AmbientEngine.instance.play(id);
      } else {
        AmbientEngine.instance.pause();
      }
      if (mounted) setState(() => _playing = on);
      if (on && !MediaBridge.started) {
        // أول تشغيل حقيقي: start بالغلاف عشان صورة الغلاف ترجع في الإشعار
        _headerArt().then(
          (art) => MediaBridge.start(
            title: _mediaTitle,
            subtitle: widget.track?.subtitle ?? '',
            playing: true,
            position: _pos.inMilliseconds,
            duration: _dur.inMilliseconds,
            art: art,
          ),
        );
      } else {
        MediaBridge.update(
          title: _mediaTitle,
          subtitle: widget.track?.subtitle ?? '',
          playing: on,
          position: _pos.inMilliseconds,
          duration: _dur.inMilliseconds,
        );
      }
    });
    final st = _starts;
    if (widget.resumeVerse >= 0 &&
        st != null &&
        widget.resumeVerse < st.length) {
      await a.seek(Duration(milliseconds: st[widget.resumeVerse]));
    } else if (widget.resumeVerse < 0 &&
        widget.startVerse > 1 &&
        st != null &&
        widget.startVerse - 1 < st.length) {
      // متابعة القراءة: الصوت يقف عند أول الآية المحفوظة (من غير تشغيل) فيتطابق مع النص
      await a.seek(Duration(milliseconds: st[widget.startVerse - 1]));
    }
    if (widget.autoPlay) {
      await AgpeyaPlayer.instance.stopForOther();
      await a.play();
    }
    MediaBridge.onCommand = _onMediaCommand;
    // خدمة الميديا بتتبدأ لحظة التشغيل الفعلي، مش مع فتح شاشة القارئ.
    if (a.player.state == PlayerState.playing) {
      MediaBridge.start(
        title: _mediaTitle,
        subtitle: widget.track!.subtitle,
        playing: true,
        position: 0,
        duration: _dur.inMilliseconds,
        art: await _headerArt(),
      );
    }
    if (mounted) setState(() {});
  }

  /// قراء متاحين لنفس السفر والإصحاح (بالترتيب المعروض في الاختيار).
  static final _pickerReaders = <(String, String?)>[
    ('برسوم القمص إسحق', 'assets/img/reader_barsoum.jpg'),
    ('د. عادل نصحي', 'assets/img/nasshi.jpg'),
    (kReaderOnav, 'assets/img/reader_onav.jpg'),
    ('الكتاب المقدس الدرامي', 'assets/img/reader_drama.png'),
  ];

  /// للرندر بس: يفرض مجموعة قراء متاحين.

  Track? _trackFor(String reader) {
    if (debugReaderAvailable != null) {
      return debugReaderAvailable!.contains(reader) ? tracks.first : null;
    }
    final name = Bible.books[widget.bookIndex].name;
    for (final x in tracks) {
      if (trackIsBook(x, widget.bookIndex, name) &&
          x.chapter == widget.chapter &&
          x.subtitle == reader)
        return x;
    }
    return null;
  }

  /// الصوت خلّص الإصحاح للآخر: ندخل على الإصحاح اللي بعده بنفس القارئ
  /// ونكمّل تشغيل لوحدها. لو مفيش تسجيل للإصحاح اللي بعده بنفس الصوت
  /// (أو دي آخر إصحاحات السفر المتاحة) يقف عادي من غير ما نفبرك حاجة.
  void _advanceChapter() {
    final t = widget.track;
    if (t == null || !mounted) return;
    final nt = nextChapterTrack(widget.bookIndex, widget.chapter, t.subtitle);
    if (nt == null) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          bookIndex: widget.bookIndex,
          chapter: widget.chapter + 1,
          track: nt,
          autoPlay: true,
        ),
      ),
    );
  }

  void _switchReader(Track t) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          bookIndex: widget.bookIndex,
          chapter: widget.chapter,
          track: t,
          resumeVerse: widget.track == null
              ? -1
              : (_activeVerse < 0 ? 0 : _activeVerse),
          autoPlay: widget.track == null ? true : _playing,
        ),
      ),
    );
  }

  void _showReaderPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      isScrollControlled: true,
      builder: (ctx) => GlassFrozen(child: GlassSheet(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'اسمع بصوت تاني',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                const SizedBox(height: 4),
                SizedBox(
                  width: double.infinity,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Wrap(
                      alignment: WrapAlignment.start,
                      spacing: 4,
                      runSpacing: 16,
                      children: [
                        for (final r in _pickerReaders)
                          _readerCell(ctx, r.$1, r.$2),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      )),
    );
  }

  Widget _readerCell(BuildContext ctx, String name, String? img) {
    final t = _trackFor(name);
    final ok = t != null;
    final cur = widget.track?.subtitle == name;
    return SizedBox(
      width: 80,
      child: Opacity(
        opacity: ok ? 1 : 0.4,
        child: NxPressable(
          behavior: HitTestBehavior.opaque,
          onTap: !ok
              ? null
              : () {
                  Navigator.pop(ctx);
                  if (!cur) _switchReader(t);
                },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF0B2247), Color(0xFF071B3B)],
                      ),
                      // صورة الدراما فيها الإطار الغامق جاهز: من غير إطار إضافي.
                      border: img != null && img.endsWith('.png')
                          ? (cur ? Border.all(color: cyan, width: 3) : null)
                          : Border.all(
                              color: cur ? cyan : const Color(0xFF20C7E8),
                              width: cur ? 3 : 2,
                            ),
                      image: img != null
                          ? DecorationImage(
                              image: AssetImage(img),
                              fit: BoxFit.cover,
                              onError: (_, __) {},
                            )
                          : null,
                    ),
                    child: img == null
                        ? const Icon(
                            Icons.person_rounded,
                            color: Color(0xFF20C7E8),
                            size: 34,
                          )
                        : null,
                  ),
                  if (!ok)
                    const Positioned(
                      right: -2,
                      bottom: -2,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: Color(0xFF071B3B),
                        child: Icon(
                          Icons.lock_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  if (cur)
                    const Positioned(
                      right: -2,
                      bottom: -2,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: cyan,
                        child: Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Color(0xFF04122A),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 3,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: cur ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _durAsked = false;

  void _onPos(Duration p) {
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (nowMs - _lastMediaPush > 950) {
      _lastMediaPush = nowMs;
      MediaBridge.update(
        title: _mediaTitle,
        subtitle: widget.track?.subtitle ?? '',
        playing: _playing,
        position: p.inMilliseconds,
        duration: _dur.inMilliseconds,
      );
    }
    if (_dur.inMilliseconds == 0 && !_durAsked && _audio != null) {
      _durAsked = true;
      _audio!.player.getDuration().then((d) {
        _durAsked = false;
        if (mounted && d != null && d.inMilliseconds > 0)
          setState(() => _dur = d);
      });
    }
    final starts = _starts;
    var verse = -1;
    var group = 0;
    if (starts != null && starts.isNotEmpty) {
      final ms = p.inMilliseconds;
      for (var i = 0; i < starts.length; i++) {
        if (ms >= starts[i]) {
          verse = i;
        } else {
          break;
        }
      }
      if (verse >= 0) {
        final start = starts[verse];
        final end = verse + 1 < starts.length
            ? starts[verse + 1]
            : (start + 12000);
        final span = (end - start).clamp(1, 1 << 30);
        final f = ((ms - start) / span).clamp(0.0, 0.999);
        final words = _verses[verse].split(' ').length;
        final groups = ((words + 3) ~/ 4).clamp(1, 999);
        group = (f * groups).floor();
      }
    }
    // إصحاح تقديري: التحديد على الفقرة مش على الآية (خطأ التقدير بيتحمل جوه فقرة).
    final para = (_syncApprox && verse >= 0) ? _paraIndexFor(verse) : -1;
    if (verse != _activeVerse || group != _activeGroup || para != _activePara) {
      final changedVerse = verse != _activeVerse;
      setState(() {
        _activeVerse = verse;
        _activeGroup = _syncApprox ? -1 : group;
        _activePara = para;
        _pos = p;
      });
      if (!_following && verse >= 0) {
        // وقفة ٣ ثواني بعد سحب المستخدم، وبعدها المتابعة ترجع لوحدها.
        final at = _userScrolledAt;
        if (at != null && DateTime.now().difference(at) >= _followPause) {
          setState(() {
            _following = true;
            _userScrolledAt = null;
          });
        }
      }
      if (changedVerse && verse >= 0 && _following) _scrollTo(verse);
      if (changedVerse && verse >= 0 && !_following) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _verseVisible(verse))
            setState(() => _following = true);
        });
      }
    } else {
      setState(() => _pos = p);
    }
  }

  /// الآية ظاهرة فعلا في نافذة القايمة؟ (آية ما اتبنتش = مش ظاهرة)
  bool _verseVisible(int verse) {
    final ctx = _keys[verse]?.currentContext;
    if (ctx == null || !ctx.mounted) return false;
    final rb = ctx.findRenderObject();
    final vp = Scrollable.maybeOf(ctx)?.context.findRenderObject();
    if (rb is! RenderBox || vp is! RenderBox || !rb.attached || !vp.attached)
      return false;
    final top = rb.localToGlobal(Offset.zero, ancestor: vp).dy;
    return top + rb.size.height > 0 && top < vp.size.height;
  }

  void _scrollTo(int verse) {
    if (AppState.paraMode.value) {
      final p = _paraIndexFor(verse);
      final ctl = _paraCtl;
      if (ctl != null && ctl.hasClients && p != _paraPage) {
        ctl.animateToPage(
          p,
          duration: motion(context, 300),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      var ctx = _keys[verse]?.currentContext;
      if (ctx == null && _scroll.hasClients && _verses.isNotEmpty) {
        // الآية بعيدة وما اتبنتش لسه: نقرّب بالنسبة (بحركة مش قفزة) ثم نضبط.
        final frac = verse / _verses.length;
        final target = (_scroll.position.maxScrollExtent * frac)
            .clamp(0.0, _scroll.position.maxScrollExtent);
        _scroll.animateTo(target,
            duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        ctx = _keys[verse]?.currentContext;
      }
      if (ctx != null && ctx.mounted) {
        // الآية في نص الشاشة، وبحركة ناعمة (ماركو، ١٣ ديسمبر).
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.5,
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// تقسيم الأصحاح لفقرات: نجمّع الآيات لحد ٧٠ كلمة أو ٥ آيات في الفقرة.
  List<List<int>> get _paragraphs {
    final paras = <List<int>>[];
    var cur = <int>[];
    var words = 0;
    for (var i = 0; i < _verses.length; i++) {
      cur.add(i);
      words += _verses[i].split(' ').length;
      if (words >= 70 || cur.length >= 5) {
        paras.add(cur);
        cur = <int>[];
        words = 0;
      }
    }
    if (cur.isNotEmpty) {
      if (paras.isNotEmpty && paras.last.length < 5) {
        paras.last.addAll(cur);
      } else {
        paras.add(cur);
      }
    }
    return paras;
  }

  int _paraIndexFor(int verse) {
    final paras = _paragraphs;
    for (var p = 0; p < paras.length; p++) {
      if (paras[p].contains(verse)) return p;
    }
    return 0;
  }

  Widget _verseItem(int i, Color fg, BgTheme bg, double size) {
    final key = _keys.putIfAbsent(i, () => GlobalKey());
    final isActive = !_syncApprox && i == _activeVerse;
    final inPara = _inActivePara(i);
    // صف الآية: نفس الضغط/التحديد/السيك، بتفاعل زجاجي «quiet» (من غير شكل
    // وقت الراحة، فمظهر القراءة ما بيتغيّرش).
    return GlassSurface(
      overlay: true,
      quiet: true,
      inset: false,
      expand: true,
      semanticButton: false,
      em: 14,
      radius: 12,
      onTap: _selecting
          ? () =>
                setState(() => _sel.contains(i) ? _sel.remove(i) : _sel.add(i))
          : (widget.track != null ? () => _seekToVerse(i) : null),
      onLongPress: () =>
          setState(() => _sel.contains(i) ? _sel.remove(i) : _sel.add(i)),
      child: AnimatedContainer(
        key: key,
        duration: motion(context, 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: _verseDecoration(i),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          textDirection: _en ? TextDirection.ltr : TextDirection.rtl,
          children: [
            SizedBox(
              width: 34,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _en ? '${i + 1}' : arNum(i + 1),
                  style: TextStyle(
                    color: (isActive || inPara)
                        ? cyan
                        : cyan.withValues(alpha: 0.6),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(children: _spans(i, size, fg, bg, isActive)),
                textAlign: _en ? TextAlign.left : TextAlign.right,
                textDirection: _en ? TextDirection.ltr : TextDirection.rtl,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// عرض فقرة فقرة: فقرة واحدة في المرة، بالسحب يمين وشمال، مع عداد الفقرات.
  Widget _paraView(Color fg, BgTheme bg, double size, double vh) {
    final paras = _paragraphs;
    final total = paras.length;
    if (_paraCtl == null) {
      final start = widget.startVerse > 1
          ? widget.startVerse - 1
          : _firstVisibleVerse();
      _paraCtl = PageController(initialPage: _paraIndexFor(start));
      _paraPage = _paraIndexFor(start);
    }
    if (_paraPage >= total) _paraPage = total - 1;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: Text(
            'فقرة ${uiNum(_paraPage + 1)} من ${uiNum(total)}',
            style: TextStyle(
              color: fg.withValues(alpha: 0.55),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _paraCtl,
            itemCount: total,
            onPageChanged: (p) => setState(() => _paraPage = p),
            itemBuilder: (context, pi) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                child: Column(
                  children: [
                    for (final i in paras[pi]) _verseItem(i, fg, bg, size),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _paraCtl?.dispose();
    _posSub?.cancel();
    _completeSub?.cancel();
    _sleepTimer?.cancel();
    _hintTimer?.cancel();
    _stateSub?.cancel();
    _audio?.player.pause();
    MediaBridge.onCommand = null;
    MediaBridge.stop();
    AmbientEngine.instance.stop();
    _audio?.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// صورة هيدر السفر (base64 webp) عشان تظهر artwork في الإشعار وشاشة القفل.
  Future<String?> _headerArt() async {
    final p = bookHeaderAsset(Bible.books[widget.bookIndex].name);
    if (p == null) return null;
    try {
      final d = await rootBundle.load(p);
      return base64Encode(d.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }

  /// عنوان الميديا: اسم السفر + رقم الإصحاح.
  String get _mediaTitle =>
      '${bookLabel(Bible.books[widget.bookIndex].name)} ${widget.chapter}';

  /// أوامر أزرار شاشة القفل / الكنترول سنتر.
  Future<void> _onMediaCommand(String cmd) async {
    final a = _audio;
    if (a == null) return;
    if (cmd == 'play') {
      await a.play();
    } else if (cmd == 'pause') {
      await a.pause();
    } else if (cmd == 'next') {
      _advanceChapter();
    } else if (cmd == 'prev') {
      _prevChapter();
    } else if (cmd.startsWith('seek:')) {
      final ms = int.tryParse(cmd.substring(5));
      if (ms != null) await a.seek(Duration(milliseconds: ms));
    }
  }

  /// الإصحاح اللي قبله بنفس القارئ لو له تسجيل.
  void _prevChapter() {
    final t = widget.track;
    if (t == null || !mounted) return;
    final name = Bible.books[widget.bookIndex].name;
    Track? pt;
    for (final x in tracks) {
      if (trackIsBook(x, widget.bookIndex, name) &&
          x.chapter == widget.chapter - 1 &&
          x.subtitle == t.subtitle)
        pt = x;
    }
    if (pt == null) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          bookIndex: widget.bookIndex,
          chapter: widget.chapter - 1,
          track: pt,
          autoPlay: true,
        ),
      ),
    );
  }

  Future<void> _toggle() async {
    final a = _audio;
    if (a == null) return;
    if (_playing) {
      await a.pause();
    } else {
      // مصدر صوت واحد: صوت الأجبية يقف قبل ما الإنجيل يبدأ.
      await AgpeyaPlayer.instance.stopForOther();
      await a.play();
    }
  }

  /// رسالة قصيرة تحت. مش بنعرض نفس الرسالة مرتين ورا بعض.
  String? _lastHint;
  String? _hintText;
  Timer? _hintTimer;
  void _hint(String msg) {
    if (!mounted || _lastHint == msg) return;
    _lastHint = msg;
    _hintTimer?.cancel();
    setState(() => _hintText = msg);
    _hintTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _hintText = null);
    });
  }

  /// إعادة تشغيل المشغل من الملف المحلي على نفس الموضع. بتتنادى بعد ما
  /// المستخدم ينزّل الإصحاح بإيده: المشغل اللي شغال لسه على الرابط، والتنقل
  /// جوه ملف متبث مش ممكن، فبعد التنزيل ننقل على الملف المحلي.
  Future<void> _reloadFromLocal() async {
    if (!mounted) return;
    final pos = _pos;
    final wasPlaying = _playing;
    _posSub?.cancel();
    _completeSub?.cancel();
    _stateSub?.cancel();
    _posSub = null;
    _completeSub = null;
    _stateSub = null;
    try {
      await _audio?.player.pause();
      await _audio?.dispose();
    } catch (_) {}
    _audio = null;
    _dur = Duration.zero;
    await _initAudio();
    if (!mounted) return;
    if (pos > Duration.zero) {
      try {
        await _audio?.seek(pos);
      } catch (_) {}
    }
    if (wasPlaying) {
      try {
        await _audio?.play();
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  /// شريط رسالة قصير فوق المحتوى (مش فوق صف الأدوات): خلفية معتمة تمامًا
  /// عشان مايبانش حاجة من وراه.
  Widget _hintBanner() => IgnorePointer(
    child: Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B2247),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x5520C7E8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0xCC000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        _hintText ?? '',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 13,
          color: Colors.white,
          height: 1.4,
        ),
      ),
    ),
  );

  Future<void> _seekToVerse(int verse) async {
    // ستريم من غير تحميل: التنقل مستحيل على السيرفرات دي (مفيش Range)،
    // فبنقول للمستخدم السبب بدل ما الزرار يبان ميت.
    if (!_localSource) {
      _hint('التنقل بيشتغل بعد التحميل');
      return;
    }
    final starts = _starts;
    if (starts == null || verse >= starts.length) return;
    // تقدير مش توقيتات حقيقية: بنقولها صريحة بدل ما نبيع التقدير كإنه مزامنة.
    if (_realStarts == null) {
      _hint('التنقل تقريبي في الإصحاح ده — مفيش توقيتات مسجّلة');
    }
    _following = true;
    await _audio?.seek(Duration(milliseconds: starts[verse]));
    if (!_playing) await _audio?.play();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// الفصل المجاور: (سفر، إصحاح) أو null لو ده أول/آخر الكتاب.
  ({int book, int chapter})? _neighbor(int delta) {
    final c = widget.chapter + delta;
    final book = Bible.books[widget.bookIndex];
    if (c >= 1 && c <= book.chapters.length)
      return (book: widget.bookIndex, chapter: c);
    final b = widget.bookIndex + delta;
    if (b < 0 || b >= Bible.books.length) return null;
    return (book: b, chapter: delta > 0 ? 1 : Bible.books[b].chapters.length);
  }

  void _openChapter(({int book, int chapter}) t) {
    Track? tr;
    final cur = widget.track;
    if (cur != null) {
      final name = Bible.books[t.book].name;
      for (final x in tracks) {
        if (trackIsBook(x, t.book, name) &&
            x.chapter == t.chapter &&
            x.subtitle == cur.subtitle)
          tr = x;
      }
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ReaderScreen(bookIndex: t.book, chapter: t.chapter, track: tr),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppState.bgId,
      builder: (context, id, _) {
        final bg = AppState.bgById(id);
        final fg = textOn(bg);
        final book = Bible.books[widget.bookIndex];
        final ref = '${book.name}:${widget.chapter}';
        final marked = AppState.isBookmarked(ref);
        return Scaffold(
          body: BgBackdrop(
            bg: bg,
            glow: true,
            child: SafeArea(
              child: Stack(
                children: [
                  Column(
                  children: [
                    // السبيك: Gutters 18dp.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: appScreenGutter),
                      child: TopBar(
                      title: '${bookLabel(book.name)} ${widget.chapter}',
                      color: fg,
                      actions: [
                        if (_enVerses != null)
                          NxGlassIconButton(
                            icon: Text(
                              _en ? 'ع' : 'EN',
                              style: TextStyle(
                                color: accentNow(),
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            tooltip: _en ? 'العربية' : 'English (KJV)',
                            onPressed: () => setState(() {
                              _en = !_en;
                              AppState.prefs.setBool('bible_lang_en', _en);
                            }),
                          ),
                        NxGlassIconButton(
                          icon: Icon(
                            marked ? Icons.bookmark : Icons.bookmark_border,
                            color: accentNow(),
                            size: 22,
                          ),
                          onPressed: () {
                            setState(() => AppState.toggleBookmark(ref));
                          },
                        ),
                        NxGlassIconButton(
                          key: _toolsBtnKey,
                          icon: Icon(Icons.apps_rounded, color: fg, size: 22),
                          onPressed: _showToolsSheet,
                        ),
                        NxGlassIconButton(
                          icon: Icon(Icons.text_fields, color: fg, size: 22),
                          onPressed: _showFontSheet,
                        ),
                        NxGlassIconButton(
                          icon: Icon(Icons.tune, color: fg, size: 22),
                          onPressed: _showThemeSheet,
                        ),
                      ],
                    ),
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          // جاب أمان ثابت: مساحة النص بتنتهي فوق شريط الأزرار العايم،
                          // فمفيش آية بتترسم تحته مهما نزلت بالسكرول (قاعدة ماركو).
                          Padding(
                            padding: EdgeInsets.only(bottom: _playerPad),
                            child: AnimatedBuilder(
                              animation: Listenable.merge([
                                AppState.fontScale,
                                AppState.tashkeel,
                                Highlights.map,
                                AppState.focusMode,
                                AppState.paraMode,
                                AppState.fontWeightStep,
                                AppState.fontFamily,
                              ]),
                              builder: (context, _) {
                                final scale = AppState.fontScale.value;
                                final size = 21.0 * scale;
                                final focus = AppState.focusMode.value;
                                return LayoutBuilder(
                                  builder: (context, box) {
                                    final vh = box.maxHeight;
                                    if (AppState.paraMode.value)
                                      return _paraView(fg, bg, size, vh);
                                    final list = ListView.builder(
                                      controller: _scroll,
                                      padding: focus
                                          ? EdgeInsets.fromLTRB(
                                              appScreenGutter,
                                              vh * 0.4,
                                              appScreenGutter,
                                              vh * 0.4,
                                            )
                                          : EdgeInsets.fromLTRB(
                                              appScreenGutter,
                                              12,
                                              appScreenGutter,
                                              // مسافة تحت المحتوى قد نص الشاشة عشان
                                              // آخر آية تقدر تطلع تقف في النص
                                              // (ماركو، 12 ديسمبر).
                                              16 + vh * 0.5,
                                            ),
                                      itemCount: _verses.length,
                                      itemBuilder: (context, i) {
                                        return _verseItem(i, fg, bg, size);
                                      },
                                    );
                                    final watched = NotificationListener<ScrollNotification>(
                                      onNotification: (n) {
                                        // شريط "الصوت عند الآية" مربوط بالموضع الفعلي: بيظهر لما الآية اللي بتتقرأ تبقى برّه الشاشة بعد سحب المستخدم،
                                        // ويختفي أول ما تبقى ظاهرة تاني (بسحب أو بالرجوع التلقائي).
                                        if (_playing && _activeVerse >= 0) {
                                          final userDriven =
                                              (n is ScrollUpdateNotification &&
                                                  n.dragDetails != null) ||
                                              (n is UserScrollNotification &&
                                                  n.direction !=
                                                      ScrollDirection.idle);
                                          final vis = _verseVisible(_activeVerse);
                                          if (vis && !_following) {
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                                  if (mounted)
                                                    setState(
                                                      () => _following = true,
                                                    );
                                                });
                                          } else if (!vis &&
                                              userDriven &&
                                              _following) {
                                            WidgetsBinding.instance
                                                .addPostFrameCallback((_) {
                                                  if (mounted)
                                                    setState(() {
                                                      _following = false;
                                                      _userScrolledAt =
                                                          DateTime.now();
                                                    });
                                                });
                                          }
                                        }
                                        return false;
                                      },
                                      child: list,
                                    );
                                    if (!focus) return watched;
                                    // وضع التركيز: النص يطلع من تحت لنص الشاشة وبعدها يتلاشى لحد الصفر فوق النص، ومن النص لتحت واضح 100%
                                    return ShaderMask(
                                      blendMode: BlendMode.dstIn,
                                      shaderCallback: (r) => const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0x00FFFFFF),
                                          Color(0x00FFFFFF),
                                          Color(0xFFFFFFFF),
                                          Color(0xFFFFFFFF),
                                          Color(0x00FFFFFF),
                                        ],
                                        stops: [0.0, 0.30, 0.50, 0.94, 1.0],
                                      ).createShader(r),
                                      child: watched,
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                          if (widget.track != null)
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // مؤشر الموضع: نسبة اللي اتسمع من الإصحاح (من وقت الصوت نفسه).
                                  LinearProgressIndicator(
                                    value: _effDur.inMilliseconds > 0
                                        ? (_pos.inMilliseconds /
                                                  _effDur.inMilliseconds)
                                              .clamp(0.0, 1.0)
                                        : widget.previewShare,
                                    minHeight: 2,
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.10,
                                    ),
                                    valueColor: const AlwaysStoppedAnimation(
                                      cyan,
                                    ),
                                  ),
                                  if (_playing &&
                                      !_following &&
                                      _activeVerse >= 0)
                                    NxPressable(
                                      onTap: () {
                                        setState(() => _following = true);
                                        _scrollTo(_activeVerse);
                                      },
                                      child: Container(
                                        width: double.infinity,
                                        color: const Color(0xFF071B3B),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 22,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            Text(
                                              'الصوت عند الآية ${uiNum(_activeVerse + 1)}',
                                              style: const TextStyle(
                                                color: cyan,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const Spacer(),
                                            const Text(
                                              'ارجع له',
                                              style: TextStyle(
                                                color: Color(0xB8FFFFFF),
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(
                                              Icons.keyboard_arrow_down_rounded,
                                              color: cyan,
                                              size: 20,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedSwitcher(
                                  duration: motion(context, 180),
                                  switchInCurve: Curves.easeOutCubic,
                                  switchOutCurve: Curves.easeInCubic,
                                  child: _selecting
                                      ? Padding(
                                          key: const ValueKey('sel'),
                                          padding: EdgeInsets.fromLTRB(
                                            12,
                                            0,
                                            12,
                                            widget.track != null ? 8 : 12,
                                          ),
                                          child: _selectionBar(),
                                        )
                                      : const SizedBox.shrink(
                                          key: ValueKey('nosel'),
                                        ),
                                ),
                                if (!_selecting && widget.track == null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: NxPressable(
                                      onTap: _showReadingOptions,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(22),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(
                                            sigmaX: 14,
                                            sigmaY: 14,
                                          ),
                                          child: Container(
                                            height: 44,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 18,
                                            ),
                                            decoration: RefGlass.glassSurface(22),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.tune_rounded,
                                                  size: 20,
                                                  color: accentNow(),
                                                ),
                                                const SizedBox(width: 8),
                                                const Text(
                                                  'خيارات القراءة',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                // التنقل بين الأصحاحات نزل الشريط السفلي: صف
                                // فوق المشغل، والاتنين بيتقاسوا مع بعض عشان
                                // آخر آية متتغطاش.
                                if (!_selecting)
                                  _MeasureSize(
                                    onChange: (s) {
                                      if ((s.height - _playerH).abs() > 1) {
                                        setState(() => _playerH = s.height);
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // المشغل فوق، وزراير الإصحاحات تحته
                                          // (ماركو، ١٣ ديسمبر: «خليهم تحت مش فوق»).
                                          if (widget.track != null)
                                            AnimatedSize(
                                              duration: motion(context, 220),
                                              curve: Curves.easeOutCubic,
                                              alignment: Alignment.bottomCenter,
                                              child: _playerBar(bg, fg),
                                            ),
                                          // زراير الإصحاح بقت جوه صف التحكم في
                                          // المشغل، فالصف اللي تحت اتشال.
                                        ],
                                      ),
                                    ),
                                  ),
                                if (widget.track == null &&
                                    widget.missingAudioReader != null &&
                                    !_selecting)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      0,
                                      20,
                                      8,
                                    ),
                                    child: Text(
                                      'الإصحاح ده مش متسجل بصوت ${widget.missingAudioReader}',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: fg.withValues(alpha: 0.82),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                if (widget.track == null &&
                                    !_selecting &&
                                    _pickerReaders.any(
                                      (r) => _trackFor(r.$1) != null,
                                    ))
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      12,
                                    ),
                                    child: GlassLens(
                                      caustic: false,
                                      innerRim: false,
                                      sheen: false,
                                      radius: BorderRadius.circular(18),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      onTap: _showReaderPicker,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.headphones_rounded,
                                            color: cyan,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'اسمع بصوت تاني',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.expand_less_rounded,
                                            color: cyan,
                                            size: 22,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                  if (_hintText != null)
                    Positioned(top: 74, left: 0, right: 0, child: _hintBanner()),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<InlineSpan> _spans(
    int i,
    double size,
    Color fg,
    BgTheme bg,
    bool isActive,
  ) {
    final base = TextStyle(
      color: fg,
      fontSize: size,
      fontWeight: AppState.verseWeight,
      height: 1.95,
      fontFamily: AppState.verseFontFamily,
    );
    final spans = <InlineSpan>[];
    final shown = _en
        ? _verses[i]
        : (AppState.tashkeel.value
              ? _verses[i]
              : AppState.stripTashkeel(_verses[i]));
    if (!isActive) {
      spans.add(TextSpan(text: shown, style: base));
      return spans;
    }
    final words = shown.split(' ');
    var k = 0;
    while (k < words.length) {
      final g = k ~/ 4;
      if (g == _activeGroup) {
        final end = (k + 4 > words.length) ? words.length : k + 4;
        final phrase = words.sublist(k, end).join(' ');
        // تظليل مسطح للجزء اللي بيتسمع بس: خلفية سماوية خفيفة ورا الكلمات، بدون ظل ولا فقاعة.
        spans.add(
          TextSpan(
            text: phrase,
            style: base.copyWith(
              backgroundColor: const Color(0xFF20C7E8).withValues(alpha: 0.30),
              fontWeight: AppState.fontWeightStep.value == 2
                  ? FontWeight.w800
                  : FontWeight.w700,
            ),
          ),
        );
        if (end < words.length) spans.add(TextSpan(text: ' ', style: base));
        k = end;
      } else {
        spans.add(
          TextSpan(
            text: '${words[k]}${k == words.length - 1 ? '' : ' '}',
            style: base,
          ),
        );
        k++;
      }
    }
    return spans;
  }

  /// جاب الأمان تحت النص: بارتفاع الأشرطة العائمة الفعلية + هامش، وبيتحجز
  /// من مساحة النص نفسها (Padding على حامل النص)، فمفيش آية بتدخل تحت
  /// الأزرار أبداً: «خيارات القراءة» (~52) + «اسمع الكتاب المقدس بصوت»
  /// (~82 لو في قارئ متاح للإصحاح) + هامش (~26).
  double get _playerPad {
    // المسافة بتتقاس من ارتفاع المشغل الفعلي (MeasureSize تحت)، فمفيش فراغ
    // ميت لما المشغل يتقفل، وآخر آية بتقف فوق الكارت بالظبط.
    if (widget.track != null) return _playerH > 0 ? _playerH + 24 : (_collapsed ? 84 : 250);
    final listen = _pickerReaders.any((r) => _trackFor(r.$1) != null);
    // سطر كامل بأكبر حجم خط (١.٨) فوق المساحة الآمنة، عشان آخر آية تطلع كاملة
    // فوق الأزرار ومتتقطعش (قرار ماركو، ٤ ديسمبر).
    final line = 21.0 * AppState.fontScale.value * 1.75;
    return 62 + (listen ? 82 : 0) + 26 + line;
  }

  void _setCollapsed(bool c) {
    setState(() => _collapsed = c);
    AppState.prefs.setBool('player_collapsed', c);
  }

  double _dragDy = 0;
  double _playerH = 0;

  /// مقبض سحب صغير فوق المشغل (زي البوتوم شيت).
  Widget _dragHandle() => Center(
    child: Container(
      width: 46,
      height: 5,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );

  /// المشغل يتسحب بإصبعك: لتحت يتطوى لشريط مصغر، ولفوق يرجع كامل.
  Widget _draggablePlayer(Widget child) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragUpdate: (d) => _dragDy += d.delta.dy,
    onVerticalDragCancel: () => _dragDy = 0,
    onVerticalDragEnd: (d) {
      final dy = _dragDy;
      _dragDy = 0;
      final v = d.primaryVelocity ?? 0;
      if (dy > 50 || v > 300) {
        _setCollapsed(true);
      } else if (dy < -50 || v < -300) {
        _setCollapsed(false);
      }
    },
    child: GlassCompound(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [_dragHandle(), child],
      ),
    ),
  );

  /// شريط مشغل مصغر ثابت تحت: زر تشغيل/إيقاف، اسم الصوت، الوقت، وزر فتح المشغل الكامل.
  Widget _miniPlayerBar(double v) {
    return Padding(
      key: const ValueKey('mini'),
      padding: const EdgeInsets.symmetric(horizontal: appScreenGutter),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            NxPressable(
              onTap: _toggle,
              child: SizedBox(
                width: 44,
                height: 44,
                child: CustomPaint(
                  painter: ProgressRingPainter(v),
                  child: Center(
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [navy, cyan.withValues(alpha: 0.62)],
                        ),
                      ),
                      child: Icon(
                        _playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'بصوت ${widget.track!.subtitle}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              _fmt(_pos),
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 11.5,
              ),
            ),
            NxGlassIconButton(
              icon: const Icon(Icons.expand_less_rounded, color: cyan),
              tooltip: 'فتح المشغل',
              onPressed: () => _setCollapsed(false),
            ),
          ],
        ),
      ),
    );
  }

  /// ليبِل صغير تحت زرار تنقل في صف التحكم (ماركو، ١٣ ديسمبر): «إصحاح» تحت
  /// زرار الإصحاح و«آية» تحت زرار الآية. نفس لون الأيقونة وشفافيتها.
  Widget _navLabeled(Widget button, String label, {bool dim = false}) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button,
          const SizedBox(height: 2),
          Text(
            label,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontSize: 10.5,
              height: 1.0,
              fontWeight: FontWeight.w700,
              color: dim ? Colors.white24 : Colors.white,
            ),
          ),
        ],
      );

  /// زرار إصحاح في صف التحكم جوه المشغل. باهت لو مفيش إصحاح في الناحية دي.
  Widget _chapterStep(
    ({int book, int chapter})? t,
    IconData icon,
    String tip,
  ) => _navLabeled(
    NxGlassIconButton(
      iconSize: 24,
      icon: Icon(icon, color: t == null ? Colors.white24 : Colors.white),
      tooltip: tip,
      onPressed: t == null ? null : () => _openChapter(t),
    ),
    'إصحاح',
    dim: t == null,
  );

  Widget _playerBar(BgTheme bg, Color fg) {
    final dur = _effDur.inMilliseconds == 0 ? 1 : _effDur.inMilliseconds;
    final v = (_pos.inMilliseconds / dur).clamp(0.0, 1.0);
    final last = _verses.length - 1;
    if (_collapsed) return _draggablePlayer(_miniPlayerBar(v));
    return _draggablePlayer(
      Padding(
        key: const ValueKey('full'),
        padding: const EdgeInsets.symmetric(horizontal: appScreenGutter),
        child: GlassCard(
          radius: Nx.rCard, // السبيك: Cards 18–24dp.
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: NxPressable(
 borderRadius: BorderRadius.circular(10),
                      onTap: _showReaderPicker,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.mic_rounded,
                              color: cyan,
                              size: 17,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'بصوت ${widget.track!.subtitle}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.expand_more_rounded,
                              color: cyan,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Text(
                    '${_fmt(_pos)} / ${_fmt(_effDur)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 11.5,
                    ),
                  ),
                  NxGlassIconButton(
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: cyan,
                    ),
                    tooltip: 'طي المشغل',
                    onPressed: () => _setCollapsed(true),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // صف التحكم: الإصحاح التالي على اليمين، والسابق على الشمال
              // (ماركو، ١٣ ديسمبر)، وفي النص زراير الآية والتشغيل.
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _chapterStep(
                    _neighbor(1),
                    Icons.chevron_left_rounded,
                    'الإصحاح التالي',
                  ),
                  _navLabeled(
                    NxGlassIconButton(
                      iconSize: 30,
                      icon: const Icon(
                        Icons.skip_next_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () => _seekToVerse(
                        (_activeVerse < 0 ? 0 : _activeVerse - 1).clamp(0, last),
                      ),
                    ),
                    'آية',
                  ),
                  NxPressable(
                    onTap: _toggle,
                    child: SizedBox(
                      width: 66,
                      height: 66,
                      child: CustomPaint(
                        painter: ProgressRingPainter(v),
                        child: Center(
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Icon(
                                _playing
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                key: ValueKey(_playing),
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  _navLabeled(
                    NxGlassIconButton(
                      iconSize: 30,
                      icon: const Icon(
                        Icons.skip_previous_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () =>
                          _seekToVerse((_activeVerse + 1).clamp(0, last)),
                    ),
                    'آية',
                  ),
                  _chapterStep(
                    _neighbor(-1),
                    Icons.chevron_right_rounded,
                    'الإصحاح السابق',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.10),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ctlChip(
                    Icons.speed,
                    '${_speed == _speed.roundToDouble() ? _speed.toStringAsFixed(1) : _speed}x',
                    _cycleSpeed,
                  ),
                  _downloadChip(),
                  _ctlChip(Icons.tune_rounded, 'خيارات', _showReadingOptions),
                  _ctlChip(
                    Icons.nightlight_outlined,
                    _sleepEnd == null
                        ? 'نوم'
                        : '${_sleepEnd!.difference(DateTime.now()).inMinutes + 1} د',
                    _showSleepSheet,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool? _offlineHave;

  /// زر تحميل الاصحاح أوفلاين (للصوت المستضاف بس، مش ONAV).
  Widget _downloadChip() {
    final url = widget.track?.audio ?? '';
    if (!OfflineStore.allowed(url)) return const SizedBox.shrink();
    if (_offlineHave == null) {
      OfflineStore.existing(url).then((f) {
        if (mounted) setState(() => _offlineHave = f != null);
      });
    }
    final prog = OfflineStore.progressOf(url);
    return ValueListenableBuilder<double?>(
      valueListenable: prog,
      builder: (_, p, __) {
        if (p != null) {
          return _ctlChip(
            Icons.downloading_rounded,
            '${(p * 100).round()}%',
            () {},
          );
        }
        if (_offlineHave == true) {
          return _ctlChip(Icons.download_done_rounded, 'محمّل', () async {
            await OfflineStore.delete(url);
            if (mounted) setState(() => _offlineHave = false);
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('اتمسح التحميل')));
            }
          });
        }
        return _ctlChip(Icons.download_rounded, 'تحميل', () async {
          final ok = await OfflineStore.download(url);
          if (!mounted) return;
          setState(() => _offlineHave = ok);
          // المشغل لسه على الرابط: ننقله على الملف المحلي بنفس الموضع عشان
          // التنقل يشتغل من غير ما يخرج من الإصحاح.
          if (ok) {
            await _reloadFromLocal();
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ok ? 'اتحمّل للاستماع أوفلاين' : 'فشل التحميل، جرّب تاني',
              ),
            ),
          );
        });
      },
    );
  }

  Widget _ctlChip(IconData icon, String label, VoidCallback onTap) {
    final inner = Container(
      constraints: const BoxConstraints(minHeight: 48, minWidth: 76),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: cyan),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    return PressScale(onTap: onTap, child: inner);
  }

  void _cycleSpeed() {
    const steps = [0.75, 1.0, 1.25, 1.5, 2.0];
    final i = steps.indexOf(_speed);
    final n = steps[(i + 1) % steps.length];
    _audio?.player.setPlaybackRate(n);
    setState(() => _speed = n);
  }

  void _setSleep(int? minutes) {
    _sleepTimer?.cancel();
    if (minutes == null) {
      setState(() => _sleepEnd = null);
      return;
    }
    setState(() => _sleepEnd = DateTime.now().add(Duration(minutes: minutes)));
    _sleepTimer = Timer(Duration(minutes: minutes), () async {
      await _audio?.player.pause();
      await AmbientEngine.instance.pause();
      if (mounted) setState(() => _sleepEnd = null);
    });
  }

  void _showSleepSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      isScrollControlled: true,
      builder: (context) => GlassSheet(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مؤقت النوم',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'يوقف الصوت لوحده بعد المدة',
                    style: TextStyle(fontSize: 12.5, color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  for (final m in [10, 15, 30, 45, 60])
                    DecoratedBox(
                      decoration: const BoxDecoration(),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: GlassListTile(
                          dense: true,
                          title: Text('$m دقيقة'),
                          onTap: () {
                            _setSleep(m);
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ),
                  DecoratedBox(
                    decoration: const BoxDecoration(),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: GlassListTile(
                        dense: true,
                        title: const Text('إيقاف المؤقت'),
                        onTap: () {
                          _setSleep(null);
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _ambientIcons = <String, IconData>{
    'none': Icons.volume_off_rounded,
    'rain': Icons.water_drop_rounded,
    'rain_after': Icons.cloud_rounded,
    'storm': Icons.thunderstorm_rounded,
    'thunder': Icons.flash_on_rounded,
    'wind': Icons.air_rounded,
    'stream': Icons.water_rounded,
    'lake': Icons.kayaking_rounded,
    'sea': Icons.waves_rounded,
    'forest': Icons.park_rounded,
    'birds': Icons.music_note_rounded,
    'crickets': Icons.pest_control_rounded,
    'night': Icons.nightlight_round,
    'fire': Icons.local_fire_department_rounded,
    'train': Icons.train_rounded,
  };

  Widget _ambientCell(String id, String label, String sel, VoidCallback onTap) {
    final cur = id == sel;
    return SizedBox(
      width: 68,
      child: NxPressable(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // خلفية شفافة زجاجية بدل الكحلي الصلب
                    color: cur
                        ? cyan.withValues(alpha: 0.18)
                        : Colors.white.withValues(alpha: 0.08),
                    border: Border.all(
                      color: cur ? cyan : _hairline,
                      width: cur ? 2 : 1,
                    ),
                  ),
                  child: Icon(
                    _ambientIcons[id] ?? Icons.music_note_rounded,
                    color: cur ? cyan : _inkStrong,
                    size: 24,
                  ),
                ),
                if (cur)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: CircleAvatar(
                      radius: 9,
                      backgroundColor: cyan,
                      child: const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: Colors.black,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.25,
                color: _inkStrong,
                fontWeight: cur ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// اختيار خط نص الآيات (واجهة التطبيق نفسها تفضل Cairo دائماً).
  Widget _fontFamilyPicker(VoidCallback refresh) => GlassFrozen(child: _fontFamilyPickerFrozen(refresh));

  Widget _fontFamilyPickerFrozen(VoidCallback refresh) {
    // كل الخطوط المسجلة في AppState.scriptureFonts، والأميري أول واحد
    // (ماركو، ١٣ ديسمبر: «الأقرب لشكل الكتاب المقدس»).
    const labels = [
      'النمط الأول',
      'النمط الثاني',
      'النمط الثالث',
      'النمط الرابع',
      'النمط الخامس',
    ];
    final fonts = AppState.scriptureFonts;
    return ValueListenableBuilder<String>(
      valueListenable: AppState.fontFamily,
      builder: (context, sel, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'نوع الخط',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: _inkStrong,
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              const gap = 8.0;
              final w = (c.maxWidth - gap * 2) / 3;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var fi = 0; fi < fonts.length; fi++)
                    SizedBox(
                      width: w,
                      child: NxPressable(glass: true, borderRadius: BorderRadius.circular(12), 
                        onTap: () {
                          AppState.setFontFamily(fonts[fi].id);
                          refresh();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 52,
                          alignment: Alignment.center,
                          decoration: glassStrip(BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: sel == fonts[fi].id
                                ? accentNow().withValues(alpha: 0.22)
                                : Colors.transparent,
                            border: Border.all(
                              color: sel == fonts[fi].id
                                  ? accentNow()
                                  : _hairline,
                              width: sel == fonts[fi].id ? 1.5 : 1,
                            ),
                          )),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              labels[fi.clamp(0, labels.length - 1)],
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: fonts[fi].family,
                                fontSize: 16,
                                color: sel == fonts[fi].id
                                    ? _inkStrong
                                    : _inkSoft,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showFontSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (context) => GlassFrozen(child: GlassSheet(
        light: _sheetLight,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: _inkStrong),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  AppState.fontScale,
                  AppState.fontFamily,
                ]),
                builder: (context, _) {
                  final scale = AppState.fontScale.value;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fontFamilyPicker(() {}),
                      Text(
                        'حجم الخط',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _inkStrong,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          NxGlassIconButton(
                            icon: Icon(
                              Icons.remove_circle_outline,
                              color: accentNow(),
                            ),
                            onPressed: () => AppState.setFontScale(
                              (scale - 0.1).clamp(0.8, 1.8),
                            ),
                          ),
                          Expanded(
                            // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                            child: Slider(
                              value: scale,
                              min: 0.8,
                              max: 1.8,
                              divisions: 10,
                              activeColor: accentNow(),
                              onChanged: AppState.setFontScale,
                            ),
                          ),
                          NxGlassIconButton(
                            icon: Icon(
                              Icons.add_circle_outline,
                              color: accentNow(),
                            ),
                            onPressed: () => AppState.setFontScale(
                              (scale + 0.1).clamp(0.8, 1.8),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'نص تجريبي بحجم ${(19 * scale).round()}',
                        style: TextStyle(
                          fontSize: 19 * scale,
                          fontWeight: FontWeight.w600,
                          height: 1.6,
                          fontFamily: AppState.verseFontFamily,
                          color: _inkStrong,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Divider(height: 20, color: _hairline),
                      ValueListenableBuilder<bool>(
                        valueListenable: AppState.tashkeel,
                        builder: (context, on, _) => Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'التشكيل',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: _inkStrong,
                                    ),
                                  ),
                                  Text(
                                    on
                                        ? 'النص بالتشكيل الكامل'
                                        : 'النص من غير تشكيل',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: _inkSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            V3Switch(
                              on: on,
                              onTap: () => AppState.setTashkeel(!on),
                            ),
                          ],
                        ),
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: AppState.focusMode,
                        builder: (context, on, _) => Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'وضع التركيز',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: _inkStrong,
                                    ),
                                  ),
                                  Text(
                                    'النص يطلع لنص الشاشة ويتلاشى فوقه',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: _inkSoft,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            V3Switch(
                              on: on,
                              onTap: () => AppState.setFocusMode(!on),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      )),
    );
  }

  /// الآية جوه الفقرة النشِطة في إصحاح تقديري؟
  bool _inActivePara(int i) {
    var p = _activePara;
    // قبل أول نبضة من المشغّل: نستخدم الآية المعروفة (معاينة أو استكمال قراءة).
    if (p < 0 && _syncApprox && _activeVerse >= 0)
      p = _paraIndexFor(_activeVerse);
    if (p < 0) return false;
    final paras = _paragraphs;
    if (p >= paras.length) return false;
    return paras[p].contains(i);
  }

  BoxDecoration _verseDecoration(int i) {
    final line = Border(
      bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
    );
    final hk = Highlights
        .map
        .value[Highlights.key(widget.bookIndex, widget.chapter, i + 1)];
    final hc = hk == null ? null : kHighlightColors[hk];
    if (_sel.contains(i)) {
      // التحديد: إطار سماوي واضح، ولو الآية ملونة بنسيب لونها تحته.
      return BoxDecoration(
        color: hc != null
            ? hc.withValues(alpha: 0.38)
            : const Color(0xFF2A6BFF).withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.6,
        ),
      );
    }
    if (hc != null) {
      return BoxDecoration(
        color: hc.withValues(alpha: 0.38),
        borderRadius: BorderRadius.circular(12),
        border: Border(right: BorderSide(color: hc, width: 4)),
      );
    }
    if (_inActivePara(i)) {
      // تقديري: شريط خفيف على الفقرة كلها بدل تظليل كلمة بكلمة
      return BoxDecoration(
        color: const Color(0xFF20C7E8).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          right: BorderSide(
            color: const Color(0xFF20C7E8).withValues(alpha: 0.55),
            width: 3,
          ),
        ),
      );
    }
    return BoxDecoration(border: line);
  }

  String _verseText(int i) =>
      AppState.tashkeel.value ? _verses[i] : AppState.stripTashkeel(_verses[i]);

  String _refFor(List<int> idx) {
    final name = Bible.books[widget.bookIndex].name;
    if (idx.length == 1)
      return '$name ${arNum(widget.chapter)}:${arNum(idx.first + 1)}';
    var consecutive = true;
    for (var k = 1; k < idx.length; k++) {
      if (idx[k] != idx[k - 1] + 1) consecutive = false;
    }
    if (consecutive)
      return '$name ${arNum(widget.chapter)}:${arNum(idx.first + 1)}-${arNum(idx.last + 1)}';
    return '$name ${arNum(widget.chapter)}:${idx.map((e) => arNum(e + 1)).join('، ')}';
  }

  String _selectionText() {
    final idx = _sel.toList()..sort();
    if (idx.length == 1) return '${_refFor(idx)}\n${_verseText(idx.first)}';
    return '${_refFor(idx)}\n\n${idx.map((i) => '${arNum(i + 1)} ${_verseText(i)}').join('\n')}';
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(m, style: const TextStyle(fontFamily: 'Cairo')),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _selBtn(IconData icon, String label, VoidCallback onTap) => PressScale(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 21),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _selectionBar() {
    final reduce = MediaQuery.of(context).disableAnimations;
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduce ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        builder: (_, t, c) => Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * 18), child: c),
        ),
        child: NxGlassCard(
          radius: 34,
                                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PressScale(glass: true, borderRadius: BorderRadius.circular(999), 
                onTap: () => setState(_sel.clear),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: glassStrip(BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  )),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white70,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // عداد متحرك
              Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: cyan.withValues(alpha: 0.16),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: motion(context, 180),
                      transitionBuilder: (w, a) => FadeTransition(
                        opacity: a,
                                                child: ScaleTransition(
                          scale: Tween(begin: 0.8, end: 1.0).animate(a),
                          child: w,
                        ),
                      ),
                      child: Text(
                        uiNum(_sel.length),
                        key: ValueKey(_sel.length),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _sel.length == 1 ? 'آية' : 'آيات',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 26,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: Colors.white12,
              ),
              _selBtn(Icons.copy_rounded, 'نسخ', () async {
                await Clipboard.setData(ClipboardData(text: _selectionText()));
                if (mounted) _toast('تم نسخ الآيات');
                setState(_sel.clear);
              }),
              _selBtn(Icons.palette_outlined, 'تلوين', _showColorSheet),
              if (Commentary.has(widget.bookIndex))
                _selBtn(Icons.menu_book_rounded, 'تفسير', () {
                  final idx = (_sel.toList()..sort())
                      .map((e) => e + 1)
                      .toList();
                  showCommentarySheet(
                    context,
                    bookIndex: widget.bookIndex,
                    chapter: widget.chapter,
                    verses: idx,
                  );
                }),
              _selBtn(Icons.ios_share_rounded, 'مشاركة', () {
                final text = _selectionText();
                final idx = _sel.toList()..sort();
                if (idx.length == 1) {
                  showVerseShareSheet(
                    context,
                    bookIndex: widget.bookIndex,
                    chapter: widget.chapter,
                    verse: idx.first + 1,
                  );
                } else {
                  SharePlus.instance.share(ShareParams(text: text));
                }
                setState(_sel.clear);
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showColorSheet() {
    final keys = _sel
        .map((i) => Highlights.key(widget.bookIndex, widget.chapter, i + 1))
        .toList();
    final cur = keys.map((k) => Highlights.map.value[k]).toSet();
    final String? current = cur.length == 1 ? cur.first : null;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.25),
      builder: (ctx) {
        String? picked = current;
        return StatefulBuilder(
          builder: (ctx, setS) {
            Future<void> apply(String? c) async {
              setS(() => picked = c);
              Highlights.set(keys, c);
              await Future<void>.delayed(const Duration(milliseconds: 260));
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                setState(_sel.clear);
                _toast(c == null ? 'تمت إزالة التلوين' : 'تم التلوين');
              }
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, 18),
              child: NxGlassCard(
                radius: 34,
                                                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final e in kHighlightColors.entries) ...[
                        PressScale(glass: true, borderRadius: BorderRadius.circular(999), 
                          onTap: () => apply(e.key),
                          child: AnimatedContainer(
                            duration: motion(ctx, 180),
                            curve: Curves.easeOutCubic,
                            width: 42,
                            height: 42,
                            padding: const EdgeInsets.all(4),
                            decoration: glassStrip(BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: picked == e.key
                                    ? Colors.white
                                    : _hairline,
                                width: 2,
                              ),
                            )),
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: e.value,
                              ),
                              child: AnimatedOpacity(
                                opacity: picked == e.key ? 1 : 0,
                                duration: motion(ctx, 180),
                                                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Container(
                        width: 1,
                        height: 28,
                        margin: const EdgeInsets.only(left: 2, right: 8),
                        color: Colors.white12,
                      ),
                      PressScale(glass: true, borderRadius: BorderRadius.circular(999), 
                        onTap: () => apply(null),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: glassStrip(BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.08),
                          )),
                          child: const Icon(
                            Icons.format_color_reset,
                            size: 19,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  final GlobalKey _toolsBtnKey = GlobalKey();

  Widget _press({required Widget child, required VoidCallback? onTap}) =>
      PressScale(onTap: onTap, child: child);

  void _showToolsSheet() {
    final book = Bible.books[widget.bookIndex];
    final hasComm = Commentary.has(widget.bookIndex);
    // مورفينغ خفيف: اللوحة تتوسع من مكان زر الأدوات (الموضع والحجم والشفافية)، والإغلاق عكسها.
    Offset? from;
    final rb = _toolsBtnKey.currentContext?.findRenderObject() as RenderBox?;
    if (rb != null && rb.hasSize)
      from = rb.localToGlobal(rb.size.center(Offset.zero));
    final screen = MediaQuery.of(context).size;
    final reduce = MediaQuery.of(context).disableAnimations;
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'إغلاق',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: Duration(milliseconds: reduce ? 1 : 360),
      transitionBuilder: (ctx, anim, _, child) {
        final t = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        final panelCenter = Offset(screen.width / 2, screen.height - 290);
        final d =
            (from ?? Offset(screen.width / 2, screen.height)) - panelCenter;
        return AnimatedBuilder(
          animation: t,
          builder: (_, c) => Opacity(
            opacity: Curves.easeOut.transform(t.value.clamp(0.0, 1.0)),
            child: Transform.translate(
              offset: Offset(d.dx * (1 - t.value), d.dy * (1 - t.value)),
              child: Transform.scale(scale: 0.3 + 0.7 * t.value, child: c),
            ),
          ),
          child: child,
        );
      },
      pageBuilder: (ctx, _, __) => Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: Colors.transparent,
          child: GlassSheetPanel(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // رأس: عنوان + مرجع + إغلاق
                  Rise(
                    index: 0,
                    child: Row(
                      children: [
                        const Text(
                          'أدوات القراءة',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${book.name} ${arNum(widget.chapter)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.white54,
                          ),
                        ),
                        const Spacer(),
                        _press(
                          onTap: () => Navigator.pop(ctx),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // البحث: العنصر الرئيسي
                  Rise(
                    index: 1,
                    child: _press(
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SearchScreen(),
                          ),
                        );
                      },
                      child: Container(
                        height: 58,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(29),
                          gradient: LinearGradient(
                            colors: [
                              primary.withValues(alpha: 0.38),
                              const Color(0xFF123FCE).withValues(alpha: 0.30),
                            ],
                          ),
                          border: Border.all(
                            color: cyan.withValues(alpha: 0.45),
                            width: 0.9,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: cyan.withValues(alpha: 0.16),
                              blurRadius: 22,
                              spreadRadius: -8,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'ابحث في الكتاب المقدس',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // إعدادات القراءة: نفس صفحة الإعداد (خلفية/صوت/حجم خط).
                  Rise(
                    index: 9,
                    child: _press(
                      onTap: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                      child: NxGlassCard(radius: 16, padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ), child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: cyan.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.tune_rounded,
                                color: cyan,
                                size: 17,
                              ),
                            ),
                            const SizedBox(width: 11),
                            const Expanded(
                              child: Text(
                                'إعدادات القراءة',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_left_rounded,
                              size: 18,
                              color: Colors.white38,
                            ),
                          ],
                        )),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // حفظ القراءة: أداة سريعة بشكل مختلف
                  Rise(
                    index: 2,
                    child: _press(
                      onTap: () {
                        final v =
                            (_selecting
                                ? (_sel.toList()..sort()).first
                                : (_activeVerse >= 0 && _playing
                                      ? _activeVerse
                                      : _firstVisibleVerse())) +
                            1;
                        AppState.saveReading(book.name, widget.chapter, v);
                        Navigator.pop(ctx);
                        _toast(
                          'تم حفظ موضع القراءة: ${book.name} ${arNum(widget.chapter)}:${arNum(v)}',
                        );
                      },
                      child: NxGlassCard(radius: 16, padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ), child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: cyan.withValues(alpha: 0.16),
                              ),
                              child: const Icon(
                                Icons.bookmark_add_outlined,
                                size: 17,
                                color: cyan,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'حفظ القراءة',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Text(
                              '${book.name} ${arNum(widget.chapter)}:${arNum((_selecting ? (_sel.toList()..sort()).first : (_activeVerse >= 0 && _playing ? _activeVerse : _firstVisibleVerse())) + 1)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        )),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Rise(
                    index: 3,
                    child: Padding(
                      padding: EdgeInsets.only(right: 4, bottom: 8),
                      child: Text(
                        'أدوات الدراسة',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white54,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  // التفسير: أداة الدراسة المتاحة
                  Rise(
                    index: 4,
                    child: _press(
                      onTap: hasComm
                          ? () {
                              Navigator.pop(ctx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CommentaryScreen(
                                    bookIndex: widget.bookIndex,
                                    chapter: widget.chapter,
                                  ),
                                ),
                              );
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Colors.white.withValues(
                            alpha: hasComm ? 0.08 : 0.03,
                          ),
                          border: Border.all(
                            color: (hasComm ? cyan : Colors.white).withValues(
                              alpha: hasComm ? 0.30 : 0.08,
                            ),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.menu_book_outlined,
                              size: 22,
                              color: hasComm ? cyan : Colors.white30,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'التفسير',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: hasComm
                                          ? Colors.white
                                          : Colors.white54,
                                    ),
                                  ),
                                  Text(
                                    hasComm
                                        ? 'القمص تادرس يعقوب ملطي · القمص أنطونيوس فكري'
                                        : 'قيد التوثيق',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hasComm)
                              const Icon(
                                Icons.chevron_left,
                                size: 20,
                                color: Colors.white38,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Rise(
                    index: 5,
                    child: Row(
                      children: [
                        for (final e in const [
                          (Icons.translate, 'إنجليزي'),
                          (Icons.info_outline, 'مقدمة السفر'),
                        ]) ...[
                          Expanded(
                            child: NxGlassCard(radius: 16, padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 8,
                              ), child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(e.$1, size: 19, color: Colors.white30),
                                  const SizedBox(height: 5),
                                  Text(
                                    e.$2,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white54,
                                    ),
                                  ),
                                  const Text(
                                    'قيد التوثيق',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.white30,
                                    ),
                                  ),
                                ],
                              )),
                          ),
                          if (e.$2 != 'مقدمة السفر') const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // أدوات مساعدة: نسخ الأصحاح + الآيات الملونة
                  Rise(
                    index: 6,
                    child: Row(
                      children: [
                        _utilLink(
                          Icons.copy_all_rounded,
                          'نسخ الأصحاح',
                          () async {
                            final all = List.generate(
                              _verses.length,
                              (i) => '${arNum(i + 1)} ${_verseText(i)}',
                            ).join('\n');
                            await Clipboard.setData(
                              ClipboardData(
                                text:
                                    '${book.name} ${arNum(widget.chapter)}\n\n$all',
                              ),
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) _toast('تم نسخ الأصحاح');
                          },
                        ),
                        Container(width: 1, height: 18, color: Colors.white12),
                        _utilLink(
                          Icons.format_color_fill_rounded,
                          'الآيات الملونة',
                          () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HighlightsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _utilLink(IconData icon, String label, VoidCallback onTap) => Expanded(
    child: _press(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: Colors.white70),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white70,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// ألوان النص جوه اللوحة الزجاجية: غامق على خلفية فاتحة، أبيض على الغامقة.
  /// اللوحة زجاج شفاف فوق خلفية القراءة، فلما الخلفية فاتحة الأبيض بيختفي.
  bool get _sheetLight => AppState.bgById(AppState.bgId.value).light;
  Color get _inkStrong => _sheetLight ? const Color(0xFF04122A) : Colors.white;
  Color get _inkSoft => _sheetLight
      ? const Color(0xFF071B3B)
      : Colors.white.withValues(alpha: 0.72);
  Color get _hairline =>
      _sheetLight ? Colors.black.withValues(alpha: 0.16) : Colors.white24;

  Widget _sheetTab(String label, IconData icon, bool on, VoidCallback tap) {
    return Expanded(
      child: NxPressable(glass: true, selected: on, borderRadius: BorderRadius.circular(12), 
        onTap: tap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 44,
          decoration: glassStrip(BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: on
                ? accentNow().withValues(alpha: 0.22)
                : Colors.transparent,
            border: Border.all(
              color: on ? accentNow() : _hairline,
              width: on ? 1.5 : 1,
            ),
          )),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: on ? accentNow() : _inkSoft),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: on ? _inkStrong : _inkSoft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// عنوان لوحة الخلفية كلها ووصفه.
  Widget _liveHeader() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'عِش الأجواء',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: _inkStrong,
          ),
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, end: 2),
          child: Text(
            'اصنع أجواءً تساعدك على قراءة كلمة الله والاستماع إليها والتأمل فيها، في لحظات من السلام والهدوء.',
            style: TextStyle(fontSize: 12.5, height: 1.45, color: _inkSoft),
          ),
        ),
      ],
    ),
  );

  /// عنوان ووصف تبويب الأصوات المحيطة.
  Widget _ambientIntro() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الأصوات المحيطة',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _inkStrong,
          ),
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, end: 2),
          child: Text(
            'استمتع بأصوات الطبيعة الهادئة، مثل المطر والرياح والمياه، واجعلها رفيقًا لك أثناء القراءة',
            style: TextStyle(fontSize: 12.5, height: 1.45, color: _inkSoft),
          ),
        ),
      ],
    ),
  );

  /// عنوان ووصف تبويب المشاهد المرئية.
  Widget _visualBgIntro() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'المشاهد المرئية',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: _inkStrong,
          ),
        ),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, end: 2),
          child: Text(
            'مشاهد طبيعية هادئة تضفي على وقت قراءتك للكتاب المقدس أجواءً من السلام والتأمل.',
            style: TextStyle(fontSize: 12.5, height: 1.45, color: _inkSoft),
          ),
        ),
      ],
    ),
  );

  /// الخلفية والصوت: تلات تبويبات (الأصوات المحيطة / الصور / الفيديو).
  void _showThemeSheet() {
    // 0 أصوات، 1 صور، 2 فيديو. يفتح على نوع الخلفية الحالية.
    var tab = AppState.bgById(AppState.bgId.value).video != null ? 2 : 1;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      isScrollControlled: true,
      builder: (context) => GlassFrozen(child: StatefulBuilder(
        builder: (context, setSheet) => GlassSheet(
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'عِش الأجواء',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'اصنع أجواءً تساعدك على قراءة كلمة الله والاستماع إليها والتأمل فيها، في لحظات من السلام والهدوء.',
                      style: TextStyle(fontSize: 12.5, color: Colors.white70),
                    ),
                    const SizedBox(height: 14),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Row(
                        children: [
                          _sheetTab(
                            'الأصوات المحيطة',
                            Icons.spa_outlined,
                            tab == 0,
                            () => setSheet(() => tab = 0),
                          ),
                          const SizedBox(width: 8),
                          _sheetTab(
                            'الصور',
                            Icons.image_outlined,
                            tab == 1,
                            () => setSheet(() => tab = 1),
                          ),
                          const SizedBox(width: 8),
                          _sheetTab(
                            'المشاهد المرئية',
                            Icons.play_circle_outline,
                            tab == 2,
                            () => setSheet(() => tab = 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (tab == 0) ...[
                      _ambientIntro(),
                      ValueListenableBuilder<String>(
                        valueListenable: AppState.ambientId,
                        builder: (context, sel, _) => SizedBox(
                          width: double.infinity,
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Wrap(
                              alignment: WrapAlignment.spaceEvenly,
                              spacing: 10,
                              runSpacing: 18,
                              children: [
                                _ambientCell(
                                  'none',
                                  'بدون',
                                  sel,
                                  () => _pickAmbient('none'),
                                ),
                                for (final a in AppState.ambients)
                                  _ambientCell(
                                    a.id,
                                    a.label,
                                    sel,
                                    () => _pickAmbient(a.id),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'مستوى الأصوات المحيطة',
                            style: TextStyle(fontSize: 13, color: _inkStrong),
                          ),
                          Expanded(
                            child: ValueListenableBuilder<double>(
                              valueListenable: AppState.ambientVolume,
                              // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                              builder: (context, v, _) => Slider(
                                value: v,
                                activeColor: accentNow(),
                                onChanged: (nv) {
                                  AppState.setVolume(nv);
                                  AmbientEngine.instance.setVolume(nv);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      if (tab == 2) _visualBgIntro(),
                      BgPicker(
                        key: ValueKey('bg$tab'),
                        videos: tab == 2,
                        onPick: () {},
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      )),
    ).whenComplete(() {
      // لو القراءة مش شغالة، وقّف معاينة الأصوات المحيطة مع قفل اللوحة.
      if (!_playing) AmbientEngine.instance.pause();
    });
  }

  Widget _dimChip(
    String label,
    bool on,
    VoidCallback tap, {
    bool enabled = true,
  }) {
    return Expanded(
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: NxPressable(glass: true, selected: on, borderRadius: BorderRadius.circular(12), 
          onTap: enabled ? tap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 38,
            alignment: Alignment.center,
            decoration: glassStrip(BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: on
                  ? accentNow().withValues(alpha: 0.22)
                  : Colors.transparent,
              border: Border.all(
                color: on ? accentNow() : _hairline,
                width: on ? 1.5 : 1,
              ),
            )),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: on ? _inkStrong : _inkSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// تغميق الخلفية: مستوى (بدون/خفيف/متوسط/قوي) ولون (أسود/كحلي). مش متاح على الخلفيات الفاتحة.
  Widget _bgDimControls() {
    final light = AppState.bgById(AppState.bgId.value).light;
    return ValueListenableBuilder<int>(
      valueListenable: AppState.bgDim,
      builder: (context, dim, _) => ValueListenableBuilder<int>(
        valueListenable: AppState.bgTint,
        builder: (context, tint, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تغميق الخلفية',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: _inkStrong,
              ),
            ),
            if (light) ...[
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 2, end: 2),
                child: Text(
                  'الخلفية دي فاتحة والنص عليها غامق، فالتعميق مش متاح',
                  style: TextStyle(fontSize: 12, height: 1.4, color: _inkSoft),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final e in const [
                        (0, 'بدون'),
                        (1, 'خفيف'),
                        (2, 'متوسط'),
                        (3, 'قوي'),
                      ]) ...[
                        if (e.$1 > 0) const SizedBox(width: 8),
                        _dimChip(
                          e.$2,
                          dim == e.$1,
                          () => AppState.setBgDim(e.$1),
                          enabled: !light,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _dimChip(
                        'أسود',
                        tint == 0,
                        () => AppState.setBgTint(0),
                        enabled: !light && dim > 0,
                      ),
                      const SizedBox(width: 8),
                      _dimChip(
                        'كحلي',
                        tint == 1,
                        () => AppState.setBgTint(1),
                        enabled: !light && dim > 0,
                      ),
                      const Expanded(flex: 2, child: SizedBox()),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _displayOption(
    String title,
    String sub,
    IconData icon,
    bool on,
    VoidCallback? tap,
  ) {
    return Opacity(
      opacity: tap == null ? 0.5 : 1,
      child: NxPressable(glass: true, selected: on, borderRadius: BorderRadius.circular(14), 
        onTap: tap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: glassStrip(BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: on
                ? accentNow().withValues(alpha: 0.18)
                : Colors.white.withValues(alpha: 0.06),
            border: Border.all(
              color: on ? accentNow() : _hairline,
              width: on ? 1.5 : 1,
            ),
          )),
          child: Row(
            children: [
              Icon(icon, size: 24, color: on ? accentNow() : _inkSoft),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _inkStrong,
                      ),
                    ),
                    Text(
                      sub,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: _inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              if (on)
                Icon(Icons.check_circle_rounded, size: 20, color: accentNow()),
            ],
          ),
        ),
      ),
    );
  }

  /// خيارات القراءة كلها في لوحة واحدة من تحت: العرض / الخط / الخلفية / الأصوات المحيطة.
  void _showReadingOptions({int initialTab = 0}) {
    var tab = initialTab;
    var vids = AppState.bgById(AppState.bgId.value).video != null;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          final screenH = MediaQuery.of(context).size.height;
          final bgTab = tab == 2;
          // تبويب الخلفية: لوحة قصيرة تحت والقراءة فوقها لايف بالعرض الكامل.
          final panelH = bgTab ? screenH * 0.36 : screenH * 0.85;
          final panel = GlassSheet(
            light: _sheetLight,
            child: DefaultTextStyle.merge(
              style: TextStyle(color: _inkStrong),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: panelH),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Directionality(
                          textDirection: TextDirection.rtl,
                          child: Row(
                            children: [
                              _sheetTab(
                                'العرض',
                                Icons.chrome_reader_mode_outlined,
                                tab == 0,
                                () => setSheet(() => tab = 0),
                              ),
                              const SizedBox(width: 6),
                              _sheetTab(
                                'الخط',
                                Icons.text_fields,
                                tab == 1,
                                () => setSheet(() => tab = 1),
                              ),
                              const SizedBox(width: 6),
                              _sheetTab(
                                'الخلفية',
                                Icons.wallpaper_outlined,
                                tab == 2,
                                () => setSheet(() => tab = 2),
                              ),
                              const SizedBox(width: 6),
                              _sheetTab(
                                'الأصوات المحيطة',
                                Icons.spa_outlined,
                                tab == 3,
                                () => setSheet(() => tab = 3),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (tab == 0)
                                  AnimatedBuilder(
                                    animation: Listenable.merge([
                                      AppState.focusMode,
                                      AppState.paraMode,
                                    ]),
                                    builder: (context, _) {
                                      final focus = AppState.focusMode.value;
                                      final para = AppState.paraMode.value;
                                      return Column(
                                        children: [
                                          _displayOption(
                                            'النص كامل',
                                            'كل الآيات قدامك زي ما هي',
                                            Icons.view_agenda_outlined,
                                            !focus && !para,
                                            () {
                                              AppState.setParaMode(false);
                                              AppState.setFocusMode(false);
                                            },
                                          ),
                                          _displayOption(
                                            'فقرة فقرة',
                                            'فقرة واحدة في المرة، قلّب بينها بالسحب',
                                            Icons.view_carousel_outlined,
                                            para,
                                            () {
                                              AppState.setParaMode(true);
                                              AppState.setFocusMode(false);
                                            },
                                          ),
                                          _displayOption(
                                            'وضع التركيز',
                                            'النص يطلع لنص الشاشة ويتلاشى فوقه والخلفية تبان',
                                            Icons.center_focus_strong_outlined,
                                            focus,
                                            () {
                                              AppState.setFocusMode(true);
                                              AppState.setParaMode(false);
                                            },
                                          ),
                                        ],
                                      );
                                    },
                                  )
                                else if (tab == 1)
                                  ValueListenableBuilder<double>(
                                    valueListenable: AppState.fontScale,
                                    builder: (context, scale, _) => Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _fontFamilyPicker(
                                          () => setSheet(() {}),
                                        ),
                                        Text(
                                          'حجم الخط',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: _inkStrong,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            NxGlassIconButton(
                                              icon: Icon(
                                                Icons.remove_circle_outline,
                                                color: accentNow(),
                                              ),
                                              onPressed: () =>
                                                  AppState.setFontScale(
                                                    (scale - 0.1).clamp(
                                                      0.8,
                                                      1.8,
                                                    ),
                                                  ),
                                            ),
                                            Expanded(
                                              // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                                              child: Slider(
                                                value: scale,
                                                min: 0.8,
                                                max: 1.8,
                                                divisions: 10,
                                                activeColor: accentNow(),
                                                onChanged:
                                                    AppState.setFontScale,
                                              ),
                                            ),
                                            NxGlassIconButton(
                                              icon: Icon(
                                                Icons.add_circle_outline,
                                                color: accentNow(),
                                              ),
                                              onPressed: () =>
                                                  AppState.setFontScale(
                                                    (scale + 0.1).clamp(
                                                      0.8,
                                                      1.8,
                                                    ),
                                                  ),
                                            ),
                                          ],
                                        ),
                                        ValueListenableBuilder<int>(
                                          valueListenable:
                                              AppState.fontWeightStep,
                                          builder: (context, step, _) => Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'وَكَانَ يُوحَنَّا يَعْمَدُ فِي ٱلْبَرِّيَّةِ',
                                                style: TextStyle(
                                                  fontSize: 19 * scale,
                                                  fontWeight:
                                                      AppState.verseWeight,
                                                  height: 1.6,
                                                  fontFamily:
                                                      AppState.verseFontFamily,
                                                  color: _inkStrong,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Text(
                                                'سُمك الخط',
                                                style: TextStyle(
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: _inkStrong,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Directionality(
                                                textDirection:
                                                    TextDirection.rtl,
                                                child: Row(
                                                  children: [
                                                    for (final e in const [
                                                      (0, 'رفيع'),
                                                      (1, 'عادي'),
                                                      (2, 'سميك'),
                                                    ]) ...[
                                                      if (e.$1 > 0)
                                                        const SizedBox(
                                                          width: 8,
                                                        ),
                                                      Expanded(
                                                        child: NxPressable(glass: true, borderRadius: BorderRadius.circular(16), 
                                                          onTap: () =>
                                                              AppState.setFontWeightStep(
                                                                e.$1,
                                                              ),
                                                          child: AnimatedContainer(
                                                            duration:
                                                                const Duration(
                                                                  milliseconds:
                                                                      200,
                                                                ),
                                                            height: 42,
                                                            alignment: Alignment
                                                                .center,
                                                            decoration: glassStrip(BoxDecoration(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    12,
                                                                  ),
                                                              color:
                                                                  step == e.$1
                                                                  ? accentNow()
                                                                        .withValues(
                                                                          alpha:
                                                                              0.22,
                                                                        )
                                                                  : Colors
                                                                        .transparent,
                                                              border: Border.all(
                                                                color:
                                                                    step == e.$1
                                                                    ? accentNow()
                                                                    : _hairline,
                                                                width:
                                                                    step == e.$1
                                                                    ? 1.5
                                                                    : 1,
                                                              ),
                                                            )),
                                                            child: Text(
                                                              e.$2,
                                                              style: TextStyle(
                                                                fontSize: 15,
                                                                fontWeight:
                                                                    const [
                                                                      FontWeight
                                                                          .w400,
                                                                      FontWeight
                                                                          .w500,
                                                                      FontWeight
                                                                          .w700,
                                                                    ][e.$1],
                                                                color:
                                                                    step == e.$1
                                                                    ? _inkStrong
                                                                    : _inkSoft,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Divider(height: 24, color: _hairline),
                                        ValueListenableBuilder<bool>(
                                          valueListenable: AppState.tashkeel,
                                          builder: (context, on, _) => Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'التشكيل',
                                                      style: TextStyle(
                                                        fontSize: 15.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: _inkStrong,
                                                      ),
                                                    ),
                                                    Text(
                                                      on
                                                          ? 'النص بالتشكيل الكامل'
                                                          : 'النص من غير تشكيل',
                                                      style: TextStyle(
                                                        fontSize: 12.5,
                                                        color: _inkSoft,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              V3Switch(
                                                on: on,
                                                onTap: () => AppState.setTashkeel(!on),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (tab == 2) ...[
                                  Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: Row(
                                      children: [
                                        _sheetTab(
                                          'صور',
                                          Icons.image_outlined,
                                          !vids,
                                          () => setSheet(() => vids = false),
                                        ),
                                        const SizedBox(width: 8),
                                        _sheetTab(
                                          'المشاهد المرئية',
                                          Icons.play_circle_outline,
                                          vids,
                                          () => setSheet(() => vids = true),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  BgPicker(
                                    key: ValueKey('rbg$vids'),
                                    videos: vids,
                                    strip: true,
                                    onPick: () {},
                                  ),
                                  const SizedBox(height: 8),
                                  _bgDimControls(),
                                ] else ...[
                                  _liveHeader(),
                                  _ambientIntro(),
                                  ValueListenableBuilder<String>(
                                    valueListenable: AppState.ambientId,
                                    builder: (context, sel, _) => SizedBox(
                                      width: double.infinity,
                                      child: Directionality(
                                        textDirection: TextDirection.rtl,
                                        child: Wrap(
                                          alignment: WrapAlignment.spaceEvenly,
                                          spacing: 10,
                                          runSpacing: 18,
                                          children: [
                                            _ambientCell(
                                              'none',
                                              'بدون',
                                              sel,
                                              () => _pickAmbient('none'),
                                            ),
                                            for (final a in AppState.ambients)
                                              _ambientCell(
                                                a.id,
                                                a.label,
                                                sel,
                                                () => _pickAmbient(a.id),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Text(
                                        'مستوى الأصوات المحيطة',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: _inkStrong,
                                        ),
                                      ),
                                      Expanded(
                                        child: ValueListenableBuilder<double>(
                                          valueListenable:
                                              AppState.ambientVolume,
                                          // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                                          builder: (context, v, _) => Slider(
                                            value: v,
                                            activeColor: accentNow(),
                                            onChanged: (nv) {
                                              AppState.setVolume(nv);
                                              AmbientEngine.instance.setVolume(
                                                nv,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          if (!bgTab) return panel;
          return SizedBox(
            height: screenH,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Positioned(left: 0, right: 0, bottom: 0, child: panel),
              ],
            ),
          );
        },
      ),
    ).whenComplete(() {
      // لو القراءة مش شغالة، وقّف معاينة الأصوات المحيطة مع قفل اللوحة.
      if (!_playing) AmbientEngine.instance.pause();
    });
  }

  void _pickAmbient(String id) {
    AppState.setAmbient(id);
    if (id == 'none') {
      AmbientEngine.instance.stop();
    } else {
      // معاينة فورية حتى لو القراءة واقفة؛ لو الصوت لسه ما اشتغلش، المعاينة بتقف مع قفل اللوحة.
      AmbientEngine.instance.play(id);
    }
  }
}

/// اختيار الخلفية: تبويب صور / فيديو، وشبكة بوسترات ثابتة (الفيديو ما بيشتغلش جوه الشبكة).
/// لون النص الثاني جوه اللوحات الزجاجية، حسب خلفية القراءة (فاتحة ولا غامقة).
Color sheetInkSoft() => AppState.bgById(AppState.bgId.value).light
    ? const Color(0xFF071B3B)
    : Colors.white.withValues(alpha: 0.72);

/// معاينة فيديو صغيرة: لوب صامت قصير جوه مربع الاختيار (من غير صوت).
class _PreviewLoop extends StatefulWidget {
  final String asset;
  const _PreviewLoop({required this.asset});
  @override
  State<_PreviewLoop> createState() => _PreviewLoopState();
}

class _PreviewLoopState extends State<_PreviewLoop> {
  VideoPlayerController? _c;
  @override
  void initState() {
    super.initState();
    final c = VideoPlayerController.asset(
      widget.asset,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _c = c;
    c
        .initialize()
        .then((_) async {
          await c.setLooping(true);
          await c.setVolume(0);
          await c.play();
          if (mounted) setState(() {});
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null || !c.value.isInitialized) return const SizedBox.expand();
    // نفس قاعدة الخلفية: الارتفاع قد المربع، والعرض بيتقص من الجنبين، مفيش تمديد.
    return VideoFill(
      width: c.value.size.width,
      height: c.value.size.height,
      child: VideoPlayer(c),
    );
  }
}

/// للاختبارات والـ render فقط.
typedef BgPickerForTest = BgPicker;


/// بيبلّغ بارتفاع أول ابن ليه بعد التخطيط، عشان مساحة النص تحت تتحجز
/// بارتفاع المشغل الحقيقي مش برقم متوقع.
class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, required Widget super.child});
  final ValueChanged<Size> onChange;
  @override
  RenderObject createRenderObject(BuildContext context) => _MeasureSizeRender(onChange);
  @override
  void updateRenderObject(BuildContext context, _MeasureSizeRender ro) =>
      ro.onChange = onChange;
}

class _MeasureSizeRender extends RenderProxyBox {
  _MeasureSizeRender(this.onChange);
  ValueChanged<Size> onChange;
  Size? _old;
  @override
  void performLayout() {
    super.performLayout();
    final s = size;
    if (_old == s) return;
    _old = s;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(s));
  }
}
