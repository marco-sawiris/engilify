import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/hosted_audio.dart';

void main() {
  test('ranges', () {
    final bad = <String>[];
    for (final list in [kHostedNosshy, kHostedBarsoum, kHostedDrama, kHostedIbrahimMark]) {
      for (final b in list) {
        for (final part in b.chapters.split(',')) {
          final ab = part.split('-');
          final a = int.parse(ab[0]);
          final z = ab.length > 1 ? int.parse(ab[1]) : a;
          if (a < 1) bad.add('${b.id} start=$a');
          if (z > 200) bad.add('${b.id} end=$z');
        }
      }
    }
    // ignore: avoid_print
    print('bad=$bad');
    // ignore: avoid_print
    print('ibrahim=${kHostedIbrahimMark.length} books');
  });
  test('chapters vs bible', () {
    final raw = json.decode(File('assets/bible.json').readAsStringSync());
    // ignore: avoid_print
    print('bible books=${(raw as List).length} first=${json.encode(raw[0]).substring(0, 80)}');
  });
}
