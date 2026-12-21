import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_state.dart';
import '../../content/agpeya_content.dart';
import '../../content/local_content.dart';
import '../../content/models.dart' show ContentSection;
import '../../content/registry.dart';
import '../../content/agpeya_sentences.dart'
    show AgpeyaSentenceBlocks, agpeyaSentences;
import '../../hosted_audio.dart' show agpeyaUrlFor, kAgpeyaReaderSlug;
import '../../offline.dart';
import '../../agpeya_player.dart';
import '../../audio.dart';
import 'font_sheet_v3.dart';
import 'reader_tools_v3.dart';
import 'kyrie_v3.dart';
import 'v3.dart';

/// قراءة ساعة من الأجبية في الشكل الجديد: فهرس أجزاء الساعة فوق (كل مزمور
/// بند لوحده، وبعده الإنجيل، وبعده باقي الأجزاء)، والنص تحت، وزرار «التالي».
/// الفهرس بيعلّم الجزء اللي واقف فيه، والضغط على أي بند يوديه على طول.
class V3AgpeyaReadPage extends StatefulWidget {
  const V3AgpeyaReadPage(
      {super.key,
      required this.entryId,
      required this.title,
      this.startSection = 0,
      this.moduleId = '',
      this.autoplay = false});

  final String entryId;
  final String title;

  /// موديول المحتوى (psalmody/khulagy) لو المحتوى محلي مش أجبية.
  final String moduleId;

  /// بند البداية (مثلًا المستخدم دوس على صف «المزمور ٥٠» في شاشة الأجبية).
  final int startSection;

  /// يبدأ الصوت لوحده أول ما الصفحة تفتح — بيتحدد لما التطبيق ينقل
  /// للي بعدها لوحده بعد ما التسجيل يخلص.
  final bool autoplay;

  @override
  State<V3AgpeyaReadPage> createState() => _V3AgpeyaReadPageState();
}

class _V3AgpeyaReadPageState extends State<V3AgpeyaReadPage> {
  List<ContentSection> _sections = const [];
  int _i = 0;
  bool _loading = true;

  /// الفقرة المحددة في الجزء الحالي (بالضغط المطوّل، زي تحديد الآية في
  /// قارئ الإنجيل). null = مفيش تحديد.
  int? _sel;
  final _scroll = ScrollController();
  final _indexScroll = ScrollController();

  /// محمّل على الجهاز؟ (null = لسه بيتفحص)
  bool? _offline;

  /// مفتاح موضع القراءة (الساعة + السكرول) — بترجع لنفس المكان.
  String get _posKey => 'agpeya_read_${widget.moduleId}_${widget.entryId}';

  /// بدايات الأجزاء بالميلي ثانية: توقيتات مقاسة للساعة لو موجودة، وإلا
  /// تقدير بالتناسب مع طول نص كل جزء (بيتحسب أول ما تبقى مدة التسجيل معروفة).
  List<int>? _starts;

  /// الأجبية بس هي اللي ليها تسجيل؛ الإبصلمودية/الخولاجي محتوى محلي.
  bool get _audioOn => widget.moduleId.isEmpty;

  /// الساعة دي هي اللي المشغل شغال عليها؟
  ///
  /// `AgpeyaPlayer.isThis` بتقارن الـentryId بالحرف، وده بيفشل لو التشغيل بدأ
  /// من مكان تاني (قايمة الأجبية أو صفحة المشغل) بـentryId مختلف للجزء
  /// نفسه — وساعتها الشاشة كانت مابتعرفش إن الصوت بتاعها، فمافيش تقدم
  /// تلقائي مع إن الصوت شغال (شكوى ماركو ٢١/١٢). بنسامح كمان لو الرابط
  /// اللي في المشغل هو نفسه رابط الساعة والقارئ الحاليين.
  bool get _mine {
    if (_p.isThis(widget.entryId)) return true;
    final u = _p.url.value;
    return u != null && _url != null && u == _url;
  }

  AgpeyaPlayer get _p => AgpeyaPlayer.instance;

  String get _reader {
    final n = _p.readerName;
    if (n.isNotEmpty && kAgpeyaReaderSlug.containsKey(n)) return n;
    return kAgpeyaReaderSlug.keys.first;
  }

  String? get _url => agpeyaUrlFor(_reader, widget.entryId);

