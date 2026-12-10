import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/widgets.dart';

Widget _fake(double w, double h) => SizedBox(
      width: w, height: h,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0xFF102A43), Color(0xFF7FD1FF)]),
        ),
      ),
    );

void main() {
  testWidgets('videofill cover vs fitHeight', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    Future<void> shot(Widget w, String n) async {
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Stack(fit: StackFit.expand, children: [const ColoredBox(color: Colors.black), w])),
      ));
      await tester.pump(const Duration(milliseconds: 200));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('search/$n.png'));
    }

    // قبل: نفس منطق الكود القديم (fitHeight) على فيديو طولي 1080x1920
    await shot(ClipRect(child: FittedBox(fit: BoxFit.fitHeight, alignment: Alignment.center,
      clipBehavior: Clip.hardEdge, child: _fake(1080, 2600))), 'videofill-before');

    // بعد: VideoFill الجديدة (cover)
    await shot(VideoFill(width: 1080, height: 1920, child: _fake(1080, 2600)), 'videofill-after');
  });
}
