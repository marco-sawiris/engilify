import 'dart:async';

import 'package:flutter/material.dart';

import '../bible.dart';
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
  bool _focused = false;
  final FocusNode _focus = FocusNode();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted && _focus.hasFocus != _focused) {
        setState(() => _focused = _focus.hasFocus);
      }
    });
    if (widget.initialQuery.trim().length >= 2) _run(widget.initialQuery);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focus.dispose();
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.ground,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
              child: Row(children: [
                V3IconBtn(Icons.chevron_left_rounded, onTap: () => Navigator.maybePop(context)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('البحث', style: V3.ui(16, FontWeight.w800, V3.ink)),
                    if (_hits.isNotEmpty)
                      Text('${_hits.length} نتيجة', style: V3.ui(11, FontWeight.w500, V3.ink2)),
                  ]),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                // إطار واحد بس: حافة الكارت نفسها بتبقى سماوية وقت الكتابة،
                // ومفيش إطار تاني جوه على الـTextField (ماركو ١٨/١٢).
                decoration: _focused
                    ? V3Claude.shell(radius: 16).copyWith(
                        border: Border.all(
                            color: V3.cyan.withValues(alpha: 0.85), width: 1.2))
                    : V3Claude.shell(radius: 16),
                child: Row(children: [
                  const Icon(Icons.search_rounded, size: 20, color: V3.cyan),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('search_field'),
                      controller: _ctl,
                      focusNode: _focus,
                      textDirection: TextDirection.rtl,
                      style: V3.ui(13.5, FontWeight.w500, V3.ink),
                      cursorColor: V3.cyan,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        hintText: 'اكتب كلمة أو جزء من آية',
                        hintStyle: V3.ui(13, FontWeight.w400, V3.ink3),
                      ),
                      onChanged: _onChanged,
                      onSubmitted: (v) {
                        if (v.trim().length >= 2) _run(v);
                      },
                    ),
                  ),
                  if (_searching)
                    const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: V3.cyan)),
                ]),
              ),
            ),
            Expanded(
              child: _hits.isEmpty
                  ? Center(child: Text('اكتب حرفين على الأقل', style: V3.ui(12.5, FontWeight.w500, V3.ink3)))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                      itemCount: _hits.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final h = _hits[i];
                        final book = Bible.books[h.book].name;
                        return V3Pressable(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => V3ReaderPage(
                                  bookIndex: h.book,
                                  chapter: h.chapter,
                                  startVerse: h.verse),
                            ),
                          ),
                          builder: (pressed) => V3GlassBox(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            decoration: V3Claude.shell(radius: 18, pressed: pressed),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Text(book, style: V3.ui(11.5, FontWeight.w700, V3.cyan)),
                                  const SizedBox(width: 6),
                                  Text(isolateDigits('${h.chapter}:${h.verse}'),
                                      style: V3.ui(11, FontWeight.w500, V3.ink2)),
                                ]),
                                const SizedBox(height: 8),
                                Text(
                                  h.text,
                                  textAlign: TextAlign.right,
                                  textDirection: TextDirection.rtl,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.scripture.copyWith(fontSize: 16.5, height: 1.85),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ]),
        ),
      ),
    );
  }
}