  void _syncStarts() {
    if (!_audioOn || _sections.isEmpty) return;
    // (المنطق تحت) التوقيتات المقاسة للجمل: بداية كل جزء = بداية أول جملة فيه،
    // والجمل اللي توقيتها ناقص (-1) بتتملى من الجيران بالتناسب مع طول النص،
    // بدل ما نرمي الخريطة كلها ونرجع للتقدير.
    // ١) توقيتات مقاسة للجمل مربوطة بالتسجيل الشغال: بناخد بداية أول جملة
    //    في كل جزء، فالتظليل يمشي على التسجيل الحقيقي.
    final url = _mine ? (_p.url.value ?? '') : (_url ?? '');
    final blocks = AgpeyaTimings.blockStartsFor(widget.entryId, url);
    final offs = AgpeyaSentenceBlocks.of(_sections).sectionOffsets;
    if (blocks != null && offs.length == _sections.length && offs.isNotEmpty) {
      final raw = <int?>[
        for (final o in offs)
          (o >= 0 && o < blocks.length && blocks[o] >= 0) ? blocks[o] : null
      ];
      if (raw.any((e) => e != null)) {
        final out = <int>[];
        for (var i = 0; i < raw.length; i++) {
          final v = raw[i];
          if (v != null) {
            out.add(v);
            continue;
          }
          int? prev;
          int? next;
          var prevI = -1;
          var nextI = -1;
          for (var j = i - 1; j >= 0; j--) {
            if (raw[j] != null) {
              prev = raw[j];
              prevI = j;
              break;
            }
          }
          for (var j = i + 1; j < raw.length; j++) {
            if (raw[j] != null) {
              next = raw[j];
              nextI = j;
              break;
            }
          }
          if (prev != null && next != null && nextI > prevI) {
            final f = (i - prevI) / (nextI - prevI);
            out.add((prev + (next - prev) * f).round());
          } else if (prev != null) {
            out.add(prev);
          } else {
            out.add(next ?? 0);
          }
        }
        for (var i = 1; i < out.length; i++) {
          if (out[i] < out[i - 1]) out[i] = out[i - 1];
        }
        _starts = out;
        return;
      }
    }
    // ٢) مفيش قياسات: تقدير بالتناسب مع طول نص كل جزء (بيحتاج مدة التسجيل).
    final dur = _mine ? _p.duration.value.inMilliseconds : 0;
    _starts = AgpeyaTimings.estimateStarts(
        [for (final s in _sections) s.paragraphs.join().length], dur);
  }

  /// الجزء المعروض هو نفسه اللي الصوت واقف فيه؟
  bool get _playingHere =>
      _audioOn && _mine && _p.playing.value;

  /// الصوت بيتحرك → الشاشة تروح للجزء اللي الصوت واقف فيه.
  void _onPlayer() {
    if (!mounted || !_audioOn) return;
    if (!_mine) return;
    if (!_p.playing.value) {
      setState(() {}); // وقف الصوت: نشيل تظليل الجزء
      return;
    }
    if (_starts == null) _syncStarts();
    final st = _starts;
    if (st == null) return;
    final idx = AgpeyaTimings.indexIn(st, _p.position.value.inMilliseconds);
    if (idx < 0 || idx >= _sections.length || idx == _i) return;
    setState(() => _i = idx);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  static String _mmss(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// تشغيل/إيقاف الساعة من جوه القراءة، والبداية من الجزء المعروض.
  ///
  /// [fromMs] بيتحدد لما المستخدم يدوس على سطر معيّن: التشغيل يبدأ من السطر
  /// ده بالظبط (زي الدوس على آية في قارئ الإنجيل). ولو الساعة نفسها محمّلة
  /// والزرار دُوس عادي، بنكمّل من الجزء اللي على الشاشة مش من الموضع القديم.
  Future<void> _playPause({int? fromMs}) async {
    final mine = _mine;
    if (mine && _p.playing.value && fromMs == null) {
      await _p.audio.pause();
      return;
    }
    if (mine) {
      // الساعة دي محمّلة: ننقل الصوت للموضع المطلوب (السطر أو الجزء اللي
      // على الشاشة) ونكمّل من غير ما نعيد التحميل.
      final ms = fromMs ?? await _screenSectionMs();
      if (ms != null && ms > 0) {
        _p.startAtMs = ms;
        await _p.seekTo(Duration(milliseconds: ms));
      }
      if (!_p.playing.value) await _p.audio.play();
      return;
    }
    final url = _url;
    if (url == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('مفيش تسجيل للساعة دي بصوت $_reader')));
      return;
    }
    await AgpeyaTimings.load();
    _syncStarts();
    final st = _starts;
    _p.readerName = _reader;
    _p.links[widget.entryId] = url;
    _p.startAtMs = fromMs ??
        ((st != null && _i > 0 && _i < st.length) ? st[_i] : null);
    await _p.toggle(link: url, entry: widget.entryId, name: widget.title);
    _syncStarts();
    // مدة التسجيل مابتبقاش معروفة غير بعد التحميل، وقبلها مفيش بدايات
    // محسوبة فالصوت كان بيرجع لأول الصلاة (شكوى ماركو ١٨/١٢). بعد التشغيل
    // بنحسب البدایات تاني وننقل الصوت للجزء اللي المستخدم واقف عليه.
    // (لو المستخدم داس على سطر معيّن، _start هي اللي نقلت الصوت للسطر ده
    //  ومالهاش لازمة نتنيّقل تاني لبداية الجزء.)
    if (fromMs == null) unawaited(_seekToCurrentSection());
  }

