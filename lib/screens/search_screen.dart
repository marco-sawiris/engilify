import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../widgets.dart';
import 'reader_screen.dart';
import '../newui/widgets.dart' show NxGlassIconButton, NxGlassCard;
import '../liquid_glass.dart' show RefGlass;
import '../newui/widgets.dart' show NxPressable;
import '../book_abbr.dart';
import '../newui/tokens.dart' show Nx;

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _ctl = TextEditingController();
  Timer? _debounce;
  List<SearchHit> _hits = const [];
  bool _searching = false;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _ctl.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      if (q.trim().length < 2) {
        setState(() {
          _hits = const [];
          _query = q;
          _searching = false;
        });
        return;
      }
      setState(() {
        _searching = true;
        _hits = const [];
      });
      await Bible.load();
      final hits = Bible.search(q);
      if (!mounted) return;
      setState(() {
        _hits = hits;
        _query = q;
        _searching = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'بحث في الكتاب المقدس', color: fg),
              Padding(
                padding: EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 0),
                child: NxGlassCard(
                  radius: Nx.rCard,
                  strength: 0.42,
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Container(
                      width: 38, height: 38,
                      decoration: RefGlass.glassSurface(12, edge: cyan.withValues(alpha: 0.22)),
                      child: const Icon(Icons.manage_search_rounded, color: cyan, size: 21),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('ابحث في الآيات', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('اكتب كلمتين على الأقل للعثور على النصوص المطابقة', style: TextStyle(color: fg.withValues(alpha: 0.56), fontFamily: 'Cairo', fontSize: 10.5)),
                    ])),
                  ]),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 0),
                child: NxGlassCard(
                  radius: Nx.rCard,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    const SizedBox(width: 8),
                    const Icon(Icons.search, color: cyan, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _ctl,
                        autofocus: true,
                        onChanged: _onChanged,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(color: fg, fontSize: 15),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16),
                          hintText: 'اكتب كلمة أو جزء من آية',
                          hintStyle: TextStyle(color: fg.withValues(alpha: 0.45), fontSize: 14),
                        ),
                      ),
                    ),
                    if (_ctl.text.isNotEmpty)
                      NxGlassIconButton(
                        onPressed: () {
                          _ctl.clear();
                          _onChanged('');
                        },
                        icon: Icon(Icons.close_rounded, color: fg.withValues(alpha: 0.62), size: 18),
                        tooltip: 'مسح البحث',
                        size: 34,
                      ),
                    const SizedBox(width: 4),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              if (_searching) const Padding(padding: EdgeInsets.all(20), child: SplashLoader(size: 42)),
              if (!_searching && _query.length >= 2)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text('${_hits.length} نتيجة',
                        style: TextStyle(color: fg.withValues(alpha: 0.6), fontFamily: 'Cairo', fontSize: 12)),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 4, appScreenGutter, 24),
                  itemCount: _hits.isEmpty ? (_query.length < 2 ? 1 : 1) : _hits.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    if (_hits.isEmpty) {
                      final msg = _query.length < 2 ? 'اكتب كلمتين على الأقل عشان نبدأ البحث' : 'ملقيناش آيات مطابقة. جرّب كلمة مختلفة.';
                      return Padding(padding: const EdgeInsets.only(top: 40), child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(_query.length < 2 ? Icons.manage_search : Icons.search_off, color: cyan, size: 42), const SizedBox(height: 12), Text(msg, textAlign: TextAlign.center, style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 13, height: 1.7))])));
                    }
                    final h = _hits[i];
                    final book = Bible.books[h.book];
                    return AnimatedOpacity(
                      opacity: 1,
                      duration: const Duration(milliseconds: 220),
                      child: NxPressable(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(bookIndex: h.book, chapter: h.chapter, startVerse: h.verse),
                        ),
                      ),
                      child: NxGlassCard(
                        radius: Nx.rCard,
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${bookLabel(book.name)} ${h.chapter}:${h.verse}',
                                style: TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(h.text,
                                textAlign: TextAlign.right,
                                style: TextStyle(color: fg, fontFamily: 'Van Dyck', fontSize: 17, height: 1.95),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
