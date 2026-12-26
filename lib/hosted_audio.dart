// مولّد تلقائياً: روابط الصوت المستضاف على Cloudflare Pages (استضافة ملفات ثابتة، بدون كتابة عامة).
// الشكل: https://<project>.pages.dev/[sub/]<BOOK>/<BOOK>_<NNN>.<ext>
class HostedBook {
  final String base, sub, id, ext, chapters; // chapters: مدى مثل '1-5,7'
  final int? bookIndex; final String? bookName;
  /// ملف واحد فيه السفر كله (زي يهوديت): نفس الرابط لكل إصحاح.
  final bool whole;
  /// الملفات في جذر المشروع مش في مجلد باسم السفر (مزامير إبراهيم عياد:
  /// /PSA_001.m4a مش /PSA/PSA_001.m4a) — ٢٦/١٢.
  final bool flat;
  const HostedBook(this.base, this.sub, this.id, this.ext, this.chapters,
      {this.bookIndex, this.bookName, this.whole = false, this.flat = false});
}
const kHostedMissing = <String>[];

const List<HostedBook> kHostedNosshy = [
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'GEN', 'opus', '1-50', bookIndex: 0),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'EXO', 'opus', '1-40', bookIndex: 1),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'LEV', 'opus', '1-27', bookIndex: 2),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'NUM', 'opus', '1-36', bookIndex: 3),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'DEU', 'opus', '1-34', bookIndex: 4),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JOS', 'opus', '1-24', bookIndex: 5),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JDG', 'opus', '1-21', bookIndex: 6),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'RUT', 'opus', '1-4', bookIndex: 7),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '1SA', 'opus', '1-31', bookIndex: 8),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '2SA', 'opus', '1-24', bookIndex: 9),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '1KI', 'opus', '1-22', bookIndex: 10),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '2KI', 'opus', '1-25', bookIndex: 11),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '1CH', 'opus', '1-29', bookIndex: 12),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '2CH', 'opus', '1-36', bookIndex: 13),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'EZR', 'opus', '1-10', bookIndex: 14),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'NEH', 'opus', '1-13', bookIndex: 15),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'EST', 'opus', '1-10', bookIndex: 16),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JOB', 'opus', '1-42', bookIndex: 17),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'PSA', 'opus', '1-150', bookIndex: 18),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'PRO', 'opus', '1-31', bookIndex: 19),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'ECC', 'opus', '1-12', bookIndex: 20),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'SNG', 'opus', '1-8', bookIndex: 21),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'ISA', 'opus', '1-66', bookIndex: 22),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JER', 'opus', '1-52', bookIndex: 23),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'LAM', 'opus', '1-5', bookIndex: 24),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'EZK', 'opus', '1-48', bookIndex: 25),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'DAN', 'opus', '1-12', bookIndex: 26),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'HOS', 'opus', '1-14', bookIndex: 27),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JOL', 'opus', '1-3', bookIndex: 28),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'AMO', 'opus', '1-9', bookIndex: 29),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'OBA', 'opus', '1', bookIndex: 30),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JON', 'opus', '1-4', bookIndex: 31),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'MIC', 'opus', '1-7', bookIndex: 32),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'NAM', 'opus', '1-3', bookIndex: 33),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'HAB', 'opus', '1-3', bookIndex: 34),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'ZEP', 'opus', '1-3', bookIndex: 35),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'HAG', 'opus', '1-2', bookIndex: 36),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'ZEC', 'opus', '1-14', bookIndex: 37),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'MAL', 'opus', '1-4', bookIndex: 38),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'MAT', 'opus', '1-28', bookIndex: 39),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'MRK', 'opus', '1-16', bookIndex: 40),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'LUK', 'opus', '1-24', bookIndex: 41),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JHN', 'opus', '1-21', bookIndex: 42),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'ACT', 'opus', '1-28', bookIndex: 43),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'ROM', 'opus', '1-16', bookIndex: 44),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '1CO', 'opus', '1-16', bookIndex: 45),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '2CO', 'opus', '1-13', bookIndex: 46),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'GAL', 'opus', '1-6', bookIndex: 47),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'EPH', 'opus', '1-6', bookIndex: 48),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'PHP', 'opus', '1-4', bookIndex: 49),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'COL', 'opus', '1-4', bookIndex: 50),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '1TH', 'opus', '1-5', bookIndex: 51),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '2TH', 'opus', '1-3', bookIndex: 52),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '1TI', 'opus', '1-6', bookIndex: 53),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '2TI', 'opus', '1-4', bookIndex: 54),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'TIT', 'opus', '1-3', bookIndex: 55),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'PHM', 'opus', '1', bookIndex: 56),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'HEB', 'opus', '1-13', bookIndex: 57),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JAS', 'opus', '1-5', bookIndex: 58),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '1PE', 'opus', '1-5', bookIndex: 59),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '2PE', 'opus', '1-3', bookIndex: 60),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '1JN', 'opus', '1-5', bookIndex: 61),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '2JN', 'opus', '1', bookIndex: 62),
  HostedBook('https://engilify-nosshy.pages.dev/', '', '3JN', 'opus', '1', bookIndex: 63),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'JUD', 'opus', '1', bookIndex: 64),
  HostedBook('https://engilify-nosshy.pages.dev/', '', 'REV', 'opus', '1-22', bookIndex: 65),
];

