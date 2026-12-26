import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../app_state.dart';
import '../../content/agpeya_content.dart';
import '../../content/local_content.dart';
import '../../content/models.dart' show ContentSection;
import '../../content/registry.dart';
import '../../hosted_audio.dart' show agpeyaUrlFor, kAgpeyaReaderSlug;
import '../../offline.dart';
import '../../agpeya_player.dart';
import '../../audio.dart';
import 'font_sheet_v3.dart';
import 'reader_tools_v3.dart';
import 'kyrie_v3.dart';
import 'options_sheet_v3.dart';
import 'player_bar_v3.dart';
import 'v3.dart';
import 'word_box.dart';

/// قراءة ساعة من الأجبية في الشكل الجديد: فهرس أجزاء الساعة فوق (كل مزمور
/// بند لوحده، وبعده الإنجيل، وبعده باقي الأجزاء)، والنص تحت، وزرار «التالي».
/// الفهرس بيعلّم الجزء اللي واقف فيه، والضغط على أي بند يوديه على طول.
class V3AgpeyaReadPage extends StatefulWidget {
  /// للرندرات بس: نسبة تظليل ثابتة (٠..١) عشان رندر التظليل من غير صوت.
  static double? debugSectionProgress;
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

  /// مفاتيح شيبس الأجزاء: بنسحب الشريط للشيب النشط عشان مايتقصش عند
  /// حرف الشاشة لما العنوان طويل (ملاحظة المراجع).
  final Map<int, GlobalKey> _chipKeys = {};

