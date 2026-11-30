import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'player_test.dart' show loadCairo;

const cyan = Color(0xFF20C7E8);
String ar(int n) => '$n'.replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]);

Widget item(int n, String t, {String? sub, bool sel = false}) => Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: sel ? Colors.white.withValues(alpha: 0.06) : null,
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12))),
      ),
      child: Row(children: [
        SizedBox(width: 28, child: Text(ar(n), style: const TextStyle(color: cyan, fontWeight: FontWeight.w700, fontSize: 14))),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
          if (sub != null) Text(sub, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ])),
        const Icon(Icons.chevron_left, color: cyan, size: 22),
      ]),
    );

Widget page(String title, String sub, List<Widget> kids) => Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF071B3B), Color(0xFF030711)])),
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 24, 20, 20), children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Container(width: 56, height: 3, color: cyan),
            const SizedBox(height: 8),
            Text(sub, style: const TextStyle(color: Colors.white60, fontSize: 13)),
            const SizedBox(height: 16),
            ...kids,
          ]),
        ),
      ),
    );

void main() {
  testWidgets('agpeya', (t) async {
    await t.runAsync(loadCairo);
    t.view.physicalSize = const Size(720, 1280);
    t.view.devicePixelRatio = 2;
    Widget app(Widget c) => MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Cairo'), home: Scaffold(body: c));
    final hours = ['صلاة باكر', 'صلاة الساعة الثالثة', 'صلاة الساعة السادسة', 'صلاة الساعة التاسعة', 'صلاة الساعة الحادية عشر (الغروب)', 'صلاة الساعة الثانية عشر (النوم)', 'صلاة الستار', 'صلاة نصف الليل: الخدمة الأولى', 'صلاة نصف الليل: الخدمة الثانية', 'صلاة نصف الليل: الخدمة الثالثة', 'صلوات أخرى'];
    await t.pumpWidget(app(page('الأجبية', 'صلوات الأجبية السبع', [for (var i = 0; i < hours.length; i++) item(i + 1, hours[i])])));
    await t.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agp1.png'));
    final parts = ['بدء الصلاة', 'المزامير', 'الإنجيل', 'القطعة الأولى', 'القطعة الثانية', 'القطعة الثالثة', 'كيرياليسون (٤١ مرة)', 'قدوس قدوس قدوس', 'الصلاة الربانية', 'التحليل', 'طلبة تُقال آخر كل ساعة'];
    await t.pumpWidget(app(page('صلاة الساعة الحادية عشر', 'الغروب', [for (var i = 0; i < parts.length; i++) item(i + 1, parts[i], sel: i == 1)])));
    await t.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('agp2.png'));
  });
}
