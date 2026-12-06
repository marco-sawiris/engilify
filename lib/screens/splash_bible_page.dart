import 'package:flutter/material.dart';

/// صفحة من الإنجيل (نص فان دايك من bible.json) مرسومة كشاشة موبايل.
/// بتستخدم في رندر شاشة البداية: الموبايل في الصورة بيعرض الصفحة دي.
const Color _ink = Color(0xFF33261A);
const Color _inkSoft = Color(0xFF5E4A36);
const Color _gold = Color(0xFFA9761F);
const Color _goldSoft = Color(0xFFD9B24C);
const Color _paper = Color(0xFFF4E8CE);
const Color _paperLow = Color(0xFFE4D2AC);
const Color _hi = Color(0xFFEFD9A0);

String arabicDigits(int n) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}

class BiblePage extends StatelessWidget {
  const BiblePage({
    super.key,
    required this.book,
    required this.chapter,
    required this.verses,
    this.highlight,
  });

  final String book;
  final String chapter;
  final List<({int n, String t})> verses;
  final int? highlight;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: const Color(0xFFF4E8CE),
        child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_paper, _paper, _paperLow],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(56, 64, 56, 0),
              child: Column(
                children: [
                  Text(
                    book,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 60,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    chapter,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 36,
                      fontWeight: FontWeight.w500,
                      color: _gold,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(children: [
                    const Expanded(child: Divider(color: Color(0x55B8862B), thickness: 2)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Transform.rotate(
                        angle: 0.7853981634,
                        child: Container(width: 11, height: 11, color: _goldSoft),
                      ),
                    ),
                    const Expanded(child: Divider(color: Color(0x55B8862B), thickness: 2)),
                  ]),
                  const SizedBox(height: 30),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(50, 0, 50, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final v in verses) _verse(v.n, v.t),
                  ],
                ),
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }

  Widget _verse(int n, String t) {
    final on = highlight == n;
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: EdgeInsets.fromLTRB(14, on ? 16 : 4, 14, on ? 16 : 4),
      decoration: on
          ? const BoxDecoration(
              color: _hi,
              border: Border(right: BorderSide(color: _gold, width: 5)),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(10),
                bottomLeft: Radius.circular(10),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              arabicDigits(n),
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 32,
                fontWeight: FontWeight.w600,
                color: on ? _ink : _gold,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              t,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 52,
                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                color: on ? _ink : _inkSoft,
                height: 1.78,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
