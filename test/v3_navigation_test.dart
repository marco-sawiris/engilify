import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:engilify/newui/v3/v3.dart';
import 'package:engilify/newui/v3/coptic_v3.dart';
import 'package:engilify/newui/v3/liturgy_read_v3.dart';

void main() {
  group('V3 bottom navigation callbacks', () {
    testWidgets('V3Nav reports the selected tab index', (tester) async {
      int? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: V3Nav(
              active: 4,
              showMini: false,
              onPick: (index) => selected = index,
            ),
          ),
        ),
      );

      await tester.tap(find.text('الكتاب المقدس'));
      expect(selected, 1);
    });

    testWidgets('synaxarium forwards bottom navigation selection',
        (tester) async {
      int? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: V3Synaxarium(
            navActive: 4,
            onNav: (index) => selected = index,
          ),
        ),
      );

      await tester.tap(find.text('الأجبية'));
      expect(selected, 2);
    });

    testWidgets('document list forwards bottom navigation selection',
        (tester) async {
      int? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: V3DocListPage(
            title: 'اختبار',
            sub: 'اختبار التنقل',
            load: () async => [],
            navActive: 4,
            onNav: (index) => selected = index,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('القراءات'));
      expect(selected, 3);
    });
  });
}
