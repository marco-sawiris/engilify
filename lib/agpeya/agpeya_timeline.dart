// خط زمني كامل لأجزاء الصلاة: كل بلوك (جملة) ليه بداية بالمللي ثانية.
//
// الفكرة: الملفات المقاسة بتدّي نقاط مرساة (بداية كل قسم، وأحيانًا بداية بعض
// الجمل). أي بلوك من غير توقيت بيتحسب بالتناسب مع طول نصه بين أقرب مرساتين
// **جوه نفس القسم**، فمفيش بلوك بيفضل من غير توقيت جوه التسجيل، ومفيش بلوك
// بياخد وقت بره قسمه.
//
// البلوكات اللي قبل أول مرساة (أجزاء مش موجودة في التسجيل أصلًا، زي المقدمة في
// تسجيل بيبدأ من المزمور الأول) بتفضل -1، والشاشة بتقول «الجزء ده مش في التلاوة
// دي» بدل ما تدوس ومايحصلش حاجة.
import 'dart:math' as math;

enum BlockQuality { missing, measured, interpolated }

class ResolvedTimeline {
  final List<int> starts; // -1 فقط قبل بداية التسجيل
  final List<BlockQuality> quality;
  final bool estimated; // مفيش أي قياس للتسجيل ده: تنقّل على مستوى الأقسام بس
  final int firstTimed;

  /// هامش الخطأ بالمللي لكل بلوك: ٣٠٠٠ للمقيس (±٣ ث سماحية فحص السكوت)،
  /// وطول المدى بين المرساتين اللي حواليه للمحسوب بالتناسب، و-١ لما يكون
  /// مجهول (بلوك مش جوه التسجيل).
  final List<int> errMs;

  ResolvedTimeline(this.starts, this.quality, this.estimated, [List<int>? err])
      : firstTimed = starts.indexWhere((m) => m >= 0),
        errMs = err ?? List<int>.filled(starts.length, -1);

  /// حد التظليل: بلوك هامش خطأه أكبر من ده بيتظلل قسمه كله بدل الجملة نفسها.
  static const int maxBlockErrMs = 25000;

  /// هل ينفع نلوّن البلوك ده لوحده؟ (مفيش إيحاء إن جملة غير متوقّتة بتتقال)
  bool colorBlock(int i) =>
      !estimated && i >= 0 && i < starts.length && quality[i] == BlockQuality.measured
          ? true
          : (!estimated && i >= 0 && i < starts.length && errMs[i] >= 0 && errMs[i] <= maxBlockErrMs);

