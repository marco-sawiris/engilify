import 'dart:async';

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../widgets.dart';
import 'reader_screen.dart';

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
  int _searchVersion = 0;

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
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassCard(
                  radius: appControlRadius,
                  strength: 0.5,
                  fill: 0.65,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  child: TextField(
                    controller: _ctl,
                    autofocus: true,
                    onChanged: _onChanged,
                    style: TextStyle(color: fg, fontSize: 14),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: 'اكتب كلمة أو جزء من آية',
                      hintStyle: TextStyle(color: fg.withValues(alpha: 0.45), fontSize: 13.5),
                      prefixIcon: const Icon(Icons.search, color: cyan, size: 20),
                      prefixIconConstraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      suffixIcon: _ctl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 18),
                              color: fg.withValues(alpha: 0.65),
                              tooltip: 'مسح البحث',
                              onPressed: () {
                                _ctl.clear();
                                _onChanged('');
                              },
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              splashRadius: 16,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: fg.withValues(alpha: 0.65),
                                side: BorderSide.none,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(30, 30),
                                maximumSize: const Size(30, 30),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            )
                          : null,
                      suffixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (_searching) const Padding(padding: EdgeInsets.all(20), child: SplashLoader(size: 42)),
              if (!_searching && _query.length >= 2)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text('${_hits.length} نتيجة',
                        style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 12)),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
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
                      child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(bookIndex: h.book, chapter: h.chapter, startVerse: h.verse),
                        ),
                      ),
                      child: FlatSurface(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${book.name} ${h.chapter}:${h.verse}',
                                style: TextStyle(color: accentNow(), fontSize: 12, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            Text(h.text,
                                style: TextStyle(color: fg, fontSize: 14.5, height: 1.7),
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