// ملاحظة (٢٥/١٢): كان فيه '0-12' و'0-8' في سفر الجامعة والنشيد، وده كان
// بيولّد إصحاح «صفر» وهمي (ECC_000 / SNG_000) مالوش ملف صوت ولا توقيتات.
// الإصحاحات بتبدأ من ١ دايمًا.
const List<HostedBook> kHostedBarsoum = [
  // المزامير ١–٥١ بـmp3 (اترفعت على hymns/PSA/PSA_001.mp3 … PSA_051.mp3)،
  // و٥٢–١٥١ بـopus زي ما كانت. ماركو ١٩/١٢.
  HostedBook('https://engilify-barsoum.pages.dev/', 'hymns', 'PSA', 'mp3', '1-51', bookIndex: 18),
  HostedBook('https://engilify-barsoum.pages.dev/', 'hymns', 'PSA', 'opus', '52-151', bookIndex: 18),
  HostedBook('https://engilify-barsoum.pages.dev/', 'hymns', 'PRO', 'opus', '1-31', bookIndex: 19),
  HostedBook('https://engilify-barsoum.pages.dev/', 'hymns', 'ECC', 'opus', '1-12', bookIndex: 20),
  HostedBook('https://engilify-barsoum.pages.dev/', 'hymns', 'SNG', 'opus', '1-8', bookIndex: 21),
  HostedBook('https://engilify-barsoum-gospels.pages.dev/', '', 'MAT', 'opus', '1-28', bookIndex: 39),
  HostedBook('https://engilify-barsoum-gospels.pages.dev/', '', 'MRK', 'opus', '1-16', bookIndex: 40),
  HostedBook('https://engilify-barsoum-gospels.pages.dev/', '', 'LUK', 'opus', '1-24', bookIndex: 41),
  HostedBook('https://engilify-barsoum-gospels.pages.dev/', '', 'JHN', 'opus', '1-21', bookIndex: 42),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'ACT', 'opus', '1-28', bookIndex: 43),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'GAL', 'opus', '1-6', bookIndex: 47),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'EPH', 'opus', '1-6', bookIndex: 48),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', 'ROM', 'opus', '1-16', bookIndex: 44),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', '1CO', 'opus', '1-16', bookIndex: 45),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', '2CO', 'opus', '1-13', bookIndex: 46),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', 'PHP', 'opus', '1-4', bookIndex: 49),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', 'COL', 'opus', '1-4', bookIndex: 50),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', '1TH', 'opus', '1-5', bookIndex: 51),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', '2TH', 'opus', '1-3', bookIndex: 52),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', '2TI', 'opus', '1-4', bookIndex: 54),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', 'TIT', 'opus', '1-3', bookIndex: 55),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', 'PHM', 'opus', '1', bookIndex: 56),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', '1TI', 'opus', '1-6', bookIndex: 53),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'HEB', 'opus', '1-13', bookIndex: 57),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'JAS', 'opus', '1-5', bookIndex: 58),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', '1PE', 'opus', '1-5', bookIndex: 59),
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', '2PE', 'opus', '1-3', bookIndex: 60),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', '1JN', 'opus', '1-5', bookIndex: 61),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', '2JN', 'opus', '1', bookIndex: 62),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', '3JN', 'opus', '1', bookIndex: 63),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'JUD', 'opus', '1', bookIndex: 64),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'REV', 'opus', '1-22', bookIndex: 65),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', '1MA', 'opus', '1-16', bookName: 'المكابيين الأول'),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'SIR', 'opus', '1-21,23-51', bookName: 'يشوع بن سيراخ'),
  // سيراخ ٢٢: الملف على مشروع نصحي (الوحيد اللي كان ناقص).
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', 'SIR', 'opus', '22', bookName: 'يشوع بن سيراخ'),
  // يهوديت: السفر كله في ملف واحد (JDT_001)، فبيشتغل مع أي إصحاح.
  HostedBook('https://engilify-nosshy.pages.dev/', 'books', 'JDT', 'opus', '1-16', bookName: 'يهوديت', whole: true),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'TOB', 'opus', '1-14', bookName: 'طوبيا'),
  HostedBook('https://engilify-barsoum.pages.dev/', 'books', 'WIS', 'opus', '1-19', bookName: 'الحكمة'),
];