  /// آخر بلوك بدايته <= posMs، أو -1.
  int indexAt(int posMs) {
    if (firstTimed < 0) return -1;
    var lo = firstTimed, hi = starts.length - 1, ans = -1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (starts[mid] <= posMs) {
        ans = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return ans;
  }
}

final _arLetter = RegExp(r'[\u0621-\u064A]');

/// وزن النص: عدد الحروف العربية + وقفة ثابتة بعد كل جملة.
int _weight(String s) => _arLetter.allMatches(s).length + 6;

/// [sections] جمل كل قسم معروض (بنفس تقسيم الشاشة)،
/// [sectionStarts] بداية كل قسم أو -1، [blockStarts] بداية كل جملة أو -1،
/// [durationMs] مدة التسجيل.
ResolvedTimeline? resolveTimeline({
  required List<List<String>> sections,
  List<int>? sectionStarts,
  List<int>? blockStarts,
  int? durationMs,
}) {
  final w = <int>[];
  final first = <int>[];
  for (final s in sections) {
    first.add(w.length);
    for (final t in s) {
      w.add(_weight(t));
    }
  }
  final n = w.length;
  if (n == 0) return null;

  final ss = (sectionStarts != null && sectionStarts.length == sections.length) ? sectionStarts : null;
  final bs = (blockStarts != null && blockStarts.length == n) ? blockStarts : null;
  final dur = (durationMs != null && durationMs > 0) ? durationMs : null;

  // مفيش أي مرساة خالص: تقدير كامل من مدة الملف، والتنقّل على مستوى الأقسام بس.
  var anyAnchor = false;
  if (ss != null) {
    for (final v in ss) {
      if (v >= 0) anyAnchor = true;
    }
  }
  if (bs != null) {
    for (final v in bs) {
      if (v >= 0) anyAnchor = true;
    }
  }
  if (!anyAnchor) {
    if (dur == null) return null;
    final total = w.fold<int>(0, (a, b) => a + b);
    final starts = List<int>.filled(n, 0);
    var acc = 0;
    for (var i = 0; i < n; i++) {
      starts[i] = (dur * acc / total).round();
      acc += w[i];
    }
    return ResolvedTimeline(starts, List<BlockQuality>.filled(n, BlockQuality.interpolated), true,
        List<int>.filled(n, -1));
  }

  final starts = List<int>.filled(n, -1);
  final q = List<BlockQuality>.filled(n, BlockQuality.missing);

  for (var si = 0; si < sections.length; si++) {
    final s0 = first[si];
    final s1 = si + 1 < sections.length ? first[si + 1] : n;
    if (s1 <= s0) continue;

    // حدود القسم: مرساة بدايته، وبداية القسم اللي بعده (أو مدة الملف).
    var lo = ss != null ? ss[si] : -1;
    // مفيش مرساة على مستوى القسم؟ نستخدم أول بلوك مقيس جوه القسم نفسه.
    // (الساعات اللي جدولها بلوك-بلوك بس، زي جداول برسوم الجديدة)
    if (lo < 0 && bs != null) {
      for (var k = s0; k < s1; k++) {
        if (bs[k] >= 0) {
          lo = bs[k];
          break;
        }
      }
    }
    if (lo < 0) {
      for (var k = s0 - 1; k >= 0; k--) {
        if (starts[k] >= 0) {
          lo = starts[k];
          break;
        }
      }
    }
    if (lo < 0) continue; // القسم ده قبل بداية التسجيل: يفضل -1

    var hi = dur ?? -1;
    if (ss != null && si + 1 < sections.length && ss[si + 1] >= 0) {
      hi = ss[si + 1];
    } else if (bs != null && si + 1 < sections.length) {
      // نهاية القسم = أول بلوك مقيس في القسم اللي بعده (لو موجود)
      for (var k = s1; k < (si + 2 < sections.length ? first[si + 2] : n); k++) {
        if (bs[k] >= 0) {
          hi = bs[k];
          break;
        }
      }
    }
    if (hi <= lo) hi = -1;

    final pts = <int>[];
    if (bs != null) {
      for (var k = s0; k < s1; k++) {
        if (bs[k] >= 0) pts.add(k);
      }
    }

    starts[s0] = lo;
    q[s0] = BlockQuality.measured;

    var fromIdx = s0;
    var fromMs = lo;
    for (final k in pts) {
      final ms = bs![k];
      if (k <= fromIdx) {
        if (ms > fromMs) {
          fromMs = ms;
          starts[s0] = ms;
        }
        continue;
      }
      _fill(starts, q, w, fromIdx, fromMs, k, ms);
      // البلوك اللي عليه قياس بيفضل مقيس: _fill بتملأ اللي بينه وبين اللي
      // قبله بس، والوقت والجودة بتاعته لازم يتسجلوا هنا وإلا كل القياسات
      // بتتحوّل «محسوبة بالتناسب» وهامش خطأها يبقى المدى كله.
      starts[k] = ms;
      q[k] = BlockQuality.measured;
      fromIdx = k;
      fromMs = ms;
    }
    if (hi > fromMs) {
      _fill(starts, q, w, fromIdx, fromMs, s1, hi);
    } else {
      for (var k = fromIdx + 1; k < s1; k++) {
        if (starts[k] < 0) {
          starts[k] = fromMs;
          q[k] = BlockQuality.interpolated;
        }
      }
    }
  }

  // ضمان إن كل وقت جوه التسجيل ومتزايد.
  var carry = -1;
  for (var i = 0; i < n; i++) {
    if (starts[i] < 0) {
      if (carry >= 0) {
        starts[i] = carry;
        q[i] = BlockQuality.interpolated;
      }
    } else {
      if (carry > starts[i]) starts[i] = carry;
      if (dur != null && starts[i] > dur) starts[i] = dur;
      carry = starts[i];
    }
  }
  // هامش الخطأ: المقيس ±٣ ث، والمحسوب بالتناسب جوه المدى بين المرساتين
  // اللي حواليه فأسوأ خطأ = طول المدى ده.
  final err = List<int>.filled(n, -1);
  for (var i = 0; i < n; i++) {
    if (q[i] == BlockQuality.measured) {
      err[i] = 3000;
      continue;
    }
    if (q[i] != BlockQuality.interpolated) continue;
    var lo = -1, hi = -1;
    for (var k = i - 1; k >= 0; k--) {
      if (q[k] == BlockQuality.measured) {
        lo = starts[k];
        break;
      }
    }
    for (var k = i + 1; k < n; k++) {
      if (q[k] == BlockQuality.measured) {
        hi = starts[k];
        break;
      }
    }
    if (lo >= 0 && hi > lo) err[i] = hi - lo;
  }
  return ResolvedTimeline(starts, q, false, err);
}

/// توزيع البلوكات من [fromIdx] (بدايته [fromMs]) لحد [endIdx] (بدايته [toMs])
/// بالتناسب مع طول النص. [endIdx] نفسه مش بيتغيّر.
void _fill(List<int> starts, List<BlockQuality> q, List<int> w, int fromIdx, int fromMs, int endIdx, int toMs) {
  final span = toMs - fromMs;
  var total = 0;
  for (var k = fromIdx; k < endIdx; k++) {
    total += w[k];
  }
  if (total <= 0) total = endIdx - fromIdx;
  var acc = w[fromIdx];
  for (var k = fromIdx + 1; k < endIdx; k++) {
    final t = fromMs + (span * acc / total).round();
    starts[k] = math.max(fromMs, math.min(toMs, t));
    q[k] = BlockQuality.interpolated;
    acc += w[k];
  }
  starts[fromIdx] = fromMs;
  if (q[fromIdx] == BlockQuality.missing) q[fromIdx] = BlockQuality.interpolated;
}
