import 'dart:ui';
import 'package:flutter/material.dart';

import '../bible.dart';

/// ألوان التصميم المعتمد للقارئ الجديد.
const Color readerNavy = Color(0xFF071B3B);
const Color readerCyan = Color(0xFF20C7E8);

/// قارئ الكتاب المقدس — نسخة التصميم (معاينة بصرية).
/// كل النصوص بتيجي من بيانات الكتاب المحلية نفسها، مش نص مكتوب بالإيد.
class ReaderV2Screen extends StatefulWidget {
  final String bookName;
  final int chapter;
  final List<String> verses;
  /// حالة العرض: آية محددة وشريط التحديد ظاهر.
  final bool selectionMode;
  /// حالة العرض: المشغل شغال ونافذة حجم الخط مفتوحة.
  final bool playerOn;
  final bool fontSheet;
  const ReaderV2Screen({
    super.key,
    required this.bookName,
    required this.chapter,
    required this.verses,
    this.selectionMode = false,
    this.playerOn = false,
    this.fontSheet = false,
  });

  @override
  State<ReaderV2Screen> createState() => _ReaderV2ScreenState();
}

class _ReaderV2ScreenState extends State<ReaderV2Screen> {
  late double _fs = 21;
  int _selected = 3;

  String _ar(int n) {
    const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return '$n'.split('').map((c) => d[int.parse(c)]).join();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: readerNavy,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF0A2450), readerNavy, Color(0xFF04122A)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _topBar(),
                Expanded(child: _text()),
                if (widget.selectionMode) _selectionBar(),
                _playerBar(),
              ],
            ),
          ),
          if (widget.fontSheet)
            Positioned(left: 0, right: 0, bottom: widget.playerOn ? 128 : 0, child: _fontSheet()),
        ],
      ),
    );
  }

  Widget _topBar() {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x1AFFFFFF))),
      ),
      child: Row(
        children: [
          _icon(Icons.arrow_forward_rounded),
          const SizedBox(width: 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(widget.bookName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontFamily: 'Cairo', color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text('الإصحاح ${_ar(widget.chapter)}',
                    style: const TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 11.5)),
              ],
            ),
          ),
          _icon(Icons.bookmark_border_rounded),
          _icon(Icons.tune_rounded),
          _icon(Icons.format_size_rounded, on: widget.fontSheet),
          _icon(Icons.settings_outlined),
        ],
      ),
    );
  }

  Widget _icon(IconData i, {bool on = false}) => SizedBox(
        width: 48,
        height: 48,
        child: Icon(i, size: 22, color: on ? readerCyan : const Color(0xE6FFFFFF)),
      );

  Widget _text() {
    return ListView.builder(
      // مساحة سفلية = ارتفاع شريط التحديد لما يظهر، عشان آخر آية تفضل ظاهرة كاملة فوقه.
      padding: EdgeInsets.fromLTRB(18, 16, 18, widget.selectionMode ? 104 : 24),
      itemCount: widget.verses.length,
      itemBuilder: (_, i) {
        final sel = widget.selectionMode && i == _selected;
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: sel ? readerCyan.withValues(alpha: 0.10) : null,
            borderRadius: BorderRadius.circular(16),
            border: Border(right: BorderSide(color: sel ? readerCyan : Colors.transparent, width: 2.5)),
          ),
          child: _verseText(i, widget.verses[i], highlightWord: sel),
        );
      },
    );
  }

  /// نص الآية بخط الآيات: رقم الآية سماوي في أول الآية (زي المصاحف)،
  /// وفي الآية المحددة كلمة واحدة متميزة (زي تمييز الكلمات مع الصوت).
  Widget _verseText(int index, String s, {bool highlightWord = false}) {
    final base = TextStyle(
        fontFamily: 'Amiri', color: const Color(0xF2FFFFFF), fontSize: _fs, height: 2.0);
    final num = base.copyWith(
        fontFamily: 'Cairo', color: readerCyan, fontSize: _fs * 0.56, fontWeight: FontWeight.w800);
    final words = s.split(' ');
    final at = words.length > 3 ? 2 : 0;
    return RichText(
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.justify,
      text: TextSpan(style: base, children: [
        TextSpan(text: '${_ar(index + 1)} ', style: num),
        if (!highlightWord) TextSpan(text: s)
        else
          for (var i = 0; i < words.length; i++)
            TextSpan(
              text: i == words.length - 1 ? words[i] : '${words[i]} ',
              style: i == at
                  ? base.copyWith(
                      backgroundColor: readerCyan.withValues(alpha: 0.18),
                      color: Colors.white,
                      fontWeight: FontWeight.w700)
                  : null,
            ),
      ]),
    );
  }

  Widget _glass({required Widget child, double radius = 20, EdgeInsets? pad}) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: pad ?? const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Colors.white.withValues(alpha: 0.10), const Color(0xFF0A1F42).withValues(alpha: 0.97)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
            ),
            child: child,
          ),
        ),
      );

  Widget _selectionBar() {
    Widget act(IconData i, String label) => Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(i, size: 20, color: Colors.white),
              const SizedBox(height: 5),
              Text(label,
                  style: const TextStyle(fontFamily: 'Cairo', color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700)),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      child: _glass(
        pad: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        child: Row(children: [
          act(Icons.copy_rounded, 'نسخ'),
          act(Icons.ios_share_rounded, 'مشاركة'),
          act(Icons.border_color_outlined, 'تظليل'),
          act(Icons.bookmark_add_outlined, 'علامة'),
        ]),
      ),
    );
  }

  Widget _playerBar() {
    Widget side(IconData i) => SizedBox(width: 44, height: 44, child: Icon(i, size: 22, color: Colors.white70));
    Widget chip(IconData i, String t) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(i, size: 14, color: readerCyan),
            const SizedBox(width: 5),
            Text(t,
                style: const TextStyle(
                    fontFamily: 'Cairo', color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        );
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF061733),
        border: Border(top: BorderSide(color: Color(0x1FFFFFFF))),
      ),
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
      child: Column(
        children: [
          Row(children: [
            side(Icons.skip_next_rounded),
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: readerCyan, shape: BoxShape.circle),
              child: Icon(widget.playerOn ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: const Color(0xFF061733), size: 26),
            ),
            side(Icons.skip_previous_rounded),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: 0.42,
                      minHeight: 4,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation(readerCyan),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('١٢:٤٠',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 10.5)),
                    Text('٣٠:١٠',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 10.5)),
                  ]),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            chip(Icons.speed_rounded, '١.٠×'),
            const SizedBox(width: 8),
            chip(Icons.graphic_eq_rounded, 'أصوات محيطة'),
            const SizedBox(width: 8),
            chip(Icons.bedtime_outlined, 'مؤقت النوم'),
          ]),
        ],
      ),
    );
  }

  Widget _fontSheet() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
      child: _glass(
        radius: 24,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.24), borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Row(children: [
              const Icon(Icons.format_size_rounded, color: readerCyan, size: 18),
              const SizedBox(width: 8),
              const Text('حجم الخط',
                  style: TextStyle(
                      fontFamily: 'Cairo', color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${_ar(_fs.round())}',
                  style: const TextStyle(
                      fontFamily: 'Cairo', color: readerCyan, fontSize: 13, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: const LinearProgressIndicator(
                value: 0.5,
                minHeight: 4,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation(readerCyan),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text('في البدء كان الكلمة',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: TextStyle(fontFamily: 'Amiri', color: const Color(0xF2FFFFFF), fontSize: _fs, height: 1.9)),
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.20)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('إلغاء',
                      style: TextStyle(fontFamily: 'Cairo', color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    backgroundColor: readerCyan,
                    foregroundColor: const Color(0xFF061733),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('تم',
                      style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800)),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
