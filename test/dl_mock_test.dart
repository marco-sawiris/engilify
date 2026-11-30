import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/widgets.dart';
import 'player_test.dart' show loadCairo;

Widget row(int n, String state, {double p = 0}) {
  Widget trailing;
  switch (state) {
    case 'done':
      trailing = Row(mainAxisSize: MainAxisSize.min, children: const [
        Text('٣.٢ MB', style: TextStyle(color: Colors.white54, fontSize: 11)),
        SizedBox(width: 8),
        Icon(Icons.check_circle, color: Color(0xFF20C7E8), size: 24),
      ]);
      break;
    case 'prog':
      trailing = SizedBox(width: 28, height: 28, child: CircularProgressIndicator(value: p, strokeWidth: 3, color: const Color(0xFF20C7E8), backgroundColor: Colors.white12));
      break;
    default:
      trailing = const Icon(Icons.download_rounded, color: Colors.white70, size: 26);
  }
  return Container(
    height: 56,
    padding: const EdgeInsets.symmetric(horizontal: 4),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.12)))),
    child: Row(children: [
      Text('$n'.replaceAllMapped(RegExp(r'\d'), (m) => '٠١٢٣٤٥٦٧٨٩'[int.parse(m[0]!)]), style: const TextStyle(color: Color(0xFF20C7E8), fontSize: 15, fontWeight: FontWeight.w700)),
      const SizedBox(width: 14),
      Expanded(child: Text('الإصحاح ${n == 1 ? 'الأول' : n == 2 ? 'الثاني' : n == 3 ? 'الثالث' : 'الرابع'}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600))),
      trailing,
    ]),
  );
}

void main() {
  testWidgets('dl', (t) async {
    await t.runAsync(loadCairo);
    t.view.physicalSize = const Size(720, 1280);
    t.view.devicePixelRatio = 2;
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Cairo'),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: const Color(0xFF030711),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('مرقس', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                const Text('القارئ: د. عادل نصحي', style: TextStyle(color: Colors.white60, fontSize: 13)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    const Icon(Icons.offline_pin_outlined, color: Color(0xFF20C7E8)),
                    const SizedBox(width: 10),
                    const Expanded(child: Text('محمّل: ٢ من ١٦ إصحاح · ٦.٤ MB\nالمساحة كلها على الجهاز: ٦.٤ MB', style: TextStyle(color: Colors.white, fontSize: 13, height: 1.5))),
                    OutlinedButton(onPressed: () {}, child: const Text('حمّل السفر كله')),
                  ]),
                ),
                const SizedBox(height: 8),
                row(1, 'done'),
                row(2, 'done'),
                row(3, 'prog', p: 0.62),
                row(4, 'none'),
                const SizedBox(height: 14),
                const Text('الإصحاح المحمّل بيشتغل من غير نت. غير المحمّل لو من غير نت بيظهر: "حمّله وأنت متصل".', style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5)),
              ]),
            ),
          ),
        ),
      ),
    ));
    await t.pump();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('dl_mock.png'));
  });
}
