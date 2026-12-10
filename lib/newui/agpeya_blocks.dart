import 'package:flutter/material.dart';

import '../agpeya_player.dart';
import '../app_state.dart';
import '../content/agpeya_content.dart';
import '../content/agpeya_sentences.dart';
import '../content/models.dart';
import 'tokens.dart';
import 'widgets.dart';

/// نص ساعة من الأجبية مقسّم بلوكات: بلوك واحد لكل فقرة معروضة، بنفس ترتيب
/// الشاشة، والتظليل بيتحرك بلوك بلوك مع الصوت زي قارئ الإنجيل.
///
/// المصدر الوحيد للترتيب هو [AgpeyaContent.sections] — هو اللي بيشيل جمل
/// الهيدر وأول فقرة في نصف الليل التانية والتالتة، فترتيب البلوكات هنا
/// مطابق لترتيب قايمة التوقيتات في `assets/agpeya_timings.json`.
///
/// لو قايمة التوقيتات مش موجودة، أو طولها مش مطابق لعدد البلوكات، الشاشة
/// بتعرض البلوكات من غير تظليل ومن غير نقل صوت — مفيش أرقام مقدّرة.
class NxAgpeyaBlocksScreen extends StatefulWidget {
  final String entryId;
  final String title;

  /// للرندر بس: تثبيت البلوك المتظلل. null = من الصوت الحقيقي.
  final int? previewActive;

  const NxAgpeyaBlocksScreen({
    super.key,
    this.entryId = 'agpeya-sext',
    this.title = 'الساعة السادسة',
    this.previewActive,
  });

  @override
  State<NxAgpeyaBlocksScreen> createState() => _NxAgpeyaBlocksScreenState();
}

class _NxAgpeyaBlocksScreenState extends State<NxAgpeyaBlocksScreen> {
  List<ContentSection> _sections = const [];
  List<int>? _starts;
  int _active = -1;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _load();
    AgpeyaPlayer.instance.position.addListener(_onPos);
  }

  @override
  void dispose() {
    AgpeyaPlayer.instance.position.removeListener(_onPos);
    super.dispose();
  }

  Future<void> _load() async {
    final secs = await AgpeyaContent.sections(widget.entryId) ?? const [];
    await AgpeyaTimings.load();
    final starts = AgpeyaTimings.blockStartsFor(
      widget.entryId,
      AgpeyaPlayer.instance.url.value ?? '',
    );
    final count = AgpeyaSentenceBlocks.of(secs).length;
    if (!mounted) return;
    setState(() {
      _sections = secs;
      // شرط القبول: قايمة بنفس عدد البلوكات المعروضة بالظبط، وإلا مفيش توقيتات.
      _starts = (starts != null && starts.length == count) ? starts : null;
      _active = widget.previewActive ?? -1;
      _ready = true;
    });
  }

  void _onPos() {
    final st = _starts;
    if (st == null || widget.previewActive != null) return;
    if (!AgpeyaPlayer.instance.isThis(widget.entryId)) return;
    final i = AgpeyaTimings.indexIn(
      st,
      AgpeyaPlayer.instance.position.value.inMilliseconds,
    );
    if (i != _active && mounted) setState(() => _active = i);
  }

  /// الدوس على بلوك بينقل الصوت لبدايته (زي قارئ الإنجيل)، وبيتخطى البلوكات
  /// اللي مالهاش توقيت (-1) بدل ما ينقل لمكان غلط.
  void _tapBlock(int block) {
    final st = _starts;
    if (st == null || block < 0 || block >= st.length) return;
    final ms = st[block];
    if (ms < 0) return;
    final p = AgpeyaPlayer.instance;
    if (p.isThis(widget.entryId)) {
      p.seekTo(Duration(milliseconds: ms));
    } else {
      p.startAtMs = ms;
    }
    setState(() => _active = block);
  }

  @override
  Widget build(BuildContext context) {
    var block = -1;
    final rows = <Widget>[];
    for (final s in _sections) {
      rows.add(Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: Row(children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color: Nx.cyan.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              s.title,
              style: Nx.uiSmall.copyWith(
                color: Nx.cyan,
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ),
        ]),
      ));
      for (final p in s.paragraphs) {
        for (final sentence in agpeyaSentences(p)) {
          block++;
          rows.add(_block(block, sentence));
        }
      }
    }

    return NxScaffold(
      title: widget.title,
      showBack: true,
      child: !_ready
          ? const Center(
              child: CircularProgressIndicator(color: Nx.cyan, strokeWidth: 2),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(Nx.gutter, 8, Nx.gutter, 30),
              children: [
                Text(
                  _starts == null
                      ? 'البلوكات جاهزة · ${Nx.ar(block + 1)} جملة · التوقيتات لسه مش متقاسة'
                      : 'البلوكات جاهزة · ${Nx.ar(block + 1)} جملة · التوقيتات متقاسة',
                  style: Nx.uiSmall.copyWith(color: Nx.ink45, fontSize: 11.5),
                ),
                const SizedBox(height: 6),
                ...rows,
              ],
            ),
    );
  }

  Widget _block(int index, String text) {
    final on = index == _active;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _tapBlock(index),
      child: Container(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.fromLTRB(8, 2, 8, 2),
        decoration: BoxDecoration(
          color: on ? Nx.cyan.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border(
            right: BorderSide(
              color: on ? Nx.cyan : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          text,
          textDirection: TextDirection.rtl,
          style: Nx.scripture(
            size: 18 * AppState.fontScale.value,
            height: 1.95,
            color: on ? Colors.white : Nx.ink,
          ),
        ),
      ),
    );
  }
}
