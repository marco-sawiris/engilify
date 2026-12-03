import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/feasts.dart';

void main() {
  test('feasts 2016-2030 match independent verified reference', () {
    final ref = jsonDecode(File('test/feasts_reference.json').readAsStringSync()) as Map<String, dynamic>;
    for (var y = 2016; y <= 2030; y++) {
      final mine = feastsOfYear(y);
      final exp = ref['$y'] as List;
      expect(mine.length, exp.length, reason: '$y count');
      for (var i = 0; i < exp.length; i++) {
        final e = exp[i];
        expect(mine[i].g.toIso8601String().substring(0, 10), e['g'], reason: '$y ${e['name']}');
        expect(mine[i].name, e['name'], reason: '$y name $i');
        expect(mine[i].coptic, e['coptic'], reason: '$y ${e['name']} coptic');
        expect(mine[i].weekday, e['weekday'], reason: '$y ${e['name']} weekday');
      }
    }
  });

  test('known anchors', () {
    expect(orthodoxEaster(2024), DateTime.utc(2024, 5, 5));
    expect(orthodoxEaster(2016), DateTime.utc(2016, 5, 1));
    expect(copticToGreg(29, 4, 1740), DateTime.utc(2024, 1, 8)); // drift year
    expect(gregToCoptic(DateTime.utc(2024, 5, 5)), (27, 8, 1740));
  });
}
