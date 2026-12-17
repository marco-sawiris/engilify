import 'dart:async';

import 'package:flutter/material.dart';

import '../bible.dart';
import 'tokens.dart';
import 'widgets.dart';
import 'v3/live_pages.dart';
import 'v3/v3.dart';

/// البحث باللغة الجديدة: نفس محرك البحث المحلي (Bible.search).
class SearchNxScreen extends StatefulWidget {
  final String initialQuery;
  const SearchNxScreen({super.key, this.initialQuery = ''});

  @override
  State<SearchNxScreen> createState() => _SearchNxScreenState();
}

class _SearchNxScreenState extends State<SearchNxScreen> {
  late final TextEditingController _ctl = TextEditingController(text: widget.initialQuery);
  List<SearchHit> _hits = const [];
  bool _searching = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.trim().length >= 2) _run(widget.initialQuery);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ctl.dispose();
    super.dispose();
  }

  /// بحث أثناء الكتابة (مش بس عند ضغط Enter) — باج ماركو ١٧ ديسمبر.
  void _onChanged(String v) {
    _debounce?.cancel();
    final q = v.trim();
    if (q.length < 2) {
      if (_hits.isNotEmpty) setState(() => _hits = const []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 280), () => _run(q));
  }

  Future<void> _run(String q) async {
    setState(() => _searching = true);
    await Bible.load();
    final hits = Bible.search(q);
    if (!mounted) return;
    setState(() {
      _hits = hits;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: 'البحث',
      subtitle: _hits.isEmpty ? null : '${Nx.ar(_hits.length)} نتيجة',
      showBack: true,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Nx.gutter, 12, Nx.gutter, 12),
            child: Container(
              height: Nx.btn,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: Nx.glass(radius: Nx.rBtn, alpha: 0.06),
              child: Row(children: [
                const Icon(Icons.search_rounded, size: 20, color: Nx.ink45),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _ctl,
                    textDirection: TextDirection.rtl,
                    style: Nx.ui.copyWith(fontSize: 13.5),
                    cursorColor: Nx.cyan,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'اكتب كلمة أو جزء من آية',
                      hintStyle: Nx.uiSmall.copyWith(fontSize: 13),
                    ),
                    onChanged: _onChanged,
                    onSubmitted: (v) {
                      if (v.trim().length >= 2) _run(v);
                    },
                  ),
                ),
                if (_searching) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Nx.cyan)),
              ]),
            ),
          ),
          Expanded(
            child: _hits.isEmpty
                ? Center(child: Text('اكتب حرفين على الأقل', style: Nx.uiSmall.copyWith(fontSize: 12.5)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(Nx.gutter, 4, Nx.gutter, 24),
                    itemCount: _hits.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final h = _hits[i];
                      final book = Bible.books[h.book].name;
                      // نتيجة البحث على مادة كلود زي كل عنصر قابل للضغط.
                      return V3Pressable(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => V3ReaderPage(
                                bookIndex: h.book, chapter: h.chapter),
                          ),
                        ),
                        builder: (pressed) => Container(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        decoration: V3Claude.shell(radius: 18, pressed: pressed),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Text(book, style: Nx.uiSmall.copyWith(color: Nx.cyan, fontSize: 11.5, fontWeight: FontWeight.w700)),
                              const SizedBox(width: 6),
                              Nx.digits(Nx.arDigits('${h.chapter}:${h.verse}'), style: Nx.uiSmall.copyWith(color: Nx.ink45, fontSize: 11)),
                            ]),
                            const SizedBox(height: 8),
                            Text(
                              h.text,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: Nx.scripture(size: 16.5, height: 1.85),
                            ),
                          ],
                        ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
