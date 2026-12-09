import 'dart:ui';
import 'package:flutter/material.dart';

/// ألوان التصميم المعتمد للقارئ: كحلي داكن + سماوي، ومن غير ذهبي/أخضر/بنفسجي.
const Color readerNavy = Color(0xFF071B3B);
const Color readerCyan = Color(0xFF20C7E8);
const Color readerInk = Color(0xF2FFFFFF);

/// نوافذ القارئ الزجاجية.
enum ReaderSheet { none, font, background, ambient, tools }

/// قارئ الكتاب المقدس — نسخة التصميم على فرع منفصل (معاينة بصرية).
/// النصوص بتيجي من بيانات الكتاب المحلية نفسها، مش مكتوبة بالإيد.
class ReaderV2Screen extends StatefulWidget {
  final String bookName;
  final int chapter;
  final List<String> verses;
  /// آية محددة وشريط التحديد العايم ظاهر.
  final bool selectionMode;
  /// المشغل شغال (زرار إيقاف).
  final bool playerOn;
  /// نافذة زجاجية مفتوحة.
  final ReaderSheet sheet;
  const ReaderV2Screen({
    super.key,
    required this.bookName,
    required this.chapter,
    required this.verses,
    this.selectionMode = false,
    this.playerOn = false,
    this.sheet = ReaderSheet.none,
  });

  @override
  State<ReaderV2Screen> createState() => _ReaderV2ScreenState();
}