  void _revealActiveChip() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _chipKeys[_i]?.currentContext;
      if (c == null) return;
      Scrollable.ensureVisible(c,
          alignment: 0.5,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic);
    });
  }

  /// محمّل على الجهاز؟ (null = لسه بيتفحص)
  bool? _offline;

  /// مفتاح موضع القراءة (الساعة + السكرول) — بترجع لنفس المكان.
  String get _posKey => 'agpeya_read_${widget.moduleId}_${widget.entryId}';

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

  /// الصوت بيتغير (تشغيل/وقف): نعيد بناء الشاشة بس.
  /// مفيش متابعة ولا تظليل بيتبع الصوت في الأجبية (ماركو ٢١/١٢:
  /// «ارمي كل التوقيتات في الزبالة»).
  void _onPlayer() {
    if (!mounted || !_audioOn) return;
    if (!_mine) return;
    setState(() {});
  }

  static String _mmss(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  /// طول نص كل جزء متجمّع: `_cum[k]` = عدد حروف النص قبل الجزء k،
  /// و`_total` = حروف الساعة كلها. بيتحسبوا مرة واحدة بعد تحميل الأجزاء.
  List<int> _cum = const [0];
  int _total = 0;

  void _measure() {
    final c = <int>[0];
    var t = 0;
    for (final s in _sections) {
      for (final p in s.paragraphs) {
        t += p.length;
      }
      c.add(t);
    }
    _cum = c;
    _total = t;
  }

  /// نسبة اللي اتقرا من الجزء المعروض (0..1)، أو null لو الصوت مش شغال على
  /// الساعة دي. مفيش توقيتات مقاسة، فبنقسّم مدة الساعة على الأجزاء بنسبة طول
  /// نصها. التقدير ممكن يسبق القراءة الحقيقية أو يتأخر عنها، فبنثبّت المؤشر
  /// جوه الجزء المعروض بدل ما التلوين يختفي (ماركو ٢٣/١٢).
  double? get _sectionProgress {
    // للرندرات بس: نسبة ثابتة من غير تشغيل صوت حقيقي.
    final dbg = V3AgpeyaReadPage.debugSectionProgress;
    if (dbg != null) return dbg;
    if (!_audioOn || !_mine || _sections.isEmpty) return null;
    final dur = _p.duration.value.inMilliseconds;
    if (dur <= 0 || _total <= 0) return null;
    if (_i < 0 || _i + 1 >= _cum.length) return null;
    final f = (_p.position.value.inMilliseconds / dur).clamp(0.0, 1.0);
    final a = _cum[_i] / _total;
    final b = _cum[_i + 1] / _total;
    if (b <= a) return null;
    return ((f - a) / (b - a)).clamp(0.0, 1.0);
  }

  /// نسبة التظليل جوه فقرة واحدة من الجزء المعروض، أو null لو مفيش صوت على
  /// الجزء ده (فمافيش كلمة متلوّنة).
  double? _paraProgress(int pi) {
    final sp = _sectionProgress;
    if (sp == null) return null;
    final ps = _sections[_i].paragraphs;
    if (pi < 0 || pi >= ps.length) return null;
    var total = 0;
    for (final p in ps) {
      total += p.length;
    }
    if (total == 0) return null;
    var before = 0;
    for (var k = 0; k < pi; k++) {
      before += ps[k].length;
    }
    final a = before / total;
    final b = (before + ps[pi].length) / total;
    if (b <= a) return 0;
    return ((sp - a) / (b - a)).clamp(0.0, 1.0);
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
      // الساعة دي محمّلة: نكمّل من الموضع اللي الصوت واقف فيه.
      // مفيش نقل مبني على توقيتات (ماركو ٢١/١٢).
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
    _p.readerName = _reader;
    _p.links[widget.entryId] = url;
    // من غير أي seek: التسجيل يبدأ من أوله (ماركو ٢١/١٢).
    await _p.toggle(link: url, entry: widget.entryId, name: widget.title);
  }

  /// المشغل مطوي؟ (ماركو ٢٣/١٢: يتشال من نص الشاشة ويرجع بضغطة أو لما
  /// التشغيل يبدأ.)
  bool _playerCollapsed = false;

  @override
  void initState() {
    super.initState();
    _p.position.addListener(_onPlayer);
    _p.duration.addListener(_onPlayer);
    _p.playing.addListener(_onPlayer);
    // أول ما التشغيل يبدأ المشغل بيرجع يظهر لو كان مطوي (ماركو ٢٣/١٢).
    _p.playing.addListener(_expandOnPlay);
    _p.finished.addListener(_onFinished);
    // شكل التحديد من الإعدادات: أي تغيير يعيد بناء النص فورًا.
    AppState.syncStyle.addListener(_onPlayer);
    _load();
  }

  void _expandOnPlay() {
    if (!mounted || !_playerCollapsed) return;
    if (!_p.playing.value || _p.entryId.value != widget.entryId) return;
    setState(() => _playerCollapsed = false);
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
    Navigator.of(context).pushReplacement(v3Route<void>(context, V3AgpeyaReadPage(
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
    _p.duration.removeListener(_onPlayer);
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
      _measure();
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
    _revealActiveChip();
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

  /// يودّي الصوت لبداية الجزء [i] في الساعة الشغالة (ماركو ٢٣/١٢:
  /// «لما بدوس التالي الصلاة شغالة مع نفسها»). البداية بتتقدّر بنسبة طول نص
  /// الجزء من الساعة كلها — مفيش توقيتات مقاسة للتسجيلات. البث المباشر مالوش
  /// مدة، فمافيش تمرير فيه.
  Future<void> _seekToSection(int i) async {
    if (!_audioOn || !_mine) return;
    final ms = agpeyaSectionStartMs(
      cum: _cum,
      total: _total,
      i: i,
      durMs: _p.duration.value.inMilliseconds,
    );
    if (ms < 0) return;
    try {
      await _p.seekTo(Duration(milliseconds: ms));
    } catch (_) {
      // المشغل مش جاهز للتمرير (بث مباشر أو لسه بيتحمّل): الصفحة تتحرك
      // لوحدها والصوت يفضل زي ما هو.
    }
  }

  void _goTo(int i, {bool withAudio = false}) {
    if (i < 0 || i >= _sections.length || i == _i) return;
    // الدوس على شيب/بند في الفهرس بيغيّر اللي على الشاشة بس — الصوت مايتحركش
    // (ماركو ٢١/١٢: «الضغط على مزمور ما ينقلش الصوت»). «التالي»/«السابق»
    // بس هما اللي بينقلوا الصوت مع الصفحة (ماركو ٢٣/١٢).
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
    if (_scroll.hasClients) _scroll.jumpTo(0);
    if (withAudio) unawaited(_seekToSection(i));
    // الشريط بيتزحزح للشيب النشط بعرضه الحقيقي (الشيبس مش بعرض واحد،
    // فالتقدير الثابت كان بيسيب الشيب النشط مقصوص عند الحرف).
    _revealActiveChip();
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
        radius: 8,
        onTap: onTap,
        builder: (pressed) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 15, color: V3.cyan),
            const SizedBox(width: 5),
            Text(label,
                style: V3.ui(11.5, FontWeight.w700,
                    pressed ? V3.cyan : V3.ink)),
          ]),
        ),
      );

  /// عنوان مختصر للبند في الفهرس: «المزمور ٥٠» بدل «المزمور الخمسون».

  /// رقم جزء في شريط الأرقام — نفس مقاس أرقام الأصحاحات في الإنجيل.
  Widget _sectionChip(int i, bool on) {
    final s = _sections[i];
    final name = _partName(s);
    final style = V3.ui(12, FontWeight.w700, on ? V3.cyan : V3.ink2);
    // لو الاسم مش داخل في عرض الشيب، بندوس لرقم المزمور بالأرقام لوحده
    // (ماركو ٢٣/١٢) — الاسم الكامل بيفضل في الفهرس والكارت.
    final tp = TextPainter(
      text: TextSpan(text: name, style: style),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    const maxW = 128.0;
    final no = _psalmNo(s.title);
    final label = tp.width + 26 <= maxW
        ? name
        : isolateDigits('${no ?? i + 1}');
    return KeyedSubtree(
      key: _chipKeys.putIfAbsent(i, () => GlobalKey()),
      child: V3Pressable(
        glass: false,
        radius: 8,
        onTap: () => _goTo(i),
        builder: (pressed) => Container(
          height: V3.h(42),
          constraints: const BoxConstraints(minWidth: 42),
          padding: EdgeInsets.symmetric(horizontal: V3.h(14)),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(V3.h(21)),
            color: on
                ? V3.cyan.withValues(alpha: 0.12)
                : pressed
                    ? V3.veil(0.05)
                    : Colors.transparent,
          ),
          // العنوان الطويل بيتقص بـ«…» جوه الشيب بدل ما يطلع برة الشريط.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 128),
            child: Text(label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: style),
          ),
        ),
      ),
    );
  }

  /// قايمة الصلوات بالترتيب: الدوس على عنوان الصلاة فوق بيفتحها
  /// (ماركو ٢١/١٢) — تنقّل من غير ما تخرج للهب.
  Future<void> _openHours(BuildContext context) async {
    final entries = ContentRegistry.byId('agpeya').entries;
    await showV3Sheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: V3.barrier,
      isScrollControlled: true,
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: const Color(0xFF07080A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: V3.veil(0.22)),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetCtx).size.height * 0.62),
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      V3.h(6), V3.h(2), V3.h(6), V3.h(8)),
                  child: Text('الصلوات',
                      style: V3.ui(15, FontWeight.w800, V3.ink)),
                ),
                for (var i = 0; i < entries.length; i++)
                  Builder(builder: (_) {
                    final e = entries[i];
                    final on = e.id == widget.entryId;
                    return V3Pressable(
                      radius: 8,
                      onTap: () {
                        Navigator.pop(sheetCtx);
                        if (on) return;
                        Navigator.of(context).pushReplacement(
                            v3Route<void>(context, V3AgpeyaReadPage(
                                    entryId: e.id, title: e.title)));
                      },
                      builder: (pressed) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: pressed
                              ? V3.veil(0.82)
                              : V3.veil(0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: on
                                ? V3.cyan.withValues(alpha: 0.55)
                                : V3.veil(0.10),
                          ),
                        ),
                        child: Row(children: [
                          Text(isolateDigits('${i + 1}'),
                              style: V3.ui(11, FontWeight.w600,
                                  on ? V3.cyan : V3.ink3)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(e.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: V3.ui(13.5, FontWeight.w700,
                                    on ? V3.cyan : V3.ink)),
                          ),
                          if (on)
                            Icon(Icons.graphic_eq_rounded,
                                size: 13, color: V3.cyan),
                        ]),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// فهرس الساعة: قايمة عمودية في شيت، البند الحالي معلّم.
  Future<void> _openIndex(BuildContext context, int total) async {
    await showV3Sheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      // الصفحة اللي ورا الشيت بتتغمّق، فالشيت مايبقاش واقف فوق نص مقروء
      // (ماركو ٢١/١٢).
      barrierColor: V3.barrier,
      isScrollControlled: true,
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: const Color(0xFF07080A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: V3.veil(0.22)),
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
                      color: V3.veil(0.25),
                      borderRadius: BorderRadius.circular(3)),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  // سطر «اضغط على أي جزء» اتشال (ماركو ٢٣/١٢): العنوان
                  // والعدّاد بس.
                  const V3PillHead(title: 'المحتويات'),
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
                              child: Text(_partName(_sections[i]),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(12.5,
                                      on ? FontWeight.w700 : FontWeight.w500,
                                      on ? V3.cyan : V3.ink)),
                            ),
                            if (on)
                              Icon(Icons.play_arrow_rounded,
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
    // خلفية المستخدم من نفس إعدادات قارئ الإنجيل (ماركو ٢٣/١٢): الشاشة كانت
    // بتتجاهلها وبترسم كحلي ثابت. لو مفيش خلفية مختارة، كحلي زي الأول.
    final bg = AppState.bgById(AppState.bgId.value);
    final bgActive = bg.id != AppState.defaultBg;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: Stack(children: [
          if (bgActive) Positioned.fill(child: V3Backdrop(bg: bg)),
          SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(0)),
              child: Column(children: [
                // سطر ١: رجوع + عنوان الساعة في النص
                Row(children: [
                  V3Pressable(
                    glass: false,
                    onTap: () => Navigator.maybePop(context),
                    builder: (p) => V3GlassBox(
                      width: 36,
                      height: V3.h(36),
                      alignment: Alignment.center,
                      decoration: V3Claude.shell(radius: 8, pressed: p),
                      child: Icon(Icons.chevron_left_rounded,
                          size: 22, color: V3.cyan),
                    ),
                  ),
                  // العنوان في نص السطر: Expanded + Center بدل Spacerين،
                  // وإلا عنوان طويل بيفيض على اليمين (ملاحظة المراجع).
                  Expanded(
                    child: Center(
                      child: V3PillHead(
                        title: widget.title,
                        onTap: () => _openHours(context),
                        // سطر «الصلاة» اتشال خالص (ماركو ٢٣/١٢).
                        sub: null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 36),
                ]),
                const SizedBox(height: 8),
                // سطر ٢: شريط أدوات واحد مجمّع (ماركو ٢٣/١٢) — ٣ في السطر
                // جوه حاوية زجاج واحدة بحواف واضحة، عشان الستة مايبقوش
                // عناصر سايبة على الخلفية.
                const SizedBox(height: 8),
                // ستة أزرار منفصلة، كل واحد بزجاجه لوحده (ماركو ٢٣/١٢): مش
                // حاوية واحدة. ٣ في السطر، عرض متساوي ومسافات متساوية.
                LayoutBuilder(builder: (context, b) {
                  const gap = 6.0;
                  final w = (b.maxWidth - gap * 2) / 3;
                  Widget btn(
                          String label, IconData icon, VoidCallback? onTap) =>
                      SizedBox(
                        width: w,
                        height: V3.h(38),
                        child: V3MultiplyGlass(
                          radius: 14,
                          child: V3Claude(
                            text: label,
                            icon: icon,
                            height: V3.h(38),
                            fontSize: 11.5,
                            fill: true,
                            padding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            onTap: onTap,
                          ),
                        ),
                      );
                  return Column(children: [
                    Row(children: [
                      btn(
                          'المحتويات',
                          Icons.list_rounded,
                          total == 0
                              ? null
                              : () => _openIndex(context, total)),
                      const SizedBox(width: gap),
                      btn('الخط', Icons.text_fields_rounded,
                          () => showV3FontSheet(context)),
                      const SizedBox(width: gap),
                      btn('الحجم', Icons.format_size_rounded,
                          () => showV3SizeSheet(context)),
                    ]),
                    const SizedBox(height: gap),
                    Row(children: [
                      // نفس أدوات قارئ الإنجيل (ماركو ٢٣/١٢): الخلفية (صور/
                      // فيديو/ألوان/تغميق)، الأصوات المحيطة، ولون التظليل.
                      btn('الخلفية', Icons.image_rounded,
                          () => showV3BackgroundSheet(context)),
                      const SizedBox(width: gap),
                      btn('الأصوات', Icons.graphic_eq_rounded,
                          () => showV3AmbientSheet(context)),
                      const SizedBox(width: gap),
                      // من غير أدوات إصحاح: الأجبية مالهاش إصحاح.
                      btn('التظليل', Icons.format_color_fill_rounded,
                          () => showV3OptionsSheet(context)),
                    ]),
                  ]);
                }),
                // شريط أرقام الأجزاء/المزامير (ماركو ٢١/١٢): نفس شريط
                // أرقام الأصحاحات في قارئ الإنجيل. الدوس بيغيّر اللي على
                // الشاشة بس — الصوت مايتحركش (توقيتات الأجبية اتشالت).
                if (total > 0) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: V3.h(42),
                    child: ListView.builder(
                      controller: _indexScroll,
                      scrollDirection: Axis.horizontal,
                      itemCount: total,
                      itemBuilder: (_, k) => _sectionChip(k, k == _i),
                    ),
                  ),
                ],
                // اسم الجزء الصغير تحت شريط الأرقام اتشال (ماركو ٢٣/١٢):
                // مكرر — اسم الجزء موجود في عنوان كارت النص.
                const SizedBox(height: 6),
              ]),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _loading
                  ? Center(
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
                          // مساحة تحت النص بقيمة بار التالي/السابق +
                          // الـsafe area، عشان آخر سطر مايدخلش تحته.
                          padding: EdgeInsets.fromLTRB(
                              V3.h(18),
                              V3.h(0),
                              V3.h(18),
                              V3.h(16) +
                                  V3.h(8) +
                                  MediaQuery.viewPaddingOf(context).bottom),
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
                              // شكل الكارت واحد في التشغيل والوقف — مفيش
                              // إطار بيظهر لما الصوت يقف (ماركو ٢١/١٢).
                              // مع خلفية مختارة الكارت بيبقى شفاف عشان
                              // الخلفية تبان ورا النص (زي قارئ الإنجيل).
                              decoration:
                                  bgActive ? null : V3.card(strong: true),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(_partName(cur),
                                      style: V3.ui(17, FontWeight.w800, V3.ink)),
                                  const SizedBox(height: 10),
                                  // قسم فيه معرّب (دلل أسبوع الآلام):
                                  // عمودين عربي يمين ومعرّب شمال.
                                  if (cur.ma3rab != null)
                                    _Ma3rabColumns(section: cur)
                                  else
                                  // كل سطر نص عادي قابل للتحديد والنسخ.
                                  // مفيش توقيت لكل سطر (ماركو ٢١/١٢).
                                  for (var pi = 0;
                                      pi < cur.paragraphs.length;
                                      pi++)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: V3Pressable(
                                        glass: false,
                                        radius: 8,
                                        builder: (pressed) => Container(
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
                                          // نص قابل للتحديد والنسخ
                                          // (ماركو ٢١/١٢).
                                          child: Builder(builder: (ctx) {
                                            final ptext =
                                                tidyPunct(cur.paragraphs[pi]);
                                            final prog = _paraProgress(pi);
                                            final span = syncWordSpan(
                                              ptext,
                                              prog,
                                              TextStyle(
                                                fontFamily:
                                                    AppState.verseFontFamily,
                                                fontSize: (21 *
                                                        AppState
                                                            .fontScale.value)
                                                    .clamp(13.0, 34.0),
                                                fontWeight:
                                                    AppState.verseWeight,
                                                height: 1.85,
                                                color: V3.ink,
                                              ),
                                              AppState.syncHighlight.value,
                                              trail:
                                                  AppState.syncTrail.value,
                                            );
                                            final st = SelectableText.rich(
                                              span,
                                              textDirection:
                                                  TextDirection.rtl,
                                              textAlign: TextAlign.start,
                                            );
                                            // مستطيل الكلمة الحالية (ماركو
                                            // ٢٥/١٢) — اختياري من الإعدادات.
                                            final w = syncWordIndex(ptext, prog,
                                                AppState.syncHighlight.value);
                                            final tint =
                                                AppState.syncColor.value;
                                            if (AppState.syncStyle.value != 1 ||
                                                w == null ||
                                                tint == null) {
                                              return st;
                                            }
                                            return V3WordBox(
                                              span: span,
                                              text: ptext,
                                              word: w,
                                              color: Color(tint),
                                              radius: kWordBoxRadius,
                                              fontSize: (21 *
                                                      AppState.fontScale.value)
                                                  .clamp(13.0, 34.0),
                                              child: st,
                                            );
                                          }),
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
            // شريط الصوت: نفس مكوّن مشغل قارئ الإنجيل بالظبط
            // (`V3PlayerBar`) — مفيش نسخة تانية من الشريط، والأسهم هنا
            // بتنقل بين المزامير/الأجزاء بدل الإصحاح والآية (ماركو ٢١/١٢).
            if (_audioOn && !_loading && total > 0)
              AnimatedBuilder(
                animation: Listenable.merge([
                  _p.position,
                  _p.playing,
                  _p.duration,
                  _p.entryId,
                  AppState.syncColor,
                  AppState.syncHighlight,
                ]),
                builder: (context, _) {
                  final mine = _mine;
                  final playing = mine && _p.playing.value;
                  final dur = _p.duration.value;
                  final pos = mine ? _p.position.value : Duration.zero;
                  final prog = dur.inMilliseconds > 0
                      ? (pos.inMilliseconds / dur.inMilliseconds)
                          .clamp(0.0, 1.0)
                      : 0.0;
                  if (_playerCollapsed) {
                    // المشغل المطوي: سطر واحد فيه التشغيل واسم الجزء
                    // والوقت. الضغط أو السحب لفوق بيرجّعه.
                    return GestureDetector(
                      onTap: () => setState(() => _playerCollapsed = false),
                      onVerticalDragEnd: (d) {
                        final v = d.primaryVelocity ?? 0;
                        if (v < -140) setState(() => _playerCollapsed = false);
                      },
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        child: V3MultiplyGlass(
                          radius: 18,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                            child: Row(children: [
                          V3Pressable(
                            glass: false,
                            radius: 8,
                            onTap: _playPause,
                            builder: (pressed) => Container(
                              width: V3.h(34),
                              height: V3.h(34),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: playing
                                    ? V3.cyan.withValues(alpha: 0.12)
                                    : Colors.transparent,
                              ),
                              child: Icon(
                                  playing
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: V3.h(34) * 0.52,
                                  color: playing ? V3.cyan : V3.ink),
                            ),
                          ),
                          // اسم الجزء اتشال من المشغل المطوي (ماركو ٢٣/١٢):
                          // «الصلاة» كانت بتتكرر. المشغل: تشغيل + وقت + سهم.
                          const Spacer(),
                          if (dur.inMilliseconds > 0)
                            Text(ltr('${_mmss(pos)} / ${_mmss(dur)}'),
                                style: V3.ui(11, FontWeight.w600, V3.ink3)),
                          const SizedBox(width: 6),
                              Icon(Icons.keyboard_arrow_up_rounded,
                                  size: 20, color: V3.cyan),
                            ]),
                          ),
                        ),
                      ),
                    );
                  }
                  return V3PlayerBar(
                    // أزاز بضرب بدل التعبئة البيضا (ماركو ٢٣/١٢).
                    multiplyGlass: true,
                    onCollapse: () =>
                        setState(() => _playerCollapsed = true),
                    playing: playing,
                    onListen: _playPause,
                    statusText: playing
                        ? 'بيتقرأ: ${_partName(_sections[_i])}'
                        // نص ماركو ٢٣/١٢ بالحرف.
                        : 'النص بتبع الصوت تلقائياً',
                    progress: prog,
                    nowPos: dur.inMilliseconds > 0 ? _mmss(pos) : '',
                    totalPos: dur.inMilliseconds > 0 ? _mmss(dur) : '',
                    onSeek: (f) => _p.seekTo(Duration(
                        milliseconds: (f * dur.inMilliseconds).round())),
                    onDownload: _toggleDownload,
                    downloadProgress: _p.downloading.value,
                    offline: _offline == true,
                    prevLabel: 'السابق',
                    nextLabel: 'التالي',
                    hasPrev: _i > 0,
                    hasNext: _i + 1 < total,
                    onPrev: () => _goTo(_i - 1, withAudio: true),
                    onNext: () => _goTo(_i + 1, withAudio: true),
                  );
                },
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
                    onTap: _i > 0
                        ? () => _goTo(_i - 1, withAudio: true)
                        : null,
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
                        ? () => _goTo(_i + 1, withAudio: true)
                        : () => Navigator.maybePop(context),
                  ),
                ),
              ]),
            ),
          ]),
        ),
          ],
        ),
      ),
    );
  }
}


