import 'dart:ui';
import 'package:flutter/material.dart';

import 'reader_v2_screen.dart' show readerNavy, readerCyan, readerInk;

/// شاشات الأجبية بنفس لغة تصميم القارئ: كحلي #071B3B وسماوي #20C7E8، أسطح زجاجية،
/// هوامش 18، أزرار 48، radius 16-24، ومن غير إطار في إطار.
enum AgpeyaV2Mode { hub, parts, reading }

/// حالة شريط الاستماع.
enum AgpeyaV2Audio { none, choice, playing }

class AgpeyaV2Screen extends StatelessWidget {
  final AgpeyaV2Mode mode;
  final AgpeyaV2Audio audio;
  /// (عنوان الجزء، نصه) — بتيجي من ملف محتوى الأجبية نفسه.
  final List<(String, String)> sections;
  final int current;
  final String hourTitle;
  const AgpeyaV2Screen({
    super.key,
    this.mode = AgpeyaV2Mode.hub,
    this.audio = AgpeyaV2Audio.none,
    this.sections = const [],
    this.current = 5,
    this.hourTitle = 'الساعة السادسة',
  });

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
                Expanded(child: _body()),
                if (mode != AgpeyaV2Mode.hub && audio != AgpeyaV2Audio.none) _audioBar(),
                if (mode == AgpeyaV2Mode.reading) _bottomNav(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topBar() {
    final title = switch (mode) {
      AgpeyaV2Mode.hub => 'الأجبية',
      AgpeyaV2Mode.parts => hourTitle,
      AgpeyaV2Mode.reading => hourTitle,
    };
    final sub = switch (mode) {
      AgpeyaV2Mode.hub => 'صلوات السواعي · برسوم القمص إسحق',
      AgpeyaV2Mode.parts => '${_ar(sections.length)} جزء',
      AgpeyaV2Mode.reading => 'الجزء ${_ar(current + 1)} من ${_ar(sections.length)}',
    };
    return Container(
      height: 62,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x1AFFFFFF)))),
      child: Row(children: [
        _icon(Icons.arrow_forward_rounded),
        const SizedBox(width: 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontFamily: 'Cairo', color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 11.5)),
            ],
          ),
        ),
        if (mode == AgpeyaV2Mode.hub) _icon(Icons.search_rounded),
        if (mode == AgpeyaV2Mode.reading) _icon(Icons.format_size_rounded),
        _icon(Icons.more_vert_rounded),
      ]),
    );
  }

  Widget _icon(IconData i) =>
      SizedBox(width: 48, height: 48, child: Icon(i, size: 22, color: const Color(0xE6FFFFFF)));

  Widget _body() => switch (mode) {
        AgpeyaV2Mode.hub => _hub(),
        AgpeyaV2Mode.parts => _parts(),
        AgpeyaV2Mode.reading => _reading(),
      };

  // ------------------------------------------------------------------ Hub
  Widget _hub() {
    const readers = ['برسوم القمص إسحق', 'بولس ملاك', 'عادل ماهر', 'فريق أبو فام', 'جرجس فلتاؤس'];
    const prayers = [
      ('باكر', 'الساعة الأولى', '٦ ص', Icons.wb_twilight_rounded),
      ('الساعة الثالثة', 'الساعة الثالثة', '٩ ص', Icons.light_mode_outlined),
      ('الساعة السادسة', 'الساعة السادسة', '١٢ م', Icons.wb_sunny_outlined),
      ('الساعة التاسعة', 'الساعة التاسعة', '٣ م', Icons.wb_sunny_rounded),
      ('الغروب', 'الساعة الحادية عشر', '٦ م', Icons.nights_stay_outlined),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
      children: [
        SizedBox(
          height: 96,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: readers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) => Column(children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: readerCyan.withValues(alpha: i == 0 ? 0.16 : 0.06),
                  border: Border.all(
                      color: i == 0 ? readerCyan : Colors.white.withValues(alpha: 0.14),
                      width: i == 0 ? 2 : 1),
                ),
                child: Center(
                  child: Text(readers[i].characters.first,
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          color: i == 0 ? readerCyan : const Color(0xB3FFFFFF),
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 66,
                child: Text(readers[i],
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Cairo',
                        color: i == 0 ? readerCyan : const Color(0x99FFFFFF),
                        fontSize: 9.5,
                        height: 1.3)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        _glass(
          radius: 18,
          pad: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            const Icon(Icons.search_rounded, color: readerCyan, size: 20),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('ابحث في صلوات الأجبية',
                  style: TextStyle(fontFamily: 'Cairo', color: Color(0x80FFFFFF), fontSize: 13.5)),
            ),
            const SizedBox(width: 6),
          ]),
        ),
        const SizedBox(height: 20),
        Row(children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(color: readerCyan, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 8),
          const Text('صلوات النهار',
              style: TextStyle(
                  fontFamily: 'Cairo', color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
          const Spacer(),
          const Text('٥ صلوات',
              style: TextStyle(fontFamily: 'Cairo', color: Color(0x80FFFFFF), fontSize: 11.5)),
        ]),
        const SizedBox(height: 12),
        for (var i = 0; i < prayers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _glass(
              radius: 18,
              pad: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: readerCyan.withValues(alpha: 0.10),
                  ),
                  child: Icon(prayers[i].$4, size: 21, color: readerCyan),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(prayers[i].$1,
                        style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Colors.white,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Row(children: [
                      Text(prayers[i].$2,
                          style: const TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 11)),
                      const SizedBox(width: 8),
                      Container(width: 3, height: 3, decoration: const BoxDecoration(color: Color(0x66FFFFFF), shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Text(prayers[i].$3,
                          style: const TextStyle(fontFamily: 'Cairo', color: readerCyan, fontSize: 11, fontWeight: FontWeight.w700)),
                    ]),
                  ]),
                ),
                Icon(Icons.play_arrow_rounded, size: 24, color: readerCyan),
                const SizedBox(width: 4),
                const Icon(Icons.download_rounded, size: 20, color: Color(0x99FFFFFF)),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_left_rounded, size: 22, color: Color(0x80FFFFFF)),
              ]),
            ),
          ),
      ],
    );
  }

  // ---------------------------------------------------------------- Parts
  Widget _parts() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
      itemCount: sections.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (_, i) {
        final on = i == current;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: on ? readerCyan.withValues(alpha: 0.10) : Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(16),
            border: Border(right: BorderSide(color: on ? readerCyan : Colors.transparent, width: 2.5)),
          ),
          child: Row(children: [
            SizedBox(
              width: 30,
              child: Text(_ar(i + 1),
                  style: const TextStyle(
                      fontFamily: 'Cairo', color: readerCyan, fontSize: 12.5, fontWeight: FontWeight.w800)),
            ),
            Expanded(
              child: Text(sections[i].$1,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      color: on ? readerCyan : Colors.white,
                      fontSize: 14.5,
                      fontWeight: on ? FontWeight.w800 : FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_left_rounded, size: 20, color: Color(0x66FFFFFF)),
          ]),
        );
      },
    );
  }

  // -------------------------------------------------------------- Reading
  Widget _reading() {
    final body = current < sections.length ? sections[current].$2 : '';
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
      children: [
        Text(sections.length > current ? sections[current].$1 : '',
            style: const TextStyle(
                fontFamily: 'Cairo', color: readerCyan, fontSize: 13, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Text(body,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.justify,
            style: const TextStyle(fontFamily: 'Amiri', color: readerInk, fontSize: 20, height: 2.0)),
      ],
    );
  }

  // ----------------------------------------------------------------- Bars
  Widget _audioBar() {
    final playing = audio == AgpeyaV2Audio.playing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
      child: _glass(
        radius: 20,
        pad: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: playing
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: readerCyan.withValues(alpha: 0.12)),
                    child: const Icon(Icons.graphic_eq_rounded, size: 20, color: readerCyan),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('دلوقتي: (١) المزمور الثالث والستون',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontFamily: 'Cairo', color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
                      SizedBox(height: 3),
                      Text('صلاة الساعة السادسة · جاهز أوفلاين',
                          style: TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 10.5)),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: readerCyan, shape: BoxShape.circle),
                    child: const Icon(Icons.pause_rounded, size: 24, color: Color(0xFF061733)),
                  ),
                ]),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: const LinearProgressIndicator(
                    value: 0.28,
                    minHeight: 4,
                    backgroundColor: Color(0x33FFFFFF),
                    valueColor: AlwaysStoppedAnimation(readerCyan),
                  ),
                ),
                const SizedBox(height: 6),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('١٨:٥٣',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 10.5)),
                  Text('٤٦:٠٧',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontFamily: 'Cairo', color: Color(0x80FFFFFF), fontSize: 10.5)),
                ]),
              ])
            : Column(mainAxisSize: MainAxisSize.min, children: [
                Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: readerCyan.withValues(alpha: 0.12)),
                    child: const Icon(Icons.headphones_rounded, size: 20, color: readerCyan),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('استماع: صلاة الساعة السادسة',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontFamily: 'Cairo', color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w800)),
                      SizedBox(height: 3),
                      Text('تحميل واستماع أوفلاين، أو بث مباشر',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 10.5)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: _barBtn('تحميل الساعة', true)),
                  const SizedBox(width: 8),
                  Expanded(child: _barBtn('اسمع من غير تحميل', false)),
                ]),
              ]),
      ),
    );
  }

  Widget _barBtn(String t, bool primary) => SizedBox(
        height: 40,
        child: primary
            ? FilledButton(
                onPressed: () {},
                style: FilledButton.styleFrom(
                  backgroundColor: readerCyan,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(t,
                    style: const TextStyle(
                        fontFamily: 'Cairo', color: Color(0xFF061733), fontSize: 11.5, fontWeight: FontWeight.w800)),
              )
            : OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(t,
                    style: const TextStyle(
                        fontFamily: 'Cairo', color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
              ),
      );

  Widget _bottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Row(children: [
        // العداد كأجزاء منفصلة عشان الأرقام العربية ماتتقلبش في سياق RTL.
        SizedBox(
          width: 64,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(_ar(current + 1),
                style: const TextStyle(fontFamily: 'Cairo', color: Color(0xB3FFFFFF), fontSize: 11.5)),
            const Text(' / ', style: TextStyle(fontFamily: 'Cairo', color: Color(0x66FFFFFF), fontSize: 11.5)),
            Text(_ar(sections.length),
                style: const TextStyle(fontFamily: 'Cairo', color: Color(0x99FFFFFF), fontSize: 11.5)),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.07),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
                ),
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.arrow_back_rounded, size: 18, color: readerCyan),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                      'التالي: ${current + 1 < sections.length ? sections[current + 1].$1 : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: 'Cairo', color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _glass({required Widget child, double radius = 20, EdgeInsets? pad}) => ClipRRect(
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
                colors: [Colors.white.withValues(alpha: 0.10), const Color(0xFF0A1F42).withValues(alpha: 0.96)],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: child,
          ),
        ),
      );
}