const List<HostedBook> kHostedDrama = [
  HostedBook('https://engilify-drama1.pages.dev/', '', 'GEN', 'mp3', '1-50', bookIndex: 0),
  HostedBook('https://engilify-drama1.pages.dev/', '', 'EXO', 'mp3', '1-40', bookIndex: 1),
  HostedBook('https://engilify-drama1.pages.dev/', '', 'LEV', 'mp3', '1-27', bookIndex: 2),
  HostedBook('https://engilify-drama1.pages.dev/', '', 'NUM', 'mp3', '1-36', bookIndex: 3),
  HostedBook('https://engilify-drama1.pages.dev/', '', 'DEU', 'mp3', '1-34', bookIndex: 4),
  HostedBook('https://engilify-drama1.pages.dev/', '', 'JOS', 'mp3', '1-24', bookIndex: 5),
  HostedBook('https://engilify-drama1.pages.dev/', '', 'JDG', 'mp3', '1-21', bookIndex: 6),
  HostedBook('https://engilify-drama1.pages.dev/', '', 'RUT', 'mp3', '1-4', bookIndex: 7),
  HostedBook('https://engilify-drama1.pages.dev/', '', '1SA', 'mp3', '1-31', bookIndex: 8),
  HostedBook('https://engilify-drama1.pages.dev/', '', '2SA', 'mp3', '1-24', bookIndex: 9),
  HostedBook('https://engilify-drama1.pages.dev/', '', '1KI', 'mp3', '1-22', bookIndex: 10),
  HostedBook('https://engilify-drama2.pages.dev/', '', '2KI', 'mp3', '1-25', bookIndex: 11),
  HostedBook('https://engilify-drama2.pages.dev/', '', '1CH', 'mp3', '1-29', bookIndex: 12),
  HostedBook('https://engilify-drama2.pages.dev/', '', '2CH', 'mp3', '1-36', bookIndex: 13),
  HostedBook('https://engilify-drama2.pages.dev/', '', 'EZR', 'mp3', '1-10', bookIndex: 14),
  HostedBook('https://engilify-drama2.pages.dev/', '', 'NEH', 'mp3', '1-13', bookIndex: 15),
  HostedBook('https://engilify-drama2.pages.dev/', '', 'EST', 'mp3', '1-10', bookIndex: 16),
  HostedBook('https://engilify-drama2.pages.dev/', '', 'JOB', 'mp3', '1-42', bookIndex: 17),
  HostedBook('https://engilify-drama2.pages.dev/', '', 'PSA', 'mp3', '1-150', bookIndex: 18),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'PRO', 'mp3', '1-31', bookIndex: 19),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'ECC', 'mp3', '1-12', bookIndex: 20),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'SNG', 'mp3', '1-8', bookIndex: 21),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'ISA', 'mp3', '1-66', bookIndex: 22),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'JER', 'mp3', '1-52', bookIndex: 23),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'LAM', 'mp3', '1-5', bookIndex: 24),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'EZK', 'mp3', '1-48', bookIndex: 25),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'DAN', 'mp3', '1-12', bookIndex: 26),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'HOS', 'mp3', '1-14', bookIndex: 27),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'JOL', 'mp3', '1-3', bookIndex: 28),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'AMO', 'mp3', '1-9', bookIndex: 29),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'OBA', 'mp3', '1', bookIndex: 30),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'JON', 'mp3', '1-4', bookIndex: 31),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'MIC', 'mp3', '1-7', bookIndex: 32),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'NAM', 'mp3', '1-3', bookIndex: 33),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'HAB', 'mp3', '1-3', bookIndex: 34),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'ZEP', 'mp3', '1-3', bookIndex: 35),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'HAG', 'mp3', '1-2', bookIndex: 36),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'ZEC', 'mp3', '1-14', bookIndex: 37),
  HostedBook('https://engilify-drama3.pages.dev/', '', 'MAL', 'mp3', '1-4', bookIndex: 38),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'MAT', 'mp3', '1-28', bookIndex: 39),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'MRK', 'mp3', '1-16', bookIndex: 40),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'LUK', 'mp3', '1-24', bookIndex: 41),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'JHN', 'mp3', '1-21', bookIndex: 42),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'ACT', 'mp3', '1-28', bookIndex: 43),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'ROM', 'mp3', '1-16', bookIndex: 44),
  HostedBook('https://engilify-drama4.pages.dev/', '', '1CO', 'mp3', '1-16', bookIndex: 45),
  HostedBook('https://engilify-drama4.pages.dev/', '', '2CO', 'mp3', '1-13', bookIndex: 46),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'GAL', 'mp3', '1-6', bookIndex: 47),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'EPH', 'mp3', '1-6', bookIndex: 48),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'PHP', 'mp3', '1-4', bookIndex: 49),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'COL', 'mp3', '1-4', bookIndex: 50),
  HostedBook('https://engilify-drama4.pages.dev/', '', '1TH', 'mp3', '1-5', bookIndex: 51),
  HostedBook('https://engilify-drama4.pages.dev/', '', '2TH', 'mp3', '1-3', bookIndex: 52),
  HostedBook('https://engilify-drama4.pages.dev/', '', '1TI', 'mp3', '1-6', bookIndex: 53),
  HostedBook('https://engilify-drama4.pages.dev/', '', '2TI', 'mp3', '1-4', bookIndex: 54),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'TIT', 'mp3', '1-3', bookIndex: 55),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'PHM', 'mp3', '1', bookIndex: 56),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'HEB', 'mp3', '1-13', bookIndex: 57),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'JAS', 'mp3', '1-5', bookIndex: 58),
  HostedBook('https://engilify-drama4.pages.dev/', '', '1PE', 'mp3', '1-5', bookIndex: 59),
  HostedBook('https://engilify-drama4.pages.dev/', '', '2PE', 'mp3', '1-3', bookIndex: 60),
  HostedBook('https://engilify-drama4.pages.dev/', '', '1JN', 'mp3', '1-5', bookIndex: 61),
  HostedBook('https://engilify-drama4.pages.dev/', '', '2JN', 'mp3', '1', bookIndex: 62),
  HostedBook('https://engilify-drama4.pages.dev/', '', '3JN', 'mp3', '1', bookIndex: 63),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'JUD', 'mp3', '1', bookIndex: 64),
  HostedBook('https://engilify-drama4.pages.dev/', '', 'REV', 'mp3', '1-22', bookIndex: 65),
];

/// المعلم إبراهيم عياد — إنجيل مرقس مقروء باللحن (m4a/AAC 96k على Cloudflare
/// Pages بتاعتنا). ١٦ إصحاح، مفيش توقيتات آية لسه فمش مربوط بالـread-along.
const List<HostedBook> kHostedIbrahimMark = [
  HostedBook('https://engilify-ibrahim-mark.pages.dev/', '', 'MRK', 'm4a', '1-16',
      bookIndex: 40),
];

/// الأناجيل الأربعة الملحنة — المعلم إبراهيم عياد، بثّ مباشر من copticvideos.org
/// من غير تنزيل ولا استضافة عندنا (ماركو ٢٦/١٢: «خد الرابط من عندهم وحطه في
/// التطبيق»). الشكل:
/// https://www.copticvideos.org/wp-content/uploads/2018/05/www.copticnet.com_<Book>_Mol7n_<NN>.mp3
/// كل اللينكات اتأكدت ٢٠٠ audio/mpeg، والمدة في ffprobe طابقت data-duration
/// على الصفحة لكل الملفات الـ٨٧.
const String kMol7anBase =
    'https://www.copticvideos.org/wp-content/uploads/2018/05/www.copticnet.com_';

/// سفر ملحّن: الإصحاح → رقم الملف على السيرفر (مش دايمًا نفس الرقم).
class Mol7anBook {
  final String code; // Mat / Mark / Luk / John
  final String name; // اسم السفر بالعربي
  final int bookIndex; // فهرس السفر في التطبيق (٠-٦٥)
  final Map<int, int> chapters;
  const Mol7anBook(this.code, this.name, this.bookIndex, this.chapters);
}

