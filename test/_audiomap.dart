import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/hosted_audio.dart';

void main() {
  test('audio map', () {
    const entries = {
      'agpeya-prime': 'باكر',
      'agpeya-terce': 'الثالثة',
      'agpeya-sext': 'السادسة',
      'agpeya-none': 'التاسعة',
      'agpeya-vespers': 'الغروب',
      'agpeya-compline': 'النوم',
      'agpeya-night1': 'نصف الليل',
      'agpeya-veil': 'الستار',
    };
    for (final e in entries.entries) {
      final have = <String>[];
      for (final r in kAgpeyaReaderSlug.keys) {
        if (agpeyaUrlFor(r, e.key) != null) have.add(r);
      }
      // ignore: avoid_print
      print('${e.value}  (${e.key})  -> ${have.length}: ${have.join(' | ')}');
    }
  });
}
