import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/v3/books_v3.dart';

/// تقسيمة الأسفار المعتمدة من ماركو (١٩/١٢، من شات جي بي تي): ٨ أقسام،
/// ٤ في كل عهد، والأسفار القانونية السبعة متوزّعة على أقسام العهد القديم.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('عدد الأسفار في كل قسم زي ما ماركو وافق', () {
    final ot = {for (final g in kBibleSectionsOT) g.$1: g.$2.length};
    final nt = {for (final g in kBibleSectionsNT) g.$1: g.$2.length};
    expect(ot, {
      'الشريعة': 5,
      'التاريخية': 16,
      'الشعرية والحكمية': 7,
      'النبوية': 18,
    });
    expect(nt, {
      'الأناجيل وأعمال الرسل': 5,
      'رسائل بولس': 14,
      'الرسائل الجامعة': 7,
      'الرؤيا': 1,
    });
    expect(ot.values.reduce((a, b) => a + b), 46);
    expect(nt.values.reduce((a, b) => a + b), 27);
  });

  test('مفيش قسم اسمه أعمال الرسل، ومفيش قسم للقانونية لوحدها', () {
    final names = [
      for (final g in kBibleSectionsOT) g.$1,
      for (final g in kBibleSectionsNT) g.$1,
    ];
    expect(names.contains('أعمال الرسل'), isFalse);
    expect(names.contains('الأسفار القانونية الثانية'), isFalse);
    expect(names.length, 8);
  });

  test('كل سفر في الكتاب موجود مرة واحدة بالظبط', () async {
    await Bible.load();
    final all = <String>[
      for (final g in kBibleSectionsOT) ...g.$2,
      for (final g in kBibleSectionsNT) ...g.$2,
    ];
    expect(all.length, all.toSet().length, reason: 'سفر مكرر في الأقسام');
    final books = Bible.books.map((b) => b.name).toList();
    expect(all.length, books.length, reason: 'عدد الأسفار في الأقسام مش زي الكتاب');
    final missing = books.where((n) => !all.contains(n)).toList();
    expect(missing, isEmpty, reason: 'أسفار مش داخلة أي قسم: $missing');
  });

  test('القانونية السبعة جوه أقسام العهد القديم', () {
    final ot = [for (final g in kBibleSectionsOT) ...g.$2];
    for (final n in ['طوبيا', 'يهوديت', 'الحكمة', 'يشوع بن سيراخ', 'باروخ',
      'المكابيين الأول', 'المكابيين الثاني']) {
      expect(ot.contains(n), isTrue, reason: '$n مش في العهد القديم');
    }
  });
}