String mol7anUrl(Mol7anBook b, int fileNo) =>
    '$kMol7anBase${b.code}_Mol7n_${fileNo.toString().padLeft(2, '0')}.mp3';

const List<Mol7anBook> kMol7anBooks = [
  Mol7anBook('Mat', 'متى', 39, _matChapters),
  Mol7anBook('Mark', 'مرقس', 40, _markChapters),
  Mol7anBook('Luk', 'لوقا', 41, _lukeChapters),
  // يوحنا: ١٩ ملف لـ٢١ إصحاح. الملفات ١٧ و٢١ مش موجودة على السيرفر (٤٠٤)،
  // والملفات ١٧-١٩ فيها الإصحاحات ١٨-٢٠. فالإصحاح ١٧ و٢١ مش مربوطين.
  Mol7anBook('John', 'يوحنا', 42, _johnChapters),
];

const Map<int, int> _matChapters = {
  1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, 7: 7, 8: 8, 9: 9, 10: 10, 11: 11,
  12: 12, 13: 13, 14: 14, 15: 15, 16: 16, 17: 17, 18: 18, 19: 19, 20: 20,
  21: 21, 22: 22, 23: 23, 24: 24, 25: 25, 26: 26, 27: 27, 28: 28,
};
const Map<int, int> _markChapters = {
  1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, 7: 7, 8: 8, 9: 9, 10: 10, 11: 11,
  12: 12, 13: 13, 14: 14, 15: 15, 16: 16,
};
const Map<int, int> _lukeChapters = {
  1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, 7: 7, 8: 8, 9: 9, 10: 10, 11: 11,
  12: 12, 13: 13, 14: 14, 15: 15, 16: 16, 17: 17, 18: 18, 19: 19, 20: 20,
  21: 21, 22: 22, 23: 23, 24: 24,
};
const Map<int, int> _johnChapters = {
  1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, 7: 7, 8: 8, 9: 9, 10: 10, 11: 11,
  12: 12, 13: 13, 14: 14, 15: 15, 16: 16, 18: 18, 19: 19, 20: 20,
};

/// المعلم إبراهيم عياد — المزامير (٢٦/١٢): ٧٣ مزمور m4a/AAC على Cloudflare
/// Pages في جذر المشروع: https://ayad-psalms.pages.dev/PSA_<NNN>.m4a
/// (مفيش مجلد PSA/). الأرقام هي أرقام المزامير الحقيقية، والناقص مش مرفوع.
const List<HostedBook> kHostedIbrahimPsalms = [
  HostedBook(
      'https://ayad-psalms.pages.dev/',
      '',
      'PSA',
      'm4a',
      '1-6,8,12-13,15-16,19-20,23-27,29-30,34,41,43,45-47,51,54,57,61,67,70,'
          '84-87,91,93,96-101,110-113,116-118,120-134,137-138,141-143,146-147',
      bookIndex: 18,
      flat: true),
];

/// لينك بديل على سانت تكلا لنفس السفر/الإصحاح (صوت د. عادل نصحي) —
/// بيشتغل لما البث بتاعنا يفشل (قرار ماركو ٢٦/١٢: استضافتنا الأساسية،
/// وسانت تكلا بديل تلقائي). الترقيم ١..٦٦ بترتيب التطبيق (التكوين ١ …
/// الرؤيا ٦٦). اتأكدت منه بمقارنة مدة أول إصحاح من ١٣ سفر مع تسجيلاتنا.
String? stTaklaUrl(int? bookIndex, int? chapter) {
  if (bookIndex == null || chapter == null) return null;
  if (bookIndex < 0 || bookIndex > 65) return null;
  return 'https://st-takla.org/Multimedia/audio-bible/'
      'www.St-Takla.org--${bookIndex + 1}_$chapter.mp3';
}