/// بداية الجزء [i] داخل تسجيل الساعة بالمللي ثانية: نسبة طول نص الجزء من
/// طول نص الساعة كلها × مدة التسجيل. مفيش توقيتات مقاسة للتسجيلات، فده تقدير
/// (زي تقدير التظليل). بيرجع -1 لو مفيش مدة معروفة (بث مباشر).
int agpeyaSectionStartMs({
  required List<int> cum,
  required int total,
  required int i,
  required int durMs,
}) {
  if (durMs <= 0 || total <= 0) return -1;
  if (i <= 0) return 0;
  if (i >= cum.length) return durMs;
  return (cum[i] / total * durMs).round();
}

/// أسماء الأجزاء وأرقام المزامير (ماركو ٢٣/١٢): العنوان اللي بيتعرض في الكارت
/// والفهرس وشريط الأجزاء اسم وصفي حقيقي، مش «الصلاة» العامة.

/// أرقام المزامير مكتوبة بالحروف في عناوين الأجبية.
const Map<String, int> _arNums = {
  'الأول': 1,
  'الثاني': 2,
  'الثالث': 3,
  'الرابع': 4,
  'الخامس': 5,
  'السادس': 6,
  'السابع': 7,
  'الثامن': 8,
  'التاسع': 9,
  'العاشر': 10,
  'الحادي': 1,
  'الحادي عشر': 11,
  'الثاني عشر': 12,
  'الثالث عشر': 13,
  'الرابع عشر': 14,
  'الخامس عشر': 15,
  'السادس عشر': 16,
  'السابع عشر': 17,
  'الثامن عشر': 18,
  'التاسع عشر': 19,
  'العشرون': 20,
  'الثلاثون': 30,
  'الأربعون': 40,
  'الخمسون': 50,
  'الستون': 60,
  'السبعون': 70,
  'الثمانون': 80,
  'التسعون': 90,
  'المائة': 100,
};

