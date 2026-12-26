import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import 'hosted_audio.dart';
import 'tracks.dart';

/// توقيتات الكلمات (كلمة بكلمة) — ٢٥/١٢.
///
/// الملف الواحد = إصحاح واحد: [blocks] فيها لكل آية بداية كل كلمة بالمللي،
/// و[starts] فيها بداية كل آية. أي قيمة -1 معناها الكلمة دي ما اتوقّتش،
/// فبنرجع للتظليل القديم من غير ما نعطّل حاجة.
class WordTimings {
  final List<List<int>> blocks;
  final List<int> starts;
  final double coverage;
  const WordTimings(this.blocks, this.starts, this.coverage);

  int get length => blocks.length;

  static WordTimings? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final b = raw['blocks'];
    final st = raw['block_starts'];
    if (b is! List || st is! List || b.isEmpty) return null;
    final blocks = <List<int>>[];
    for (final row in b) {
      if (row is! List) return null;
      blocks.add([for (final v in row) v is int ? v : -1]);
    }
    // -1 في بداية الآية معناها إنها مش متوقّتة: بناخد بداية اللي قبلها
    // (وأول آية بتبدأ من صفر) عشان الترتيب يفضل منطقي.
    final starts = <int>[];
    var last = 0;
    for (final v in st) {
      final ms = v is int && v >= 0 ? v : last;
      starts.add(ms);
      last = ms;
    }
    final stats = raw['stats'];
    final cov = stats is Map && stats['coverage'] is num
        ? (stats['coverage'] as num).toDouble()
        : 1.0;
    return WordTimings(blocks, starts, cov);
  }

  /// الآية الشغالة عند الوقت [ms] (فهرس من صفر) أو null.
  int? verseAt(int ms) {
    if (starts.isEmpty) return null;
    var idx = -1;
    for (var i = 0; i < starts.length; i++) {
      if (ms >= starts[i]) idx = i;
    }
    return idx < 0 ? null : idx;
  }

  /// فهرس الكلمة الجوّه الآية [verse] عند الوقت [ms]، أو null لو مفيش
  /// توقيت للكلمة دي (كل الكلمات قبلها -1 مثلاً).
  int? wordAt(int verse, int ms) {
    if (verse < 0 || verse >= blocks.length) return null;
    final row = blocks[verse];
    int? idx;
    for (var i = 0; i < row.length; i++) {
      if (row[i] >= 0 && ms >= row[i]) idx = i;
    }
    return idx;
  }
}

/// مشروع الدراما لكل سفر — مسجّل هنا صريح (٢٥/١٢) عشان يبان في الكود من
/// غير ما حد يستنتجه من ملفات الصوت. لازم يفضل مطابق لـkHostedDrama
/// (فيه اختبار بيتأكد من ده).
const Map<int, int> kDramaProjectByBook = {
  // تكوين → الملوك الأول
  0: 1, 1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 1, 9: 1, 10: 1,
  // الملوك الثاني → المزامير
  11: 2, 12: 2, 13: 2, 14: 2, 15: 2, 16: 2, 17: 2, 18: 2,
  // الأمثال → ملاخي
  19: 3, 20: 3, 21: 3, 22: 3, 23: 3, 24: 3, 25: 3, 26: 3, 27: 3, 28: 3,
  29: 3, 30: 3, 31: 3, 32: 3, 33: 3, 34: 3, 35: 3, 36: 3, 37: 3, 38: 3,
  // متى → الرؤيا
  39: 4, 40: 4, 41: 4, 42: 4, 43: 4, 44: 4, 45: 4, 46: 4, 47: 4, 48: 4,
  49: 4, 50: 4, 51: 4, 52: 4, 53: 4, 54: 4, 55: 4, 56: 4, 57: 4, 58: 4,
  59: 4, 60: 4, 61: 4, 62: 4, 63: 4, 64: 4, 65: 4,
};

/// مشروع التوقيتات على Cloudflare Pages. كل التوقيتات في مشروع واحد
/// منفصل عن مشاريع الصوت (٢٥/١٢): الرفع على مشروع الصوت بيمسح أي ملف
/// مش في الرفعة الجديدة، فمكانها لوحدها أأمن.
const String kTimingsHost = 'https://engilify-timings.pages.dev/';

/// بادئة توقيتات الدرامي المحوّلة على كلمات كتاب الحياة (٢٥/١٢).
const String kDramaOnavPrefix = 'drama-onav';

/// مصدر توقيتات قارئ معيّن: (المضيف، بادئة أسماء الملفات).
typedef TimingsSource = ({String host, String prefix});

/// تحميل وتخزين توقيتات الكلمات.
/// القاعدة (ماركو ٢٥/١٢): لو الملف مش موجود أو التحميل فشل، التطبيق يكمل
/// من غيره بهدوء — مفيش أي رسالة خطأ للمستخدم.
class WordTimingsStore {
  WordTimingsStore._();

  /// الأجبية مدمجة في التطبيق (ملف لكل قارئ مضغوط).
  static const _agpeyaAssetDir = 'assets/timings/agpeya';