/// أسماء ملفات كوبتك فيديوز للكتاب المقدس — مأخوذة من الـCSV المتحقق
/// (٧٢٦ لينك، كلها ٢٠٦ + audio/mpeg) مش من تخمين. أسماء الملفات فيها أخطاء
/// إملائية على السيرفر نفسه (copticne.com_Luk، copoticnet.com_John،
/// copticnet.co-_Nahum، Jacob لأيوب، habkkuk، Deutronomy) — دي الحقيقية.
/// القيمة: (البادئة، آخر إصحاح متاح، عدد خانات رقم الإصحاح).
const Map<int, (String, int, int)> kCopticBooks = {
0: ('www.copticnet.com_Genesis_', 50, 2),
  1: ('www.copticnet.com_Exodus_', 40, 2),
  2: ('www.copticnet.com_Leviticus_', 27, 2),
  3: ('www.copticnet.com_Numbers_', 36, 2),
  4: ('www.copticnet.com_Deutronomy_', 34, 2),
  5: ('www.copticnet.com_Joshua_', 24, 2),
  6: ('www.copticnet.com_Judges_', 21, 2),
  7: ('www.copticnet.com_Ruth_', 4, 2),
  8: ('www.copticnet.com_Samuel_1_', 31, 2),
  9: ('www.copticnet.com_Samuel_2_', 24, 2),
  10: ('www.copticnet.com_Kings_1_', 22, 2),
  11: ('www.copticnet.com_Kings_2_', 25, 2),
  12: ('www.copticnet.com_Chronicles_1_', 29, 2),
  13: ('www.copticnet.com_Chronicles_2_', 36, 2),
  14: ('www.copticnet.com_Ezra_', 10, 2),
  15: ('www.copticnet.com_Nehemiah_', 13, 2),
  16: ('www.copticnet.com_Esther_', 10, 2),
  17: ('www.copticnet.com_Jacob_', 42, 2),
  18: ('www.copticnet.com_Psalm_', 150, 3),
  19: ('www.copticnet.com_Proverbs_', 31, 2),
  20: ('www.copticnet.com_Eccl_', 12, 2),
  21: ('www.copticnet.com_Song_', 8, 2),
  22: ('www.copticnet.com_Isaiah_', 66, 2),
  23: ('www.copticnet.com_jeremiah_', 52, 2),
  24: ('www.copticnet.com_Lam_', 5, 2),
  25: ('www.copticnet.com_Ezekiel_', 48, 2),
  26: ('www.copticnet.com_Daniel_', 12, 2),
  27: ('www.copticnet.com_Hosea_', 14, 2),
  28: ('www.copticnet.com_Joel_', 3, 2),
  29: ('www.copticnet.com_Amos_', 9, 2),
  30: ('www.copticnet.com_Obadiah_', 1, 2),
  31: ('www.copticnet.com_Jonah_', 4, 2),
  32: ('www.copticnet.com_Micah_', 7, 2),
  33: ('www.copticnet.co-_Nahum_', 3, 2),
  34: ('www.copticnet.com_habkkuk_', 3, 2),
  35: ('www.copticnet.com_Zephaniah_', 3, 2),
  36: ('www.copticnet.com_Haggai_', 2, 2),
  37: ('www.copticnet.com_Zechariah_', 14, 2),
  38: ('www.copticnet.com_Malachi_', 4, 2),
  39: ('www.copticnet.com_Mathew_', 28, 2),
  40: ('www.copticnet.com_Markus_', 16, 2),
  41: ('www.copticne.com_Luk_', 24, 2),
  42: ('www.copoticnet.com_John_', 20, 2),
  43: ('www.copticnet.com_Acts_', 28, 2),
  44: ('www.copticnet.com_Romans_', 16, 2),
  45: ('www.copticnet.com_Corn1_', 16, 2),
  46: ('www.copticnet.com_Corn2_', 13, 2),
  47: ('www.copticnet.com_Gal_', 6, 2),
  48: ('www.copticnet.com_Ephe_', 6, 2),
  49: ('www.copticnet.com_Phil_', 4, 2),
  50: ('www.copticnet.com_Col_', 4, 2),
  51: ('www.copticnet.com_Thess1_', 5, 2),
  52: ('www.copticnet.com_thess2_', 3, 2),
  53: ('www.copticnet.com_Tim1_', 6, 2),
  54: ('www.copticnet.com_Tim2_', 4, 2),
  55: ('www.copticnet.com_Tit_', 3, 2),
  56: ('www.copticnet.com_Philm_', 1, 2),
  57: ('www.copticnet.com_Heb_', 13, 2),
  58: ('www.copticnet.com_Jam_', 5, 2),
  59: ('www.copticnet.com_Peter1_', 5, 2),
  60: ('www.copticnet.com_Peter2_', 3, 2),
  62: ('www.copticnet.com_John2_', 1, 2),
  63: ('www.copticnet.com_John3_', 1, 2),
  64: ('www.copticnet.com_Jud_', 1, 2),
  65: ('www.copticnet.com_REv_', 22, 2),
};

/// لينك كوبتك فيديوز لنفس السفر/الإصحاح — البديل الأول (قرار ماركو ٢٦/١٢:
/// ملفاتنا هي نفس ملفاتهم بالحرف، بصمة 0.9995). بيرجع null لو السفر مش
/// متاح عندهم، عشان منحطش لينك مش مطابق.
String? copticVideoUrl(int? bookIndex, int? chapter) {
  if (bookIndex == null || chapter == null) return null;
  final e = kCopticBooks[bookIndex];
  if (e == null || chapter < 1 || chapter > e.$2) return null;
  return 'https://www.copticvideos.org/wp-content/uploads/2018/05/'
      '${e.$1}${chapter.toString().padLeft(e.$3, '0')}.mp3';
}

/// كل البدائل بالترتيب: كوبتك فيديوز الأول، وبعده سانت تكلا.
List<String> audioFallbacks(int? bookIndex, int? chapter) => [
      // مزمور ١٥١ بصوت برسوم عندهم في مجموعة الترتيل (مش في Psalm_).
      if (bookIndex == 18 && chapter == 151)
        'https://copticvideos.org/wp-content/uploads/2019/11/'
            'tartil-safar-almazamir-barsoum-elkomos-eshak-151.mp3',
      if (copticVideoUrl(bookIndex, chapter) case final u?) u,
      if (stTaklaUrl(bookIndex, chapter) case final u?) u,
    ];

/// الأجبية: ملفات صوت كاملة لكل قارئ. الرابط: https://engilify-agpeya.pages.dev/<reader>/<NN>.opus
const String kAgpeyaBase = 'https://engilify-agpeya.pages.dev/';
const Map<String, String> kAgpeyaReaderSlug = {
  'برسوم القمص إسحق': 'barsoum',
  'بولس ملاك': 'boles',
  'عادل ماهر': 'adelmaher',
  'فريق الشهيد العظيم أبو فام': 'abufam',
  'جرجس فلتاؤس': 'gerges',
  'ساتر ميخائيل': 'sater',
};
// (رقم الملف، عنوانه) كما في أسماء الملفات الأصلية.
/// عنوان الملف -> entryId (نفس الخريطة اللي في شاشة الأجبية).
const Map<String, String> kAgpeyaTitleToEntry = {
  'باكر': 'agpeya-prime', 'الساعة الثالثة': 'agpeya-terce', 'الساعة السادسة': 'agpeya-sext',
  'الساعة التاسعة': 'agpeya-none', 'الغروب': 'agpeya-vespers', 'النوم': 'agpeya-compline',
  'نصف الليل (الخدمة الأولى)': 'agpeya-night1', 'نصف الليل (الخدمة الثانية)': 'agpeya-night2',
  'نصف الليل (الخدمة الثالثة)': 'agpeya-night3',
  // بعض القرّاء عندهم نصف الليل كتسجيل واحد طويل (برسوم: ملف 74 دقيقة) مش تلات خدمات منفصلة.
  'نصف الليل': 'agpeya-night1',
  'الستار': 'agpeya-veil',
  // «الستار» رجع (٢٥/١٢): التسجيل الجديد (جرجس/04) اتظبط ومتأكد منه،
  // والصلاة بقت ليها صوت تاني.
};

