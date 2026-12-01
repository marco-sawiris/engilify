import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/bible.dart';

void main() {
  group('canonical Bible index contract', () {
    test('accepts the original 66 + 7 book layout', () {
      expect(() => Bible.validateBookCounts(66, 7), returnsNormally);
    });

    test('rejects a two-book sample instead of treating it as complete', () {
      expect(
        () => Bible.validateBookCounts(2, 0),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects an empty deuterocanonical placeholder', () {
      expect(
        () => Bible.validateBookCounts(66, 0),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects a changed main-canon book count', () {
      expect(
        () => Bible.validateBookCounts(65, 7),
        throwsA(isA<StateError>()),
      );
    });
  });
}