  /// مزامير المعلم إبراهيم عياد (٢٦/١٢): التوقيتات مدمجة في التطبيق في ملف
  /// واحد (مفتاح كل مزمور `PSA<رقم>`) — مش على مشروع Pages، فمابتأخّرش
  /// ومابتحتاجش نت بعد أول تثبيت.
  /// الملف JSON عادي مش gzip: فك الضغط بـ dart:io مش موجود على الويب فكان
  /// بيرجّع null وبيكسر التظليل كلمة-كلمة (٢٦/١٢).
  static const _ibrahimPsalmsAsset = 'assets/timings/ibrahim-psalms.json';
  static Map<String, WordTimings>? _ibrahimPsalms;

  static final Map<String, WordTimings?> _mem = {};
  static final List<String> _memOrder = [];
  static const int _memMax = 8;

  static final Map<String, Map<String, String>?> _index = {};

  /// كود السفر (GEN, MAT, …) لكل فهرس — من قوايم الصوت نفسها.
  static final Map<int, String> _codeByBook = () {
    final m = <int, String>{};
    for (final list in [kHostedNosshy, kHostedBarsoum, kHostedDrama]) {
      for (final b in list) {
        final i = b.bookIndex;
        if (i != null) m[i] = b.id.toLowerCase();
      }
    }
    return m;
  }();

  /// مصدر التوقيتات للقارئ ده في السفر ده، أو null لو القارئ مالوش توقيتات
  /// مستضافة (إبراهيم عياد لسه مفيش له توقيتات).
  static TimingsSource? sourceFor(String voice, int bookIndex) {
    if (voice == kReaderNosshyName) {
      return (host: kTimingsHost, prefix: 'nosshy');
    }
    if (voice == kReaderBarsoumName) {
      // الأناجيل الأربعة عند برسوم تسجيل تاني (مشروع barsoum-gospels).
      final gospels = bookIndex >= 39 && bookIndex <= 42;
      return (
        host: kTimingsHost,
        prefix: gospels ? 'barsoum-gospels' : 'barsoum'
      );
    }
    if (voice == kReaderOnav) {
      // العربية الجديدة: توقيتات كلمات مقاسة على نص كتاب الحياة نفسه (٢٥/١٢).
      // الإصحاحات الستة الضعيفة مش في الفهرس، فبترجع null وتتلوّن آية بآية.
      return (host: kTimingsHost, prefix: 'onav');
    }
    if (voice == kReaderDramaName) {
      // الدرامي بيقرا نص كتاب الحياة (مش فان دايك المعروض)، فبقى له ملف
      // توقيتات خاص بيه متحوّل على كلمات كتاب الحياة (٢٥/١٢).
      // الرجوع للقديم (drama1-4) لو الملف الجديد مش موجود — في forChapter.
      if (kDramaProjectByBook[bookIndex] == null) return null;
      return (host: kTimingsHost, prefix: kDramaOnavPrefix);
    }
    return null;
  }

  /// المصدر القديم للدرامي (توقيتات مفهرسة على كلمات فان دايك) — للرجوع بس.
  static TimingsSource? _legacyDramaSource(int bookIndex) {
    final p = kDramaProjectByBook[bookIndex];
    if (p == null) return null;
    return (host: kTimingsHost, prefix: 'drama$p');
  }

  static Future<Directory?> _cacheDir(String prefix) async {
    try {
      final d = await getApplicationSupportDirectory();
      final dir = Directory('${d.path}/timings/$prefix');
      if (!await dir.exists()) await dir.create(recursive: true);
      return dir;
    } catch (_) {
      return null;
    }
  }

  static void _remember(String key, WordTimings? v) {
    _mem[key] = v;
    _memOrder.remove(key);
    _memOrder.add(key);
    while (_memOrder.length > _memMax) {
      _mem.remove(_memOrder.removeAt(0));
    }
  }

  /// توقيتات إصحاح كامل، أو null بهدوء.
  static Future<WordTimings?> forChapter(
      {required String voice,
      required int bookIndex,
      required int chapter}) async {
    // مزامير إبراهيم عياد مدمجة، مش على الشبكة.
    if (voice == kReaderIbrahimMarkName && bookIndex == 18) {
      final t = await _ibrahimPsalmsChapter(chapter);
      _remember('ibrahimpsalms:PSA$chapter', t);
      return t;
    }
    final src = sourceFor(voice, bookIndex);
    final code = _codeByBook[bookIndex];
    if (src == null || code == null) return null;
    final got = await _loadSource(src, code, chapter);
    if (got != null || voice != kReaderDramaName) return got;
    // الرجوع لتوقيتات الدرامي القديمة (المفهرسة على فان دايك) لو الجديدة
    // مش موجودة على السيرفر.
    final legacy = _legacyDramaSource(bookIndex);
    if (legacy == null) return null;
    return _loadSource(legacy, code, chapter);
  }