/// رقم المزمور من عنوانه: «المزمور المائة والثاني والأربعون» = 142.
/// بيرجع null لو العنوان مش مزمور أو مش مفهوم.
int? _psalmNo(String title) {
  final i = title.indexOf('المزمور');
  if (i < 0) return null;
  var w = title.substring(i + 'المزمور'.length).trim();
  w = w.replaceAll(RegExp(r'[()\[\]:]'), ' ').trim();
  if (w.isEmpty) return null;
  var total = 0;
  for (final raw in w.split(RegExp(r'\s+و'))) {
    final p = raw.trim();
    if (p.isEmpty) continue;
    final v = _arNums[p];
    if (v == null) return null;
    total += v;
  }
  return total == 0 ? null : total;
}

/// اسم الجزء اللي بيتعرض (ماركو ٢٣/١٢).
/// - رقم التتابع في أول العنوان «(3) » بيتشال.
/// - عنوان فاضي = مقدمة الساعة (اتأكدت من نص الجزء الأول في كل الساعات
///   العشر: «في هذه الصلاة نشكر الله…»، «رتبت هذه الصلاة…») → «مقدمة الصلاة».
/// - الإنجيل اسمه «الإنجيل»، ولو فيه إنجيل تاني في نفس الساعة بيفضل باسمه
///   الكامل عشان مايتكررش في الفهرس.
String _partName(ContentSection s) {
  var t = s.title.trim();
  t = t.replaceFirst(RegExp(r'^\(\s*\d+\s*\)\s*'), '').trim();
  t = t.replaceFirst(RegExp(r'^\(\s*'), '').trim();
  t = t.replaceFirst(RegExp(r'\s*\)$'), '').trim();
  t = t.replaceFirst(RegExp(r'\s*[:：]\s*$'), '').trim();
  // المحمّل بيحوّل العنوان الفاضي لـ«الصلاة» (AgpeyaContent.sections)، وده
  // الاسم العام اللي ماركو رفضه: الجزء الأول هو مقدمة الساعة.
  if (t.isEmpty || t == 'الصلاة') return 'مقدمة الصلاة';
  if (t.contains('إنجيل') && !t.startsWith('فصل من')) return 'الإنجيل';
  return t;
}


