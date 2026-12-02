import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'player_test.dart' show loadCairo;

const cyan = Color(0xFF20C7E8);
const names = ['برسوم القمص إسحق', 'بولس ملاك', 'عادل ماهر', 'فريق الشهيد العظيم أبو فام', 'جرجس فلتاؤس', 'ساتر ميخائيل'];
const hours = ['صلاة باكر', 'الساعة الثالثة', 'الساعة السادسة', 'الساعة التاسعة', 'صلاة الغروب', 'صلاة النوم', 'صلاة نصف الليل'];

Widget chip(String n, bool sel) => SizedBox(
      width: 96,
      child: Column(children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF0B1B3A),
            border: Border.all(color: sel ? cyan : Colors.white24, width: sel ? 2.5 : 1.2),
            boxShadow: sel ? [BoxShadow(color: cyan.withValues(alpha: 0.35), blurRadius: 18)] : null,
          ),
          child: Icon(Icons.record_voice_over_rounded, color: sel ? cyan : Colors.white70, size: 30),
        ),
        const SizedBox(height: 8),
        Text(n, textAlign: TextAlign.center, maxLines: 2, style: TextStyle(color: sel ? Colors.white : Colors.white70, fontSize: 12, fontWeight: sel ? FontWeight.w700 : FontWeight.w500)),
      ]),
    );

void main() {
  testWidgets('agp3', (t) async {
    await t.runAsync(loadCairo);
    t.view.physicalSize = const Size(720, 1280);
    t.view.devicePixelRatio = 2;
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Cairo'),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: Container(
            decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF071B3B), Color(0xFF030711)])),
            child: SafeArea(
              child: ListView(padding: const EdgeInsets.fromLTRB(18, 20, 18, 20), children: [
                const Text('الأجبية', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Container(width: 56, height: 3, color: cyan),
                const SizedBox(height: 18),
                const Text('اختر القارئ', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 16, alignment: WrapAlignment.start, children: [for (var i = 0; i < names.length; i++) chip(names[i], i == 3)]),
                const SizedBox(height: 22),
                const Text('الصلوات السبع بصوت فريق الشهيد العظيم أبو فام', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                for (var i = 0; i < hours.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)))),
                    child: Row(children: [
                      Container(width: 38, height: 38, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cyan, width: 1.5)), child: const Icon(Icons.play_arrow_rounded, color: cyan, size: 24)),
                      const SizedBox(width: 14),
                      Text(hours[i], style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                    ]),
                  ),
              ]),
            ),
          ),
        ),
      ),
    ));
    await t.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agp3.png'));
  });
}
