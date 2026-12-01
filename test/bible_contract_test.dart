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

    test('preserves all original indexes and appends the seven additional books', () {
      final main = List.generate(
        66,
        (i) => Book('main-$i', '', true, const [['verse']]),
      );
      final additional = List.generate(
        7,
        (i) => Book('extra-$i', '', false, const [['verse']], deutero: true),
      );

      final combined = Bible.composeCanonicalBooks(main, additional);
      expect(combined, hasLength(73));
      expect(combined[0].name, 'main-0');
      expect(combined[65].name, 'main-65');
      expect(combined[66].name, 'extra-0');
      expect(combined[72].name, 'extra-6');
    });

    test('rejects a changed main-canon book count', () {
      expect(
        () => Bible.validateBookCounts(65, 7),
        throwsA(isA<StateError>()),
      );
    });
  });
}