/// عمودين: العربي يمين والمعرّب شمال، سطر عربي قدامه سطره المعرّب.
/// السطر اللي مالهوش عربي بيسيب خانته فاضية (الداتا فيها ٢٧٠ سطر كده).
class _Ma3rabColumns extends StatelessWidget {
  final ContentSection section;
  const _Ma3rabColumns({required this.section});

  @override
  Widget build(BuildContext context) {
    final ar = section.paragraphs;
    final ma = section.ma3rab ?? const <String>[];
    final size = (21 * AppState.fontScale.value).clamp(13.0, 34.0);
    TextStyle st(Color c) => TextStyle(
          fontFamily: AppState.verseFontFamily,
          fontSize: size,
          fontWeight: AppState.verseWeight,
          height: 1.85,
          color: c,
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < ar.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: (i < ma.length && ma[i].trim().isNotEmpty)
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 6,
                        child: Text(
                          tidyPunct(ar[i]),
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.start,
                          style: st(V3.ink),
                        ),
                      ),
                      Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        color: V3.veil(0.30),
                      ),
                      Expanded(
                        flex: 5,
                        child: Text(
                          ma[i],
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.start,
                          style: st(V3.ink2),
                        ),
                      ),
                    ],
                  )
                // سطر من غير معرّب: بياخد العرض كله عربي.
                : Text(
                    tidyPunct(ar[i]),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.start,
                    style: st(V3.ink),
                  ),
          ),
      ],
    );
  }
}