  static Future<WordTimings?> _loadSource(
      TimingsSource src, String code, int chapter) async {
    final key = '${src.prefix}:$code$chapter';
    if (_mem.containsKey(key)) return _mem[key];

    final dir = await _cacheDir(src.prefix);
    // ١) كاش على الجهاز (إصحاح اتجاب قبل كده).
    if (dir != null) {
      final f = File('${dir.path}/$code$chapter.json');
      if (await f.exists()) {
        try {
          final t = WordTimings.fromJson(jsonDecode(await f.readAsString()));
          _remember(key, t);
          return t;
        } catch (_) {
          // ملف بايظ: بنمسحه ونكمل على الشبكة.
          try {
            await f.delete();
          } catch (_) {}
        }
      }
    }
    // ٢) ملف القارئ الكامل (لو اتحمّل أوفلاين).
    if (dir != null) {
      final all = File('${dir.path}/all.json.gz');
      if (await all.exists()) {
        final t = await _readMerged(all, '$code$chapter');
        if (t != null) {
          _remember(key, t);
          return t;
        }
      }
    }
    // ٣) الشبكة: الفهرس بيقول اسم الملف، وبعده الملف نفسه.
    final name = await _chapterFile(src, '$code$chapter');
    if (name == null) {
      _remember(key, null);
      return null;
    }
    final body = await _http('${src.host}${src.prefix}/timings/$name');
    if (body == null) {
      _remember(key, null);
      return null;
    }
    WordTimings? t;
    try {
      t = WordTimings.fromJson(jsonDecode(body));
    } catch (_) {
      t = null;
    }
    if (t != null && dir != null) {
      try {
        await File('${dir.path}/$code$chapter.json').writeAsString(body);
      } catch (_) {}
    }
    _remember(key, t);
    return t;
  }

  /// تحميل توقيتات قارئ كامل أوفلاين (ملف واحد مضغوط على السيرفر).
  /// بيرجع true لو نجح؛ الفشل بيتبلع بهدوء.
  static Future<bool> prefetchAll(String voice, {int bookIndex = 39}) async {
    final src = sourceFor(voice, bookIndex);
    if (src == null) return false;
    final dir = await _cacheDir(src.prefix);
    if (dir == null) return false;
    final target = File('${dir.path}/all.json.gz');
    if (await target.exists()) return true;
    final bytes = await _httpBytes('${src.host}${src.prefix}/timings/all.json.gz');
    if (bytes == null) return false;
    try {
      await target.writeAsBytes(bytes);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<WordTimings?> _readMerged(File f, String key) async {
    try {
      final raw = await f.readAsBytes();
      final text = utf8.decode(gzip.decode(raw));
      final map = jsonDecode(text);
      if (map is Map) return WordTimings.fromJson(map[key]);
    } catch (_) {}
    return null;
  }

  static Future<String?> _chapterFile(TimingsSource src, String key) async {
    var idx = _index[src.prefix];
    if (idx == null) {
      final body = await _http('${src.host}${src.prefix}/timings/index.json');
      if (body != null) {
        try {
          final m = jsonDecode(body);
          if (m is Map) {
            idx = {
              for (final e in m.entries) '${e.key}': '${e.value}',
            };
          }
        } catch (_) {}
      }
      _index[src.prefix] = idx;
    }
    return idx?[key];
  }

  static Future<String?> _http(String url) async {
    final bytes = await _httpBytes(url);
    if (bytes == null) return null;
    try {
      return utf8.decode(bytes);
    } catch (_) {
      return null;
    }
  }

  static Future<List<int>?> _httpBytes(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
    try {
      final req = await client.getUrl(Uri.parse(url));
      final res = await req.close().timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final out = <int>[];
      await for (final chunk in res) {
        out.addAll(chunk);
      }
      return out;
    } catch (_) {
      return null;
    } finally {
      client.close();
    }
  }

  /// توقيتات مزمور عند إبراهيم عياد من الملف المدمج، أو null بهدوء.
  static Future<WordTimings?> _ibrahimPsalmsChapter(int chapter) async {
    var m = _ibrahimPsalms;
    if (m == null) {
      final out = <String, WordTimings>{};
      try {
        final bytes = await rootBundle.load(_ibrahimPsalmsAsset);
        final text = utf8.decode(bytes.buffer.asUint8List());
        final raw = jsonDecode(text);
        if (raw is Map) {
          for (final e in raw.entries) {
            final t = WordTimings.fromJson(e.value);
            if (t != null) out['${e.key}'] = t;
          }
        }
      } catch (_) {}
      m = out;
      _ibrahimPsalms = m;
    }
    return m['PSA$chapter'] ?? m['$chapter'];
  }

  /// توقيتات الأجبية المدمجة لقارئ: مفتاح كل ساعة = اسم الملف (01.prime …).
  static Future<Map<String, WordTimings>> agpeya(String slug) async {
    try {
      final bytes = await rootBundle.load('$_agpeyaAssetDir/$slug.json.gz');
      final text = utf8.decode(gzip.decode(bytes.buffer.asUint8List()));
      final map = jsonDecode(text);
      if (map is! Map) return const {};
      final out = <String, WordTimings>{};
      for (final e in map.entries) {
        final t = WordTimings.fromJson(e.value);
        if (t != null) out['${e.key}'] = t;
      }
      return out;
    } catch (_) {
      return const {};
    }
  }
}
