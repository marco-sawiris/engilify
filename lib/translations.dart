import 'bible.dart';
import 'tracks.dart';

/// ترجمة كل قارئ (٢٥/١٢). الأسماء القديمة موجودة كمان عشان التراكات المحلية
/// اللي لسه بالاسم القديم.
///
/// الدليل الصوتي: الدرامي بيقرا «كتاب الحياة» (Biblica Open New Arabic
/// Version)، والعربية الجديدة نفسها هي نص ONAV. نصحي وبرسوم وإبراهيم عياد
/// بيقروا فان دايك — اللي هو النص المعروض افتراضيًا في التطبيق.
const Map<String, String> kReaderTranslation = <String, String>{
  kReaderDramaName: kTransOnav,
  kReaderOnav: kTransOnav,
  kReaderNosshyName: kTransVd,
  kReaderBarsoumName: kTransVd,
  kReaderIbrahimMarkName: kTransVd,
  // أسماء التراكات المحلية القديمة (مرقس ١ و٢).
  'برسوم القمص إسحق': kTransVd,
  'د. عادل نصحي': kTransVd,
};

/// ترجمة القارئ (فان دايك لو مش معروف).
String translationForReader(String reader) =>
    kReaderTranslation[reader] ?? kTransVd;

/// اسم الترجمة زي ما يبان للمستخدم.
String translationLabel(String t) =>
    t == kTransOnav ? 'كتاب الحياة' : 'فان دايك';

/// الرسالة اللي بتظهر مرة واحدة لما القارئ يغيّر الترجمة المعروضة.
const String kTranslationSwitchNotice =
    'القارئ ده بيقرأ بترجمة كتاب الحياة، لذلك هيتغير النص المعروض تلقائيًا ليتوافق مع التسجيل الصوتي.';
