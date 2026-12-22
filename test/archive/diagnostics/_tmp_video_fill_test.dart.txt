import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/widgets.dart';

void main() {
  testWidgets('VideoFill keeps the full height and crops the sides', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    const k = Key('vid');
    await tester.pumpWidget(const MaterialApp(
      home: SizedBox.expand(
        child: VideoFill(width: 1920, height: 1080, child: SizedBox.expand(key: k)),
      ),
    ));
    final boxRect = tester.getRect(find.byType(VideoFill));
    final tl = tester.getTopLeft(find.byKey(k));
    final br = tester.getBottomRight(find.byKey(k));
    debugPrint('BOX $boxRect  CHILD-PAINTED $tl -> $br');
    // الارتفاع بيغطي الصندوق بالكامل
    expect(tl.dy, closeTo(boxRect.top, 0.6));
    expect(br.dy, closeTo(boxRect.bottom, 0.6));
    // العرض بيتقص من الجنبين (بيطلع أوسع من الصندوق)
    expect(tl.dx, lessThan(boxRect.left - 1));
    expect(br.dx, greaterThan(boxRect.right + 1));
  });
}