class _ReaderV2ScreenState extends State<ReaderV2Screen> {
  double _fs = 21;
  int _selected = 3;
  int _bg = 0;
  int _ambient = 1;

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
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: _bgs[_bg],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _topBar(),
                Expanded(child: _text()),
                _player(),
              ],
            ),
          ),
          if (widget.sheet != ReaderSheet.none)
            Positioned.fill(
              child: GestureDetector(
                onTap: () {},
                child: Container(color: const Color(0x66000000)),
              ),
            ),
          if (widget.sheet != ReaderSheet.none)
            Positioned(left: 0, right: 0, bottom: 0, child: _sheetFor(widget.sheet)),
        ],
      ),
    );
  }

  static const List<List<Color>> _bgs = [
    [Color(0xFF0A2450), readerNavy, Color(0xFF04122A)],
    [Color(0xFF071B3B), Color(0xFF061733), Color(0xFF030E1F)],
    [Color(0xFF102A4C), Color(0xFF0A1E38), Color(0xFF051224)],
    [Color(0xFF0C2C46), Color(0xFF071F33), Color(0xFF04121E)],
    [Color(0xFF14233B), Color(0xFF0C1728), Color(0xFF060D18)],
    [Color(0xFF1B1B22), Color(0xFF121218), Color(0xFF08080C)],
  ];

  // ---------------------------------------------------------------- Top bar
  Widget _topBar() {
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x1AFFFFFF)))),
      child: Row(
        children: [
          _tbIcon(Icons.arrow_forward_rounded),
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
          _tbIcon(Icons.bookmark_border_rounded),
          _tbIcon(Icons.tune_rounded, on: widget.sheet == ReaderSheet.tools),
          _tbIcon(Icons.format_size_rounded, on: widget.sheet == ReaderSheet.font),
          _tbIcon(Icons.settings_outlined, on: widget.sheet == ReaderSheet.background),
        ],
      ),
    );
  }

  Widget _tbIcon(IconData i, {bool on = false}) => SizedBox(
        width: 48,
        height: 48,
        child: Icon(i, size: 22, color: on ? readerCyan : const Color(0xE6FFFFFF)),
      );

  // ------------------------------------------------------------------- Text
  Widget _text() {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(18, 16, 18, widget.selectionMode ? 132 : 24),
      itemCount: widget.verses.length + (widget.selectionMode ? 1 : 0),
      itemBuilder: (_, raw) {
        // سطر إضافي فوق الآية المحددة فيه شريط التحديد العايم (زي ref5).
        if (widget.selectionMode && raw == _selected) return _floatToolbar();
        final i = widget.selectionMode && raw > _selected ? raw - 1 : raw;
        if (i >= widget.verses.length) return const SizedBox.shrink();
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

  Widget _verseText(int index, String s, {bool highlightWord = false}) {
    final base = TextStyle(fontFamily: 'Amiri', color: readerInk, fontSize: _fs, height: 2.0);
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

  /// شريط التحديد: بليل غامق عايم بأيقونات بس (مرجع ref5).
  Widget _floatToolbar() {
    Widget it(IconData i) => SizedBox(
          width: 44,
          height: 44,
          child: Icon(i, size: 20, color: const Color(0xF2FFFFFF)),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 2),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xF2101C30),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 18, offset: const Offset(0, 6))],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            it(Icons.copy_rounded),
            it(Icons.border_color_outlined),
            it(Icons.ios_share_rounded),
            it(Icons.bookmark_add_outlined),
          ]),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- Player
  Widget _glass({required Widget child, double radius = 22, EdgeInsets? pad, double fill = 0.96}) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: pad ?? const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Colors.white.withValues(alpha: 0.10), const Color(0xFF0A1F42).withValues(alpha: fill)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: child,
          ),
        ),
      );

  Widget _player() {
    Widget round(IconData i, {double size = 40, bool primary = false, Color? color}) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primary ? readerCyan.withValues(alpha: 0.92) : Colors.white.withValues(alpha: 0.10),
            border: Border.all(color: Colors.white.withValues(alpha: primary ? 0.0 : 0.16)),
          ),
          child: Icon(i, size: size * 0.5, color: color ?? Colors.white),
        );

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

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: _glass(
        pad: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              const Expanded(
                flex: 3,
                child: Text('إنجيل يوحنا · الإصحاح ٣',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: 'Cairo', color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
              ),
              Text('١٢:٤٠',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontFamily: 'Cairo', color: Color(0xB3FFFFFF), fontSize: 11)),
              const SizedBox(width: 10),
              Text('٣٠:١٠',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontFamily: 'Cairo', color: Color(0x80FFFFFF), fontSize: 11)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: const LinearProgressIndicator(
                value: 0.42,
                minHeight: 4,
                backgroundColor: Color(0x33FFFFFF),
                valueColor: AlwaysStoppedAnimation(readerCyan),
              ),
            ),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              round(Icons.skip_next_rounded),
              const SizedBox(width: 18),
              round(widget.playerOn ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 52, primary: true, color: const Color(0xFF061733)),
              const SizedBox(width: 18),
              round(Icons.skip_previous_rounded),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              chip(Icons.speed_rounded, '١.٠×'),
              const SizedBox(width: 8),
              chip(Icons.graphic_eq_rounded, 'أصوات محيطة'),
              const SizedBox(width: 8),
              chip(Icons.bedtime_outlined, 'مؤقت النوم'),
            ]),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------------- Sheets
  Widget _sheetFor(ReaderSheet s) {
    switch (s) {
      case ReaderSheet.font:
        return _fontSheet();
      case ReaderSheet.background:
        return _bgSheet();
      case ReaderSheet.ambient:
        return _ambientSheet();
      case ReaderSheet.tools:
        return _toolsSheet();
      case ReaderSheet.none:
        return const SizedBox.shrink();
    }
  }

  Widget _sheetShell({required String title, required IconData icon, required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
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
              Icon(icon, color: readerCyan, size: 18),
              const SizedBox(width: 8),
              Text(title,
                  style: const TextStyle(
                      fontFamily: 'Cairo', color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _fontSheet() {
    return _sheetShell(title: 'حجم الخط', icon: Icons.format_size_rounded, children: [
      Row(children: [
        const Text('أ',
            style: TextStyle(fontFamily: 'Amiri', color: Color(0x99FFFFFF), fontSize: 14)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: const LinearProgressIndicator(
                value: 0.5,
                minHeight: 4,
                backgroundColor: Color(0x33FFFFFF),
                valueColor: AlwaysStoppedAnimation(readerCyan),
              ),
            ),
          ),
        ),
        const Text('أ',
            style: TextStyle(fontFamily: 'Amiri', color: Colors.white, fontSize: 24)),
      ]),
      const SizedBox(height: 14),
      Text('في البدء كان الكلمة',
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: TextStyle(fontFamily: 'Amiri', color: readerInk, fontSize: _fs, height: 1.9)),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _sheetBtn('إلغاء', false)),
        const SizedBox(width: 10),
        Expanded(child: _sheetBtn('تم', true)),
      ]),
    ]);
  }

  Widget _sheetBtn(String t, bool primary) {
    final style = TextStyle(
        fontFamily: 'Cairo',
        color: primary ? const Color(0xFF061733) : Colors.white,
        fontWeight: primary ? FontWeight.w800 : FontWeight.w700,
        fontSize: 13.5);
    return SizedBox(
      height: 48,
      child: primary
          ? FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: readerCyan,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(t, style: style),
            )
          : OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.white.withValues(alpha: 0.20)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(t, style: style),
            ),
    );
  }

  Widget _bgSheet() {
    const names = ['كحلي داكن', 'كحلي ليلي', 'أزرق عميق', 'بحر', 'رمادي كحلي', 'أسود'];
    return _sheetShell(title: 'الخلفية', icon: Icons.wallpaper_rounded, children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (var i = 0; i < _bgs.length; i++)
            Column(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: _bgs[i]),
                  border: Border.all(
                      color: i == _bg ? readerCyan : Colors.white.withValues(alpha: 0.16),
                      width: i == _bg ? 2 : 1),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 62,
                child: Text(names[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        color: i == _bg ? readerCyan : const Color(0x99FFFFFF),
                        fontSize: 9.5)),
              ),
            ]),
        ],
      ),
    ]);
  }

  Widget _ambientSheet() {
    const items = [
      (Icons.water_drop_outlined, 'مطر و رعد'),
      (Icons.waves_rounded, 'أمواج البحر'),
      (Icons.air_rounded, 'رياح'),
      (Icons.forest_outlined, 'عصافير الغابة'),
      (Icons.nights_stay_outlined, 'هدوء الليل'),
    ];
    return _sheetShell(title: 'الأصوات المحيطة', icon: Icons.graphic_eq_rounded, children: [
      for (var i = 0; i < items.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: i == _ambient ? readerCyan.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: i == _ambient ? readerCyan.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(children: [
              Icon(items[i].$1, size: 20, color: i == _ambient ? readerCyan : const Color(0xB3FFFFFF)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(items[i].$2,
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        color: i == _ambient ? readerCyan : Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
              ),
              Icon(i == _ambient ? Icons.pause_circle_filled_rounded : Icons.play_circle_outline_rounded,
                  size: 24, color: i == _ambient ? readerCyan : const Color(0x99FFFFFF)),
            ]),
          ),
        ),
    ]);
  }

  Widget _toolsSheet() {
    const rows = [
      (Icons.center_focus_strong_outlined, 'وضع التركيز', true),
      (Icons.text_fields_rounded, 'تشكيل النص', true),
      (Icons.record_voice_over_outlined, 'تمييز الكلمات مع الصوت', true),
      (Icons.screen_lock_portrait_outlined, 'منع قفل الشاشة', false),
      (Icons.bedtime_outlined, 'مؤقت النوم', false),
    ];
    return _sheetShell(title: 'أدوات القراءة', icon: Icons.tune_rounded, children: [
      for (final r in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(children: [
            Icon(r.$1, size: 19, color: const Color(0xB3FFFFFF)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(r.$2,
                  style: const TextStyle(
                      fontFamily: 'Cairo', color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
            ),
            Container(
              width: 42,
              height: 24,
              padding: const EdgeInsets.all(3),
              alignment: r.$3 ? Alignment.centerLeft : Alignment.centerRight,
              decoration: BoxDecoration(
                color: r.$3 ? readerCyan : Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              ),
            ),
          ]),
        ),
    ]);
  }
}
