import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/tracks.dart';

void main() {
  test('ibrahim mark', () {
    final mine = tracks.where((t) => t.subtitle == kReaderIbrahimMarkName).toList();
    // ignore: avoid_print
    print('count=${mine.length} first=${mine.first.audio} last=${mine.last.audio}');
    // ignore: avoid_print
    print('bookIndex=${mine.first.bookIndex} chapter=${mine.first.chapter} title=${mine.first.title}');
  });
}