/// تسجيل واحد بيغطي أكتر من صلاة: العنوان -> باقي العناصر اللي بتفتح نفس الملف.
const Map<String, List<String>> kAgpeyaCombinedEntries = {
  'نصف الليل': ['agpeya-night2', 'agpeya-night3'],
};

/// توضيح صغير تحت صفوف الصلوات اللي بتشتغل من تسجيل واحد مش مقسّم.
const Map<String, String> kAgpeyaCombinedNote = {
  'agpeya-night1': 'تسجيل واحد للنصف كله',
  'agpeya-night2': 'تسجيل واحد للنصف كله',
  'agpeya-night3': 'تسجيل واحد للنصف كله',
};

/// رابط ساعة معيّنة عند قارئ معيّن، أو null لو القارئ ماعندهوش الملف ده.
String? agpeyaUrlFor(String reader, String entryId) {
  final slug = kAgpeyaReaderSlug[reader];
  if (slug == null) return null;
  final files = kAgpeyaFiles[slug] ?? const <(String, String)>[];
  for (final f in files) {
    if (kAgpeyaTitleToEntry[f.$2] == entryId) {
      return '$kAgpeyaBase$slug/${f.$1}.opus';
    }
  }
  // قارئ عنده تسجيل واحد بيغطي أكتر من صلاة (نصف الليل عند برسوم وعادل
  // ماهر): باقي الخدمات بتفتح نفس التسجيل بدل ما تطلع من غير صوت
  // (ماركو ٢٥/١٢).
  for (final c in kAgpeyaCombinedEntries.entries) {
    if (!c.value.contains(entryId)) continue;
    final base = kAgpeyaTitleToEntry[c.key];
    if (base == null) continue;
    for (final f in files) {
      if (kAgpeyaTitleToEntry[f.$2] == base) {
        return '$kAgpeyaBase$slug/${f.$1}.opus';
      }
    }
  }
  return null;
}

/// بدائل الأجبية على كوبتك فيديوز — بس الملفات اللي اتأكدت إن مدتها مطابقة
/// لملفاتنا (الفرق أقل من ٦٠ ثانية، وأغلبها ٠). المفتاح رابط ملفنا.
/// عادل ماهر مالوش مقابل واضح (ملفهم «الغروب والنوم» مدته ٣٠٥٩ ثانية مقابل
/// ١٤١٢ عندنا) فسبناه فاضي زي ما ماركو طلب — مش بنخمّن.
const Map<String, String> kAgpeyaFallbacks = {
  'https://engilify-agpeya.pages.dev/barsoum/01.opus':
      'https://copticvideos.org/wp-content/uploads/2019/11/agpeya-barsoum-elkomos-01-morning.mp3',
  'https://engilify-agpeya.pages.dev/barsoum/02.opus':
      'https://copticvideos.org/wp-content/uploads/2019/11/agpeya-barsoum-elkomos-02-third.mp3',
  'https://engilify-agpeya.pages.dev/barsoum/03.opus':
      'https://copticvideos.org/wp-content/uploads/2019/11/agpeya-barsoum-elkomos-03-sixth.mp3',
  'https://engilify-agpeya.pages.dev/barsoum/04.opus':
      'https://copticvideos.org/wp-content/uploads/2019/11/agpeya-barsoum-elkomos-04-ninth.mp3',
  'https://engilify-agpeya.pages.dev/barsoum/05.opus':
      'https://copticvideos.org/wp-content/uploads/2019/11/agpeya-barsoum-elkomos-05-al5roub.mp3',
  'https://engilify-agpeya.pages.dev/barsoum/06.opus':
      'https://copticvideos.org/wp-content/uploads/2019/11/agpeya-barsoum-elkomos-06-elnoum.mp3',
  'https://engilify-agpeya.pages.dev/barsoum/07.opus':
      'https://copticvideos.org/wp-content/uploads/2019/11/agpeya-barsoum-elkomos-07-nsf-allayl.mp3',
  'https://engilify-agpeya.pages.dev/boles/01.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-01-intro-of-every-hour-1.mp3',
  'https://engilify-agpeya.pages.dev/boles/02.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-02-morning.mp3',
  'https://engilify-agpeya.pages.dev/boles/03.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-03-third-hour.mp3',
  'https://engilify-agpeya.pages.dev/boles/04.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-04-six-hour.mp3',
  'https://engilify-agpeya.pages.dev/boles/05.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-05-ninth-hour.mp3',
  'https://engilify-agpeya.pages.dev/boles/06.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-06-vespers-eleventh-hour.mp3',
  'https://engilify-agpeya.pages.dev/boles/07.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-07-compline-12hr-elnoom.mp3',
  'https://engilify-agpeya.pages.dev/boles/08.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-08-mednight-1st-service.mp3',
  'https://engilify-agpeya.pages.dev/boles/09.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-09-midnight-second-service.mp3',
  'https://engilify-agpeya.pages.dev/boles/10.opus':
      'https://copticvideos.org/wp-content/uploads/2020/07/Agpeya-boles-Malak-10-midnight-3rd-service.mp3',
  'https://engilify-agpeya.pages.dev/gerges/01.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/01_www.Copticnet.com_Morning_Prayer_Grges_Faltaeous.mp3',
  'https://engilify-agpeya.pages.dev/gerges/02.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/02_www.Copticnet.com_Sixth_Grges_Faltaeous.mp3',
  'https://engilify-agpeya.pages.dev/gerges/03.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/03_www.Copticnet.com_Grges_Faltaeous_Al5roub_Wa_Alnoum.mp3',
  'https://engilify-agpeya.pages.dev/sater/01.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/01_www.copticnet.com_sater_mighael_morning.mp3',
  'https://engilify-agpeya.pages.dev/sater/02.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/02_www.copticnet.com_sater_mighael_third.mp3',
  'https://engilify-agpeya.pages.dev/sater/03.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/03_www.copticnet.com_sater_mighael_sixth.mp3',
  'https://engilify-agpeya.pages.dev/sater/04.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/04_www.copticnet.com_sater_mighael_ninth.mp3',
  'https://engilify-agpeya.pages.dev/sater/05.opus':
      'https://copticvideos.org/wp-content/uploads/2019/01/05_www.copticnet.com_sater_mighael_Al5rob.mp3',
  'https://engilify-agpeya.pages.dev/sater/06.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/06_www.copticnet.com_sater_mighael_Alnom.mp3',
  'https://engilify-agpeya.pages.dev/abufam/01.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/01_www.Copticnet.com_Morning_Faruk_Abu_Fam.mp3',
  'https://engilify-agpeya.pages.dev/abufam/02.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/02_www.Copticnet.comThird_Hour_Faruk_Abu_Farm.mp3',
  'https://engilify-agpeya.pages.dev/abufam/03.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/03_www.Copticnet.com_sixth__Hour_Faruk_Abu_Farm.mp3',
  'https://engilify-agpeya.pages.dev/abufam/04.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/04_www.Copticnet.com_Ninth_Hour_Faruk_Abu_Farm.mp3',
  'https://engilify-agpeya.pages.dev/abufam/05.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/05_www.Copticnet.com_Al5roub_Faruk_Abu_Fam.mp3',
  'https://engilify-agpeya.pages.dev/abufam/06.opus':
      'https://www.copticvideos.org/wp-content/uploads/2018/04/06_www.Copticnet.comNight_Hour_Faruk_Abu_Farm.mp3',
};

