import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/tracks.dart';

void main() {
  test('no chapter zero', () {
    final zero = tracks.where((t) => t.chapter == 0).toList();
    // ignore: avoid_print
    print('chapter0 tracks=${zero.length} ${zero.map((t) => t.audio).toList()}');
    final ecc = tracks.where((t) => t.bookIndex == 20 && t.subtitle == 'برسوم ق. إسحق').map((t) => t.chapter).toList()..sort();
    // ignore: avoid_print
    print('ECC barsoum chapters=${ecc}');
    final sng = tracks.where((t) => t.bookIndex == 21 && t.subtitle == 'برسوم ق. إسحق').map((t) => t.chapter).toList()..sort();
    // ignore: avoid_print
    print('SNG barsoum chapters=${sng}');
  });
}