  /// بداية الجزء اللي على الشاشة (ms) — null لو التوقيتات مش معروفة.
  Future<int?> _screenSectionMs() async {
    await AgpeyaTimings.load();
    _syncStarts();
    final st = _starts;
    if (st == null || _i < 0 || _i >= st.length) return null;
    final t = st[_i];
    return t > 0 ? t : null;
  }

  /// بداية السطر [para] في الجزء [sec] (ms) — من التوقيتات المقاسة لو
  /// موجودة، وإلا من تقدير الأجزاء. null = مفيش توقيت معروف.
  Future<int?> _msOfParagraph(int sec, int para) async {
    if (sec < 0 || sec >= _sections.length) return null;
    final ps = _sections[sec].paragraphs;
    if (para < 0 || para >= ps.length) return null;
    await AgpeyaTimings.load();
    _syncStarts();
    final blocks = AgpeyaSentenceBlocks.of(_sections);
    if (blocks.sectionOffsets.length != _sections.length) return null;
    var k = blocks.sectionOffsets[sec];
    for (var p = 0; p < para; p++) {
      k += agpeyaSentences(ps[p]).length;
    }
    final st = _starts;
    if (st != null && k >= 0 && k < st.length && st[k] > 0) return st[k];
    // المدة لسه مش معروفة (قبل أول تشغيل): التوقيت المقاس للبلوك مباشرة.
    final url = _mine ? (_p.url.value ?? '') : (_url ?? '');
    final measured = AgpeyaTimings.blockStartsFor(widget.entryId, url);
    if (measured != null && k >= 0 && k < measured.length && measured[k] >= 0) {
      return measured[k];
    }
    return null;
  }

  /// الدوس على سطر: الصوت يقرأ من السطر ده (زي قارئ الإنجيل).
  Future<void> _tapParagraph(int para) async {
    final ms = await _msOfParagraph(_i, para);
    if (ms == null || ms <= 0) {
      if (mounted && _sel != null) setState(() => _sel = null);
      return;
    }
    if (mounted && _sel != null) setState(() => _sel = null);
    await _playPause(fromMs: ms);
  }

  /// ينقل الصوت لجزء الشاشة الحالي بعد ما تبقى مدة التسجيل معروفة.
  Future<void> _seekToCurrentSection() async {
    if (!_audioOn || _i <= 0) return;
    final want = _i;
    for (var t = 0; t < 40; t++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      if (!_mine) return;
      _syncStarts();
      final st = _starts;
      final dur = _p.duration.value.inMilliseconds;
      if (st == null || st.length <= want || dur <= 0) continue;
      final target = st[want];
      if (target <= 0) return;
      final cur = _p.position.value.inMilliseconds;
      // لو الصوت لسه في أول الصلاة أو بعيد عن الجزء المطلوب، ننقله.
      if (cur < target - 1500 || cur > target + 30000) {
        await _p.audio.seek(Duration(milliseconds: target));
        // الشاشة والتظليل يمشوا مع الصوت من أول لحظة.
        _p.position.value = Duration(milliseconds: target);
      }
      return;
    }
  }