/// بدائل ملف أجبية بالترتيب (كوبتك فيديوز دلوقتي؛ أرشيف.أورغ لسه مش موجود
/// في ملف اللينكات المتحقق).
List<String> agpeyaFallbacks(String url) =>
    [if (kAgpeyaFallbacks[url] case final u?) u];

/// إزاحة بداية الصلاة جوه ملف التسجيل بالمللي ثانية، للملفات اللي فيها أكتر من صلاة
/// (زي «الغروب والنوم» عند عادل ماهر وجرجس فلتاؤس). المفتاح رابط الملف كامل.
/// فاضية لحد ما الأرقام الحقيقية تتوفر — مش بنخمّن.
const Map<String, int> kAgpeyaStartOffsets = {};

/// تسجيلات بتبدأ من المزمور الأول مش من أول الصلاة (اتأكدت بالسمع).
/// المفتاح `slug/رقم الملف` — ملف بعينه عند قارئ بعينه.
const Set<String> kAgpeyaStartsAtFirstPsalm = {
  'barsoum/03', // الساعة السادسة بصوت برسوم القمص إسحق — ماركو أكد إنها بتبدأ من المزامير
};

/// مدة الموسيقى/السكوت في أول الملف قبل ما الكلام يبدأ، بالمللي ثانية.
/// مقاسة بـ ffmpeg silencedetect على الملف نفسه (مش تخمين): barsoum/03 أول 0.695 ث سكوت.
const Map<String, int> kAgpeyaSpeechStartMs = {
  'barsoum/03': 700,
};

/// أول مللي ثانية فيها كلام في الملف ده (0 لو مش مقاسة).
int agpeyaSpeechStartMs(String url) {
  final seg = Uri.tryParse(url)?.pathSegments ?? const <String>[];
  if (seg.length < 2) return 0;
  final file = seg[seg.length - 1].split('.').first;
  return kAgpeyaSpeechStartMs['${seg[seg.length - 2]}/$file'] ?? 0;
}

