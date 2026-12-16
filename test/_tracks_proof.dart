import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/tracks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('MAT 1 tracks per reader', () {
    final rows = tracks
        .where((t) => t.bookIndex == 39 && t.chapter == 1)
        .map((t) => '${t.subtitle} => ${t.audio}')
        .toSet()
        .toList();
    for (final r in rows) print('ROW $r');
    final b = tracks.where((t) => t.bookIndex == 39 && t.chapter == 1 && t.subtitle == kReaderBarsoumName).toList();
    print('COUNT barsoum MAT1 = ${b.length}');
    print('LABEL SHOWN = بصوت ${b.first.subtitle}');
  });
}