  @override
  void initState() {
    super.initState();
    _p.position.addListener(_onPlayer);
    _p.playing.addListener(_onPlayer);
    _p.finished.addListener(_onFinished);
    _load();
  }

  /// تسجيل الساعة خلص: ننقل للساعة اللي بعدها ونكمّل لوحدنا لحد آخر
  /// الصلاة (ماركو ٢١/١٢: «لما المزمور يخلص صوت، ينتقل أوتوماتيك
  /// للمزمور اللي بعده — ويكمّل لنهاية الصلاة»).
  void _onFinished() {
    if (!mounted || !_audioOn) return;
    if (_p.entryId.value != widget.entryId) return;
    final entries = ContentRegistry.byId('agpeya').entries;
    final at = entries.indexWhere((e) => e.id == widget.entryId);
    if (at < 0 || at + 1 >= entries.length) return; // آخر الصلاة: نقف هنا.
    final next = entries[at + 1];
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => V3AgpeyaReadPage(
            entryId: next.id, title: next.title, autoplay: true)));
  }

  void _saveScroll() {
    if (!_scroll.hasClients) return;
    AppState.prefs.setDouble('${_posKey}_off', _scroll.offset);
  }

  @override
  void dispose() {
    _saveScroll();
    _p.position.removeListener(_onPlayer);
    _p.playing.removeListener(_onPlayer);
    _p.finished.removeListener(_onFinished);
    _scroll.dispose();
    _indexScroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    // محتوى محلي (إبصلمودية/خولاجي) أو أجبية — نفس الشكل في الحالتين.
    final mid = widget.moduleId;
    final secs = (mid.isNotEmpty && LocalContent.has(mid)
            ? await LocalContent.sections(mid, widget.entryId)
            : await AgpeyaContent.sections(widget.entryId)) ??
        const <ContentSection>[];
    if (!mounted) return;
    setState(() {
      _sections = secs;
      _loading = false;
      if (widget.startSection > 0 && widget.startSection < secs.length) {
        _i = widget.startSection;
      } else if (secs.isNotEmpty) {
        // رجوع لنفس الساعة: نفس الجزء اللي كان مفتوح.
        final saved = AppState.prefs.getInt(_posKey) ?? 0;
        if (saved > 0 && saved < secs.length) _i = saved;
      }
    });
    if (_audioOn) {
      await AgpeyaTimings.load();
      _syncStarts();
      await _refreshOffline();
    }
    // نرجع لنفس موضع السكرول اللي كان مفتوح.
    final off = AppState.prefs.getDouble('${_posKey}_off') ?? 0;
    if (off > 0 && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.jumpTo(off.clamp(0.0, _scroll.position.maxScrollExtent));
        }
      });
    }
    // وصلنا هنا من الانتقال الأوتوماتيك بعد ما اللي قبلها خلص: نكمّل صوت.
    if (widget.autoplay && _audioOn && mounted) {
      await _playPause();
    }
  }

  Future<void> _refreshOffline() async {
    final url = _url;
    if (url == null || !OfflineStore.allowed(url)) return;
    final f = await OfflineStore.existing(url);
    if (mounted) setState(() => _offline = f != null);
    // نفس العلم عند المشغل، عشان toggle تعرف تبدأ بـdownload:true لو
    // الساعة متحمّلة أصلًا (ماركو ٢١/١٢).
    await _p.probe(url);
  }

  /// تنزيل الساعة للاستماع أوفلاين — نفس سلوك زرار القارئ.
  Future<void> _toggleDownload() async {
    final url = _url;
    if (url == null) return;
    if (_offline == true) {
      await OfflineStore.delete(url);
      if (!mounted) return;
      setState(() => _offline = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('اتمسح التحميل')));
      return;
    }
    final ok = await OfflineStore.download(url);
    if (!mounted) return;
    setState(() => _offline = ok);
    if (ok) {
      // المشغل لازم يعرف إن الملف بقى على الجهاز (localLinks)، وإلا بيفضل
      // في وضع البث. ولو هو واقف على نفس الرابط بنقفله عشان التشغيل الجاي
      // يقرأ من الديسك (ماركو ٢١/١٢).
      await _p.probe(url);
      if (_p.url.value == url) await _p.audio.stop();
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok ? 'اتحمّل للاستماع أوفلاين' : 'فشل التحميل، جرّب تاني')));
  }

  void _goTo(int i) {
    if (i < 0 || i >= _sections.length || i == _i) return;
    // الصوت يتبع الشاشة: لو ساعة الأجبية دي هي الشغالة، بننقل الصوت لبداية
    // الجزء الجديد ونكمّل. قبل كده كان بيوقف خالص، والتشغيل بعدها كان
    // بيرجع لأول الساعة (ماركو ٢١/١٢).
    final mine = _mine;
    if (!mine) {
      // صوت تاني شغال (ساعة تانية أو قارئ الإنجيل): يفضل يقف زي الأول.
      AgpeyaPlayer.instance.stopForOther();
      ReaderAudio.instance.stop();
    }
    setState(() {
      _i = i;
      _sel = null;
    });
    AppState.prefs.setInt(_posKey, i);
    AppState.prefs.setDouble('${_posKey}_off', 0);
    if (mine) _seekAudioToSection(i);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    // الفهرس بيتزحزح عشان البند الحالي يبقى باين.
    if (_indexScroll.hasClients) {
      final w = _indexScroll.position.viewportDimension;
      _indexScroll.animateTo(
        (i * 96.0 - w / 2).clamp(0.0, _indexScroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  /// ينقل صوت الأجبية لبداية الجزء اللي على الشاشة، من غير ما يقف:
  /// الشاشة بتنقل والصوت بيكمل من الجزء الجديد. ولو الصوت واقف، الموضع
  /// بيتسجّل عشان التشغيل الجاي يبدأ من الجزء ده.
  void _seekAudioToSection(int i) {
    if (_starts == null) _syncStarts();
    final st = _starts;
    if (st == null || i < 0 || i >= st.length) return;
    final target = st[i];
    if (target <= 0) return;
    final cur = _p.position.value.inMilliseconds;
    if (AgpeyaTimings.indexIn(st, cur) == i) return;
    _p.startAtMs = target;
    unawaited(_p.seekTo(Duration(milliseconds: target)));
  }

  /// نص الفقرة المحددة (أو null لو مفيش تحديد).
  String? get _selText {
    final k = _sel;
    if (k == null || _i < 0 || _i >= _sections.length) return null;
    final ps = _sections[_i].paragraphs;
    if (k < 0 || k >= ps.length) return null;
    final t = tidyPunct(ps[k]).trim();
    return t.isEmpty ? null : t;
  }

  void _copySel() {
    final t = _selText;
    if (t == null) return;
    Clipboard.setData(ClipboardData(text: t));
    setState(() => _sel = null);
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتنسخ النص'), duration: Duration(seconds: 2)));
  }

  void _shareSel() {
    final t = _selText;
    if (t == null) return;
    setState(() => _sel = null);
    SharePlus.instance.share(ShareParams(text: t));
  }

  /// زرار في شريط التحديد (أيقونة + ليبل).
  Widget _selBtn(String label, IconData icon, VoidCallback onTap) =>
      V3Pressable(
        radius: 12,
        onTap: onTap,
        builder: (pressed) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: pressed ? V3.cyan : V3.ink),
            const SizedBox(width: 5),
            Text(label,
                style: V3.ui(11.5, FontWeight.w700,
                    pressed ? V3.cyan : V3.ink)),
          ]),
        ),
      );

  /// عنوان مختصر للبند في الفهرس: «المزمور ٥٠» بدل «المزمور الخمسون».
  String _short(ContentSection s) {
    final t = s.title.trim();
    return t.isEmpty ? 'جزء' : t;
  }

  /// فهرس الساعة: قايمة عمودية في شيت، البند الحالي معلّم.
  Future<void> _openIndex(BuildContext context, int total) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      // الصفحة اللي ورا الشيت بتتغمّق، فالشيت مايبقاش واقف فوق نص مقروء
      // (ماركو ٢١/١٢).
      barrierColor: Colors.black.withValues(alpha: 0.62),
      isScrollControlled: true,
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: const Color(0xFF07080A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.7),
            child: Material(
              type: MaterialType.transparency,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  const V3PillHead(title: 'فهرس الساعة', sub: 'اضغط على أي جزء'),
                  const Spacer(),
                  Text(ltr('${_i + 1} / $total'),
                      style: V3.ui(12, FontWeight.w700, V3.cyan)),
                ]),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: total,
                    separatorBuilder: (_, __) => const SizedBox.shrink(),
                    itemBuilder: (_, i) {
                      final on = i == _i;
                      return V3Pressable(
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          _goTo(i);
                        },
                        builder: (p) => V3ListRow(
                          pressed: p,
                          selected: on,
                          showDivider: i != total - 1,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          child: Row(children: [
                            Text(isolateDigits('${i + 1}'),
                                style: V3.ui(11, FontWeight.w700,
                                    on ? V3.cyan : V3.ink3)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(_short(_sections[i]),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(12.5,
                                      on ? FontWeight.w700 : FontWeight.w500,
                                      on ? V3.cyan : V3.ink)),
                            ),
                            if (on)
                              const Icon(Icons.play_arrow_rounded,
                                  size: 16, color: V3.cyan),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _sections.length;
    final cur = total == 0 ? null : _sections[_i];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(0)),
              child: Column(children: [
                // سطر ١: رجوع + عنوان الساعة في النص
                Row(children: [
                  V3Pressable(
                    onTap: () => Navigator.maybePop(context),
                    builder: (p) => V3GlassBox(
                      width: 36,
                      height: V3.h(36),
                      alignment: Alignment.center,
                      decoration: V3Claude.shell(radius: 18, pressed: p),
                      child: Icon(Icons.chevron_left_rounded,
                          size: 22, color: V3.cyan),
                    ),
                  ),
                  const Spacer(),
                  V3PillHead(
                    title: widget.title,
                    // ماركو ٢١/١٢: العدّاد («جزء ٥ من ٣٨») بيتشال من الهيدر،
                    // ويفضل اسم البند بس. التنقّل زي ما هو.
                    sub: _loading || total == 0
                        ? 'بيتحمّل…'
                        : _short(_sections[_i]),
                    sound: true,
                  ),
                  const Spacer(),
                  const SizedBox(width: 36),
                ]),
                const SizedBox(height: 8),
                // سطر ٢: أدوات القراءة (الفهرس/الخط/الحجم) — بتلف لو ضاقت.
                Wrap(spacing: 6, runSpacing: 6, children: [
                  V3Claude(
                    text: 'الفهرس',
                    icon: Icons.list_rounded,
                    height: V3.h(34),
                    fontSize: 11.5,
                    onTap: total == 0 ? null : () => _openIndex(context, total),
                  ),
                  // الخط والحجم من جوه الأجبية كمان (قرار ماركو ١٨/١٢).
                  V3Claude(
                    text: 'الخط',
                    icon: Icons.text_fields_rounded,
                    height: V3.h(34),
                    fontSize: 11.5,
                    onTap: () => showV3FontSheet(context),
                  ),
                  V3Claude(
                    text: 'الحجم',
                    icon: Icons.format_size_rounded,
                    height: V3.h(34),
                    fontSize: 11.5,
                    onTap: () => showV3SizeSheet(context),
                  ),
                ]),
                const SizedBox(height: 6),
                Row(children: [
                  Flexible(
                    child: Text(
                        total == 0 ? '' : _short(_sections[_i]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: V3.ui(11.5, FontWeight.w700, V3.cyan)),
                  ),
                  const Spacer(),
                ]),
              ]),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(color: V3.cyan, strokeWidth: 2))
                  : cur == null
                      ? Center(
                          child: Text('مفيش أجزاء للساعة دي',
                              style: V3.ui(12.5, FontWeight.w500, V3.ink3)))
                      // السحب الأفقي بين البنود اتشال (ماركو ١٨/١٢): التنقّل بزرار
                      // «السابق»/«التالي» بس.
                      : LayoutBuilder(builder: (context, box) =>
                          SingleChildScrollView(
                          controller: _scroll,
                          padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(0), V3.h(18), V3.h(16)),
                          child: ConstrainedBox(
                            // الكارت بيملا الشاشة حتى لو النص قصير.
                            constraints: BoxConstraints(minHeight: box.maxHeight - 16),
                            child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                            Container(
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                              // الكارت بيملا المساحة المتاحة — مفيش فراغ ميت تحته.
                              constraints:
                                  BoxConstraints(minHeight: box.maxHeight - 16),
                              decoration: _playingHere
                                  ? V3.card(strong: true).copyWith(
                                      border: Border.all(
                                          color: V3.cyan.withValues(alpha: 0.55)))
                                  : V3.card(strong: true),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(cur.title,
                                      style: V3.ui(17, FontWeight.w800, V3.ink)),
                                  const SizedBox(height: 10),
                                  // كل سطر: دوسة = يقرأ من عنده، ضغطة مطوّلة =
                                  // تحديد السطر (زي الآية في قارئ الإنجيل).
                                  for (var pi = 0;
                                      pi < cur.paragraphs.length;
                                      pi++)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: V3Pressable(
                                        radius: 10,
                                        onTap: () => _tapParagraph(pi),
                                        onLongPress: () =>
                                            setState(() => _sel = pi),
                                        builder: (pressed) => AnimatedContainer(
                                          duration: const Duration(
                                              milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _sel == pi
                                                ? V3.cyan.withValues(alpha: 0.16)
                                                : Colors.transparent,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                              color: _sel == pi
                                                  ? V3.cyan
                                                      .withValues(alpha: 0.85)
                                                  : pressed
                                                      ? V3.veil(0.82)
                                                      : Colors.transparent,
                                              width: _sel == pi ? 1.4 : 1.0,
                                            ),
                                          ),
                                          child: Text(
                                            tidyPunct(cur.paragraphs[pi]),
                                            textDirection: TextDirection.rtl,
                                            textAlign: TextAlign.start,
                                            style: TextStyle(
                                              fontFamily:
                                                  AppState.verseFontFamily,
                                              fontSize: (21 *
                                                      AppState.fontScale.value)
                                                  .clamp(13.0, 34.0),
                                              fontWeight: AppState.verseWeight,
                                              height: 1.85,
                                              color: V3.ink,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (cur.repeat > 0)
                                    V3KyrieCounter(
                                        total: cur.repeat, lines: cur.paragraphs),
                                ],
                              ),
                            ),
                          ]),
                          ),
                          ),
                        ),
            ),
            // شريط الصوت: تشغيل الساعة من جوه القراءة، والصفحة بتمشي مع الصوت.
            // بإطار واضح زي مشغل قارئ الإنجيل (ماركو ٢١/١٢).
            if (_audioOn && !_loading && total > 0)
              Padding(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(0), V3.h(18), V3.h(6)),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16), width: 1),
                  ),
                  child: AnimatedBuilder(
                  animation: Listenable.merge(
                      [_p.position, _p.playing, _p.duration, _p.entryId]),
                  builder: (context, _) {
                    final mine = _mine;
                    final playing = mine && _p.playing.value;
                    final pos = mine ? _p.position.value : Duration.zero;
                    final dur = mine ? _p.duration.value : Duration.zero;
                    final prog = dur.inMilliseconds == 0
                        ? 0.0
                        : (pos.inMilliseconds / dur.inMilliseconds)
                            .clamp(0.0, 1.0);
                    return Row(children: [
                      V3Pressable(
                        onTap: _playPause,
                        builder: (pressed) => V3GlassBox(
                          width: 40,
                          height: V3.h(40),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: playing
                                ? V3.cyan.withValues(alpha: 0.16)
                                : pressed
                                    ? Colors.white.withValues(alpha: 0.12)
                                    : Colors.white.withValues(alpha: 0.07),
                            border: Border.all(
                                color: playing
                                    ? V3.cyan
                                    : Colors.white.withValues(alpha: 0.14),
                                width: 1),
                          ),
                          child: Icon(
                              playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 22,
                              color: playing ? V3.cyan : V3.ink),
                        ),
                      ),
                      // تنزيل الساعة أوفلاين (نفس سلوك زرار القارئ).
                      if (_url != null && OfflineStore.allowed(_url!))
                        ValueListenableBuilder<double?>(
                          valueListenable: OfflineStore.progressOf(_url!),
                          builder: (context, dl, _) => Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: V3Pressable(
                              onTap: _toggleDownload,
                              builder: (pressed) => V3GlassBox(
                                height: V3.h(34),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(17),
                                  color: _offline == true
                                      ? V3.cyan.withValues(alpha: 0.16)
                                      : pressed
                                          ? Colors.white
                                              .withValues(alpha: 0.12)
                                          : Colors.white
                                              .withValues(alpha: 0.07),
                                  border: Border.all(
                                      color: _offline == true
                                          ? V3.cyan
                                          : Colors.white
                                              .withValues(alpha: 0.14),
                                      width: 1),
                                ),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                          dl != null
                                              ? Icons.downloading_rounded
                                              : (_offline == true
                                                  ? Icons.download_done_rounded
                                                  : Icons.download_rounded),
                                          size: 16,
                                          color: _offline == true
                                              ? V3.cyan
                                              : V3.ink2),
                                      const SizedBox(width: 6),
                                      Text(
                                          dl != null
                                              ? '${(dl * 100).round()}%'
                                              : (_offline == true
                                                  ? 'محمّل'
                                                  : 'تحميل'),
                                          style: V3.ui(
                                              11,
                                              FontWeight.w700,
                                              _offline == true
                                                  ? V3.cyan
                                                  : V3.ink2)),
                                    ]),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                                playing
                                    ? 'بيتقرأ: ${_short(_sections[_i])}'
                                    : 'اسمع الساعة والصفحة بتمشي مع الصوت',
                                maxLines: playing ? 1 : 2,
                                overflow: TextOverflow.ellipsis,
                                style: V3.ui(11,
                                    playing ? FontWeight.w700 : FontWeight.w500,
                                    playing ? V3.cyan : V3.ink3)),
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: prog,
                                minHeight: 3,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.10),
                                valueColor:
                                    const AlwaysStoppedAnimation(V3.cyan),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (dur.inMilliseconds > 0) ...[
                        const SizedBox(width: 8),
                        Text(ltr('${_mmss(pos)} / ${_mmss(dur)}'),
                            style: V3.ui(10.5, FontWeight.w600, V3.ink3)),
                      ],
                    ]);
                  },
                  ),
                ),
              ),
            // شريط التحديد: بيظهر بالضغط المطوّل على سطر (زي شريط الآية في
            // قارئ الإنجيل).
            if (_sel != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                    V3.h(18), V3.h(2), V3.h(18), V3.h(2)),
                child: V3GlassBox(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                  decoration: V3Claude.row(radius: 18),
                  child: Row(children: [
                    _selBtn('نسخ', Icons.copy_rounded, _copySel),
                    const SizedBox(width: 4),
                    _selBtn('مشاركة', Icons.ios_share_rounded, _shareSel),
                    const Spacer(),
                    Text('سطر ${ltr('${(_sel ?? 0) + 1}')}',
                        style: V3.ui(10.5, FontWeight.w700, V3.cyan)),
                    const SizedBox(width: 4),
                    V3Pressable(
                      onTap: () => setState(() => _sel = null),
                      builder: (pressed) => Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(Icons.close_rounded,
                            size: 17,
                            color: pressed ? V3.ink : V3.ink3),
                      ),
                    ),
                  ]),
                ),
              ),
            // التنقل بين الأجزاء — الحشو السفلي بياخد ارتفاع شريط النظام
            // الحقيقي، وإلا «التالي»/«السابق» بيقعدوا تحت شريط التنقل
            // (ماركو ٢١/١٢: زرار التالي كان مختفي خالص).
            Padding(
              padding: EdgeInsets.fromLTRB(
                  V3.h(18),
                  V3.h(4),
                  V3.h(18),
                  V3.h(8) + MediaQuery.viewPaddingOf(context).bottom),
              child: Row(children: [
                Expanded(
                  child: V3Claude(
                    text: 'السابق',
                    icon: Icons.chevron_left_rounded,
                    height: V3.h(44),
                    fill: true,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    onTap: _i > 0 ? () => _goTo(_i - 1) : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: V3Claude(
                    text: _i + 1 < total ? 'التالي' : 'خلصت الساعة',
                    icon: _i + 1 < total
                        ? Icons.chevron_right_rounded
                        : Icons.check_rounded,
                    height: V3.h(44),
                    fontSize: 12.5,
                    fill: true,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    on: true,
                    // آخر جزء: بنقفل الساعة ونرجع للمكان اللي جيت منه.
                    onTap: _i + 1 < total
                        ? () => _goTo(_i + 1)
                        : () => Navigator.maybePop(context),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
