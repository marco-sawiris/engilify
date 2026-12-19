import 'dart:async';

import 'package:flutter/material.dart';

import '../../bible.dart';
import 'live_pages.dart' show V3NavRoute, V3ReaderPage;
import 'v3.dart';

/// البحث بالشكل الجديد: خانة بحث بمادة كلود، فلاتر عهد، ونتائج بمراجع مضبوطة.
class V3SearchPage extends StatefulWidget {
  final String initialQuery;
  const V3SearchPage({super.key, this.initialQuery = ''});

  @override
  State<V3SearchPage> createState() => _V3SearchPageState();
}

class _V3SearchPageState extends State<V3SearchPage> {
  late final TextEditingController _ctl =
      TextEditingController(text: widget.initialQuery);
  final FocusNode _focus = FocusNode();
  Timer? _debounce;

  List<SearchHit> _all = const [];
  bool _searching = false;
  bool _focused = false;
  int _filter = 0;

  static const _filters = <String>[
    'الكل',
    'العهد القديم',
    'العهد الجديد',
    'القانونية الثانية',
  ];

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (mounted && _focus.hasFocus != _focused) {
        setState(() => _focused = _focus.hasFocus);
      }
    });
    final q = widget.initialQuery.trim();
    if (q.length >= 2) _run(q);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focus.dispose();
    _ctl.dispose();
    super.dispose();
  }

  /// بحث أثناء الكتابة (مش بس عند Enter) — باج ماركو ١٧ ديسمبر.
  void _onChanged(String v) {
    _debounce?.cancel();
    final q = v.trim();
    if (q.length < 2) {
      if (_all.isNotEmpty) setState(() => _all = const []);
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
      _all = hits;
      _searching = false;
    });
  }

  bool _keep(SearchHit h) {
    final b = Bible.books[h.book];
    return switch (_filter) {
      1 => b.ot && !b.deutero,
      2 => !b.ot,
      3 => b.deutero,
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    final hits = [for (final h in _all) if (_keep(h)) h];
    final typed = _ctl.text.trim().length >= 2;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(92)),
                children: [
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded,
                        onTap: () => Navigator.maybePop(context)),
                    const Spacer(),
                    V3PillHead(
                      title: 'البحث',
                      sub: _searching
                          ? 'بيدوّر…'
                          : (hits.isEmpty
                              ? null
                              // المحرك بيرجع ٣٠٠ كحد أقصى — بنقولها بصراحة
                              // بدل ما الرقم يبان إنه كل النتائج.
                              : (hits.length >= 300
                                  ? isolateDigits('أول 300 نتيجة')
                                  : arCount(hits.length, 'نتيجة واحدة',
                                      'نتيجتان', 'نتائج', 'نتيجة'))),
                    ),
                    const Spacer(),
                    const SizedBox(width: 36),
                  ]),
                  const SizedBox(height: 12),
                  // خانة البحث: نفس مادة كلود، والحافة سماوية وقت الكتابة.
                  Container(
                    height: V3.h(46),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: _focused
                        ? V3Claude.shell(radius: 23).copyWith(
                            border: Border.all(
                                color: V3.cyan.withValues(alpha: 0.85),
                                width: 1.2))
                        : V3Claude.shell(radius: 23),
                    child: Row(children: [
                      const Icon(Icons.search_rounded, size: 19, color: V3.cyan),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          key: const ValueKey('v3_search_field'),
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
                        SizedBox(
                            width: 16,
                            height: V3.h(16),
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: V3.cyan))
                      else if (_ctl.text.isNotEmpty)
                        V3Pressable(
                          onTap: () {
                            _ctl.clear();
                            setState(() => _all = const []);
                          },
                          builder: (p) => const Icon(Icons.close_rounded,
                              size: 17, color: V3.ink3),
                        ),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  // سطر واحد بيتسحب أفقيًا: الأربع فلاتر أطول من عرض الشاشة،
                  // والالتفاف كان بيسيب شرِيحة لوحدها في سطر تاني.
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(children: [
                      for (var i = 0; i < _filters.length; i++) ...[
                        V3Pressable(
                          onTap: () => setState(() => _filter = i),
                          builder: (p) =>
                              V3ClaudeChip(_filters[i], on: i == _filter),
                        ),
                        if (i < _filters.length - 1) const SizedBox(width: 7),
                      ],
                    ]),
                  ),
                  const SizedBox(height: 14),
                  if (!typed)
                    Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Center(
                        child: Column(children: [
                          const Icon(Icons.search_rounded,
                              size: 34, color: V3.ink3),
                          const SizedBox(height: 10),
                          Text('اكتب حرفين على الأقل',
                              style: V3.ui(12.5, FontWeight.w500, V3.ink3)),
                        ]),
                      ),
                    )
                  else if (!_searching && hits.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Center(
                        child: Text('مفيش نتائج للكلمة دي',
                            style: V3.ui(12.5, FontWeight.w500, V3.ink3)),
                      ),
                    )
                  else
                    for (final h in hits) ...[
                      V3Pressable(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => V3ReaderPage(
                                bookIndex: h.book,
                                chapter: h.chapter,
                                startVerse: h.verse),
                          ),
                        ),
                        builder: (p) => Container(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                          decoration: V3Claude.row(radius: 16, pressed: p),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  Text(Bible.books[h.book].name,
                                      style: V3.ui(12.5, FontWeight.w700, V3.cyan)),
                                  const SizedBox(width: 6),
                                  Text(ltr('${h.chapter}:${h.verse}'),
                                      style: V3.ui(11, FontWeight.w600, V3.ink2)),
                                  const Spacer(),
                                  const Icon(Icons.chevron_right_rounded,
                                      size: 18, color: V3.ink3),
                                ]),
                                const SizedBox(height: 6),
                                Text(
                                  tidyPunct(h.text),
                                  textDirection: TextDirection.rtl,
                                  textAlign: TextAlign.right,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.scripture.copyWith(
                                      fontSize: 15.5, height: 1.85),
                                ),
                              ]),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
            V3Nav(active: 1, onPick: (i) => V3NavRoute.open(context, i)),
          ]),
        ),
      ),
    );
  }
}
