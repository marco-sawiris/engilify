import 'models.dart';

/// تقسيم نص الأجبية لجمل: البلوك اللي بيتظلل ويتنقل عليه الصوت هو الجملة،
/// زي الآية في قارئ الإنجيل. التقسيم ميكانيكي على علامات آخر الجملة الموجودة
/// أصلًا في النص (نقطة، علامة تعجب، علامة سؤال، ثلاث نقط)، والعلامة بتفضل
/// في آخر جملتها.
///
/// نفس الدالة بتستخدمها الشاشة وعدّاد البلوكات، فالترتيب والعدد متطابقين
/// مع قايمة التوقيتات في `assets/agpeya_timings.json`.
List<String> agpeyaSentences(String paragraph) {
  final s = paragraph.trim();
  if (s.isEmpty) return const [];
  final out = <String>[];
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final ch = s[i];
    buf.write(ch);
    final end = ch == '.' || ch == '!' || ch == '?' || ch == '؟' || ch == '…';
    if (!end) continue;
    // آخر الجملة لازم يكون وراها مسافة أو نهاية نص، عشان الأرقام والنقط
    // اللي جوه الكلمة (مثل «د.») ما تقسمش غلط.
    final next = i + 1 < s.length ? s[i + 1] : '';
    if (next.isEmpty || next == ' ') {
      final t = buf.toString().trim();
      if (t.isNotEmpty) out.add(t);
      buf.clear();
    }
  }
  final rest = buf.toString().trim();
  if (rest.isNotEmpty) out.add(rest);
  // فحص سلامة التقسيم: أي بلوك فيه أقل من ٣ حروف عربية (زي «٥.» اللي بتطلع
  // في أول آية) بيتلزق بالبلوك اللي قبله، عشان مايبقاش فيه بلوك وهمي بيتظلل
  // لوحده. لو الفحص ده اتغيّر عدده لأي ساعة، قايمة التوقيتات بتبقى مش مطابقة
  // والخط الزمني بيرجع لمراسي الأقسام بس — فالساعة اللي فيها بلوك قصير
  // محتاجة قياس جديد.
  final clean = <String>[];
  for (final t in out) {
    if (_arLetters.allMatches(t).length < 3 && clean.isNotEmpty) {
      clean[clean.length - 1] = '${clean.last} $t';
    } else {
      clean.add(t);
    }
  }
  return clean.isEmpty ? out : clean;
}

final _arLetters = RegExp(r'[\u0621-\u064A]');

/// جمل ساعة كاملة بترتيب العرض، مع أول جملة لكل جزء.
///
/// الترتيب متولّد من [AgpeyaContent.sections] بعد ما شال جمل الهيدر وأول فقرة
/// في نصف الليل التانية والتالتة، فمطابق لقايمة التوقيتات.
class AgpeyaSentenceBlocks {
  /// كل الجمل بترتيب العرض.
  final List<String> sentences;

  /// أول بلوك (جملة) لكل جزء، بنفس ترتيب [sections].
  final List<int> sectionOffsets;

  /// عدد الجمل في كل جزء.
  final List<int> sectionCounts;

  const AgpeyaSentenceBlocks({
    required this.sentences,
    required this.sectionOffsets,
    required this.sectionCounts,
  });

  int get length => sentences.length;


  /// جمل كل قسم لوحده (بنفس ترتيب العرض) — بيستخدمها خط التوقيت.
  static List<List<String>> perSection(List<ContentSection> sections) {
    final out = <List<String>>[];
    for (final sec in sections) {
      final mine = <String>[];
      for (final p in sec.paragraphs) {
        mine.addAll(agpeyaSentences(p));
      }
      out.add(mine);
    }
    return out;
  }

  static AgpeyaSentenceBlocks of(List<ContentSection> sections) {
    final all = <String>[];
    final offsets = <int>[];
    final counts = <int>[];
    for (final sec in sections) {
      offsets.add(all.length);
      var n = 0;
      for (final p in sec.paragraphs) {
        final parts = agpeyaSentences(p);
        all.addAll(parts);
        n += parts.length;
      }
      counts.add(n);
    }
    return AgpeyaSentenceBlocks(
      sentences: all,
      sectionOffsets: offsets,
      sectionCounts: counts,
    );
  }
}
