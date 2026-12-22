import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shadow probe', (tester) async {
    tester.view.physicalSize = const Size(1080, 600);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: ColoredBox(
        color: Colors.black,
        child: Center(
          child: SizedBox(
            width: 200,
            height: 100,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xFF102030),
                borderRadius: BorderRadius.all(Radius.circular(24)),
                boxShadow: [BoxShadow(color: Color(0x6B29C7E6), blurRadius: 34)],
              ),
            ),
          ),
        ),
      ),
    ));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('probe/shadow.png'));
  });
}
