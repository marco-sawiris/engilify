import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../content/agpeya_content.dart';
import '../../content/local_content.dart';
import '../../content/models.dart' show ContentSection;
import '../../agpeya_player.dart';
import '../../audio.dart';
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
      this.moduleId = ''});

  final String entryId;
  final String title;

  /// موديول المحتوى (psalmody/khulagy) لو المحتوى محلي مش أجبية.
  final String moduleId;

  /// بند البداية (مثلًا المستخدم دوس على صف «المزمور ٥٠» في شاشة الأجبية).
  final int startSection;

  @override
  State<V3AgpeyaReadPage> createState() => _V3AgpeyaReadPageState();
}

class _V3AgpeyaReadPageState extends State<V3AgpeyaReadPage> {
  List<ContentSection> _sections = const [];
  int _i = 0;
  bool _loading = true;
  final _scroll = ScrollController();
  final _indexScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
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
      }
    });
  }

  void _goTo(int i) {
    if (i < 0 || i >= _sections.length || i == _i) return;
    // الصوت يتبع الشاشة: أي تنقل يوقف اللي شغال.
    AgpeyaPlayer.instance.stopForOther();
    ReaderAudio.instance.stop();
    setState(() => _i = i);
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
                    separatorBuilder: (_, __) => const SizedBox(height: 6),
                    itemBuilder: (_, i) {
                      final on = i == _i;
                      return V3Pressable(
                        onTap: () {
                          Navigator.of(sheetCtx).pop();
                          _goTo(i);
                        },
                        builder: (p) => Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: V3Claude.shell(
                              radius: 14, on: on, pressed: p),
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
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
              child: Column(children: [
                // سطر ١: رجوع + عنوان الساعة في النص
                Row(children: [
                  V3Pressable(
                    onTap: () => Navigator.maybePop(context),
                    builder: (p) => Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: V3Claude.shell(radius: 18, pressed: p),
                      child: const Icon(Icons.chevron_right_rounded,
                          size: 22, color: V3.ink),
                    ),
                  ),
                  const Spacer(),
                  V3PillHead(
                    title: widget.title,
                    sub: _loading
                        ? 'بيتحمّل…'
                        : 'جزء ${_i + 1} من $total',
                    sound: true,
                  ),
                  const Spacer(),
                  const SizedBox(width: 36),
                ]),
                const SizedBox(height: 8),
                // سطر ٢: الفهرس + موقفك
                Row(children: [
                  V3Claude(
                    text: 'الفهرس',
                    icon: Icons.list_rounded,
                    height: 34,
                    fontSize: 11.5,
                    onTap: total == 0 ? null : () => _openIndex(context, total),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                        total == 0 ? '' : _short(_sections[_i]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: V3.ui(11.5, FontWeight.w700, V3.cyan)),
                  ),
                  const SizedBox(width: 8),
                  Text(ltr('${_i + 1} / $total'),
                      style: V3.ui(11.5, FontWeight.w700, V3.ink3)),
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
                      : GestureDetector(
                          onHorizontalDragEnd: (d) {
                            final v = d.primaryVelocity ?? 0;
                            // سحب لليسار = التالي، لليمين = السابق (اتجاه RTL).
                            if (v < -180 && _i + 1 < total) _goTo(_i + 1);
                            if (v > 180 && _i > 0) _goTo(_i - 1);
                          },
                          child: SingleChildScrollView(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                            Container(
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                              decoration: V3.card(strong: true),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(cur.title,
                                      style: V3.ui(17, FontWeight.w800, V3.ink)),
                                  const SizedBox(height: 10),
                                  for (final p in cur.paragraphs)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: Text(
                                        tidyPunct(p),
                                        textDirection: TextDirection.rtl,
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          fontFamily: AppState.verseFontFamily,
                                          fontSize: (21 *
                                                  AppState.fontScale.value)
                                              .clamp(13.0, 34.0),
                                          fontWeight: AppState.verseWeight,
                                          height: 1.85,
                                          color: V3.ink,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ]),
                          ),
                        ),
            ),
            // التنقل بين الأجزاء
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
              child: Row(children: [
                Expanded(
                  child: V3Claude(
                    text: 'السابق',
                    icon: Icons.chevron_right_rounded,
                    height: 44,
                    fill: true,
                    onTap: _i > 0 ? () => _goTo(_i - 1) : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: V3Claude(
                    text: _i + 1 < total ? 'التالي' : 'خلصت الساعة',
                    icon: Icons.chevron_left_rounded,
                    height: 44,
                    fontSize: 13.5,
                    fill: true,
                    on: true,
                    onTap: _i + 1 < total ? () => _goTo(_i + 1) : null,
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