/// توقيتات مقاسة من الصوت نفسه (مش تقدير): بداية كل جزء بالمللي ثانية.
/// الطريقة: تحويل الكلام لنص (faster-whisper) + كشف السكتات (طاقة RMS كل 0.25 ث)،
/// وكل حد اتطابق مع أول كلمات الجزء في نص الأجبية. -1 = الجزء مش موجود في التسجيل.
/// تحقق على 3 نقط أكدها ماركو: 1:00 → جزء 6، 18:00 → جزء 13، 35:00 → جزء 18.
const Map<String, List<int>> kAgpeyaMeasuredStarts = {
  'barsoum/03': [
    -1, // 1 مقدمة كل ساعة — مش في التسجيل
    -1, // 2 الصلاة الربانية
    -1, // 3 صلاة الشكر
    -1, // 4 المزمور الخمسون
    0, // 5 بدء الصلاة (تسبحة الساعة السادسة من النهار المبارك)
    28000, // 6 (1) المزمور الثالث والخمسون — «اللهم باسمك خلصني»
    108500, // 7 (2) المزمور السادس والخمسون — «ارحمني يا الله ارحمني»
    315500, // 8 (3) المزمور الستون — «استمع يا الله طلبتي»
    448500, // 9 (4) المزمور الثاني والستون — «يا الله إلهي إليك أبكر»
    642000, // 10 (5) المزمور السادس والستون — «ليتراءف الله علينا»
    719000, // 11 (6) المزمور التاسع والستون — «اللهم التفت إلى معونتي»
    833000, // 12 (7) المزمور الثالث والثمانون — «مساكنك محبوبة»
    1055300, // 13 (8) المزمور الرابع والثمانون — «رضيت يا رب عن أرضك»
    1266500, // 14 (9) المزمور الخامس والثمانون — «أمل يا رب أذنك»
    1556000, // 15 (10) المزمور السادس والثمانون — «أساساته في الجبال المقدسة»
    1656300, // 16 (11) المزمور التسعون — «الساكن في عون العلي»
    1909300, // 17 (12) المزمور الثاني والتسعون — «الرب قد ملك»
    2019500, // 18 الإنجيل (ذوكصاصي أو ثيؤس إيمون) — متى 5
    2259700, // 19 القطع — «يا من في اليوم السادس»
    2316500, // 20 كيريي إليسون 41 مرة
    2626200, // 21 قدوس قدوس قدوس
    2669300, // 22 التحليل — «نشكرك يا ملكنا»
    2713400, // 23 طلبة تصلى آخر كل ساعة
  ],
  // الساعة الثالثة — مقاس بنفس الطريقة (STT small على مقاطع 45 ث + سكتات RMS).
  // 17 من 19 حد واقعين على سكتة مقاسة (±1.5 ث). الجزء 19 (القطع) مالوش سكتة قبله،
  // والجزء 20 (كيريي) اتحط على أقوى سكتة بعده.
  'barsoum/02': [
    -1, // 0 مقدمة الساعة (سطر تعريفي مش في التسجيل) — الساعة التالتة بيفضل فيها القسم ده معروض
    -1, // 1 مقدمة كل ساعة — مش في التسجيل
    -1, // 2 الصلاة الربانية
    -1, // 3 صلاة الشكر
    -1, // 4 المزمور الخمسون
    0, // 5 بدء الصلاة
    30250, // 6 (1) المزمور التاسع عشر — «يستجيب لك الرب في يوم شدتك»
    153000, // 7 (2) المزمور الثاني والعشرون — «الرب يرعاني»
    259500, // 8 (3) المزمور الثالث والعشرون — «للرب الأرض وملؤها»
    439250, // 9 (4) المزمور الخامس والعشرون — «احكم لي يا رب»
    625500, // 10 (5) المزمور الثامن والعشرون — «قدموا للرب يا أبناء الله»
    804750, // 11 (6) المزمور التاسع والعشرون — «أعظمك يا رب»
    1013750, // 12 (7) المزمور الثالث والثلاثون — «أبارك الرب في كل وقت»
    1346750, // 13 (8) المزمور الأربعون — «طوبى لمن يتعطف على المسكين»
    1591500, // 14 (9) المزمور الثاني والأربعون — «احكم لي يا رب وانتقم»
    1754250, // 15 (10) المزمور الرابع والأربعون — «فاض قلبي بكلام صالح»
    2110500, // 16 (11) المزمور الخامس والأربعون — «إلهنا ملجأنا وقوتنا»
    2311500, // 17 (12) المزمور السادس والأربعون — «يا جميع الأمم صفقوا»
    2457250, // 18 الإنجيل (يوحنا 14) — ذوكصاصي
    2650000, // 19 القطع — «روحك القدوس يا رب» (مفيش سكتة قبله)
    2752750, // 20 كيريي إليسون 41 مرة
    2828500, // 21 قدوس قدوس قدوس
    2922250, // 22 التحليل
    3014500, // 23 طلبة تصلى آخر كل ساعة
  ],
};

/// التوقيتات المقاسة للملف ده، أو null لو لسه مش مقاس.
List<int>? agpeyaMeasuredStarts(String url) {
  final seg = Uri.tryParse(url)?.pathSegments ?? const <String>[];
  if (seg.length < 2) return null;
  final file = seg[seg.length - 1].split('.').first;
  return kAgpeyaMeasuredStarts['${seg[seg.length - 2]}/$file'];
}

/// هل الملف ده بيبدأ من المزمور الأول؟ (بيتحدد من الرابط نفسه)
bool agpeyaStartsAtFirstPsalm(String url) {
  final seg = Uri.tryParse(url)?.pathSegments ?? const <String>[];
  if (seg.length < 2) return false;
  final file = seg[seg.length - 1].split('.').first;
  return kAgpeyaStartsAtFirstPsalm.contains('${seg[seg.length - 2]}/$file');
}

const Map<String, List<(String, String)>> kAgpeyaFiles = {
  'barsoum': [('01', 'باكر'), ('02', 'الساعة الثالثة'), ('03', 'الساعة السادسة'), ('04', 'الساعة التاسعة'), ('05', 'الغروب'), ('06', 'النوم'), ('07', 'نصف الليل')],
  'boles': [('01', 'مقدمة كل ساعة'), ('02', 'باكر'), ('03', 'الساعة الثالثة'), ('04', 'الساعة السادسة'), ('05', 'الساعة التاسعة'), ('06', 'الغروب'), ('07', 'النوم'), ('08', 'نصف الليل (الخدمة الأولى)'), ('09', 'نصف الليل (الخدمة الثانية)'), ('10', 'نصف الليل (الخدمة الثالثة)')],
  'adelmaher': [('03', 'باكر'), ('04', 'الساعة الثالثة'), ('05', 'الساعة السادسة'), ('06', 'الساعة التاسعة'), ('07', 'الغروب'), ('08', 'النوم'), ('09', 'نصف الليل')],
  'abufam': [('01', 'باكر'), ('02', 'الساعة الثالثة'), ('03', 'الساعة السادسة'), ('04', 'الساعة التاسعة'), ('05', 'الغروب'), ('06', 'النوم')],
  'gerges': [('01', 'باكر'), ('02', 'الساعة السادسة'), ('03', 'الغروب والنوم'), ('04', 'الستار')],
  'sater': [('01', 'باكر'), ('02', 'الساعة الثالثة'), ('03', 'الساعة السادسة'), ('04', 'الساعة التاسعة'), ('05', 'الغروب'), ('06', 'النوم'), ('07', 'نصف الليل')],
};
