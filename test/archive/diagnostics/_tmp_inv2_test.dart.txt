import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/content/local_content.dart';
import 'package:engilify/content/agpeya_content.dart';

void main() {
  test('dbg', () async {
    print('has psalmody=${LocalContent.has('psalmody')} has agpeya=${LocalContent.has('agpeya')} has khulagy=${LocalContent.has('khulagy')}');
    try {
      final s = await LocalContent.sections('psalmody', 'ps-01');
      print('psalmody ps-01 sections=${s?.length}');
    } catch (e) {
      print('psalmody ERR $e');
    }
    try {
      final s = await AgpeyaContent.sections('agpeya-terce');
      print('agpeya-terce sections=${s?.length}');
    } catch (e) {
      print('agpeya ERR $e');
    }
    try {
      final s = await LocalContent.sections('khulagy', 'kh-vespers');
      print('kh-vespers sections=${s?.length}');
    } catch (e) {
      print('khulagy ERR $e');
    }
  });
}
