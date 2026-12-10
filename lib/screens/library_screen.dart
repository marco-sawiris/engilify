import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../reading_plan.dart';
import '../widgets.dart';
import 'about_screen.dart';
import '../newui/statistics.dart';
import 'reader_screen.dart';

/// «مكتبتي»: العلامات + إحصائيات السمع + آخر قراءاتك في تابات فوق بعضها،
/// وتحت خالص «عن التطبيق». كل الأرقام والقوائم من التخزين الحقيقي.
class LibraryScreen extends StatefulWidget {
  final int initialTab;

  /// لما تتفتح من زر «عن التطبيق»: تنزل لآخر الصفحة (قسم عن التطبيق) أول ما تبني.
  final bool scrollToAbout;
  const LibraryScreen({super.key, this.initialTab = 0, this.scrollToAbout = false});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static const _tabs = ['العلامات', 'إحصائيات', 'آخر قراءاتك'];
  late int _tab = widget.initialTab;
  final _ctl = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.scrollToAbout) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_ctl.hasClients) _ctl.jumpTo(_ctl.position.maxScrollExtent);
      });
    }
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(children: [
            TopBar(title: 'مكتبتي', color: fg),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Row(children: [
                for (var i = 0; i < _tabs.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(100),
                      onTap: () => setState(() => _tab = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: i == _tab ? gold.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(100),
                          border: Border.all(color: i == _tab ? gold.withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.10)),
                        ),
                        child: Text(_tabs[i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: i == _tab ? gold : fg.withValues(alpha: 0.75),
                                fontSize: 13.5,
                                fontWeight: i == _tab ? FontWeight.w800 : FontWeight.w600)),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
            Expanded(
              child: ListView(
                controller: _ctl,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                children: [
                  if (_tab == 0) ..._bookmarks(fg),
                  if (_tab == 1) ...[
                    listenStatsCard(fg),
                    const SizedBox(height: 12),
                    _row(
                      fg,
                      icon: Icons.insights_rounded,
                      title: 'الإحصائيات الكاملة',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const NxStatisticsScreen()),
                      ),
                    ),
                  ],
                  if (_tab == 2) ..._recent(fg),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('عن التطبيق', style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w800)),
                  ),
                  ...aboutBodyChildren(fg, includeStats: false),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  List<Widget> _bookmarks(Color fg) {
    final items = AppState.bookmarks.reversed.toList();
    if (items.isEmpty) {
      return [_empty(fg, 'مفيش علامات لسه. علّم أي آية من داخل الإصحاح وهتظهر هنا.')];
    }
    return [
      for (final ref in items)
        _row(
          fg,
          icon: Icons.bookmark_rounded,
          title: _refLabel(ref),
          onTap: () => _openRef(ref),
        ),
    ];
  }

  String _refLabel(String ref) {
    final p = ref.split(':');
    if (p.length == 3) return '${p[0]} ${arNum(int.tryParse(p[1]) ?? 0)}: ${arNum(int.tryParse(p[2]) ?? 0)}';
    return ref;
  }

  void _openRef(String ref) {
    final p = ref.split(':');
    if (p.length != 3) return;
    final bi = Bible.indexOfBook(p[0]);
    final ch = int.tryParse(p[1]);
    if (bi < 0 || ch == null) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderScreen(bookIndex: bi, chapter: ch)));
  }

  List<Widget> _recent(Color fg) {
    final items = AppState.recentReads;
    if (items.isEmpty) {
      return [_empty(fg, 'افتح أي إصحاح وهيتسجل هنا آخر قراءاتك وحد فين وصلت.')];
    }
    return [
      for (final e in items)
        _recentRow(fg, e),
    ];
  }

  Widget _recentRow(Color fg, String entry) {
    final p = entry.split('|');
    if (p.length != 3) return const SizedBox.shrink();
    final bi = int.tryParse(p[0]) ?? -1;
    final ch = int.tryParse(p[1]) ?? 0;
    if (bi < 0 || bi >= Bible.books.length || ch < 1 || ch > Bible.books[bi].chapters.length) {
      return const SizedBox.shrink();
    }
    final book = Bible.books[bi];
    final total = book.chapters[ch - 1].length;
    final reached = AppState.savedVerseFor(book.name, ch).clamp(0, total);
    final share = total > 0 ? reached / total : 0.0;
    final pct = (share * 100).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReaderScreen(bookIndex: bi, chapter: ch))),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.menu_book_rounded, color: gold.withValues(alpha: 0.85), size: 19),
              const SizedBox(width: 10),
              Expanded(
                child: Text('${book.name} — الإصحاح ${uiNum(ch)}',
                    style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w600)),
              ),
              Text('${uiNum(pct)}٪', style: const TextStyle(color: gold, fontSize: 14.5, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 4,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                valueColor: const AlwaysStoppedAnimation(gold),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _row(Color fg, {required IconData icon, required String title, VoidCallback? onTap}) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Icon(icon, color: gold.withValues(alpha: 0.85), size: 19),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w600))),
              Icon(Icons.arrow_forward_ios_rounded, color: fg.withValues(alpha: 0.35), size: 14),
            ]),
          ),
        ),
      );

  Widget _empty(Color fg, String msg) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 26),
        child: Center(child: Text(msg, textAlign: TextAlign.center, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 13.5, height: 1.7))),
      );
}
