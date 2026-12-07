import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// فقرة واحدة في نص صلاة: عربي أو إنجليزي.
class LiturgyPara {
  final String text;
  final String lang;
  const LiturgyPara(this.text, this.lang);

  bool get isArabic => lang != 'en';
}

/// صفحة من صفحات الصلاة (كل صفحة في كتب الأنبا تكلا ليها عنوانها).
class LiturgyPage {
  final String title;
  final List<LiturgyPara> paras;
  const LiturgyPage({this.title = '', required this.paras});
}

/// قسم/جزء من الصلاة: مجموعة صفحات، أو فقرات على طول.
class LiturgySection {
  final String id;
  final String title;
  final List<LiturgyPage> pages;
  const LiturgySection({required this.id, required this.title, required this.pages});

  int get paraCount => pages.fold(0, (a, p) => a + p.paras.length);
}

/// يوم من أيام أسبوع الآلام، من فهرس دلل أسبوع الآلام.
class LiturgyDay {
  final String id;
  final String title;
  final String file;
  final int pages;
  final int paragraphs;
  const LiturgyDay({
    required this.id,
    required this.title,
    required this.file,
    required this.pages,
    required this.paragraphs,
  });
}

/// نصوص الصلوات اللي وصلت من الأنبا تكلا وكنيسة الأنبا بيشوي.
/// الشكل محفوظ زي ما وصل: أقسام وصفحات وفقرات، عربي وإنجليزي جنب بعض.
/// دلل أسبوع الآلام متقسّم يوم لكل ملف (١٠ ملفات) عشان اليوم يتفتح لوحده
/// من غير ما التطبيق يحمّل ٣.٧ ميجا كل مرة.
class LiturgyContent {
  static const String holyWeekIndex = 'assets/local_content/holy_week/index.json';
  static const String sagda = 'assets/local_content/salat_al_sagda.json';
  static const String lakan = 'assets/local_content/lakan_set.json';

  static final Map<String, Map<String, dynamic>> _cache = {};

  static Future<String> _read(String path) async {
    try {
      final data = await rootBundle.load('$path.gz');
      return utf8.decode(gzip.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)));
    } catch (_) {
      return rootBundle.loadString(path);
    }
  }

  static Future<Map<String, dynamic>?> _json(String path) async {
    final hit = _cache[path];
    if (hit != null) return hit;
    try {
      final m = jsonDecode(await _read(path)) as Map<String, dynamic>;
      _cache[path] = m;
      return m;
    } catch (_) {
      return null;
    }
  }

  /// فهرس أيام أسبوع الآلام (صغير: عناوين وأعداد بس).
  static Future<List<LiturgyDay>> days() async {
    final m = await _json(holyWeekIndex);
    final list = (m?['sections'] as List?) ?? const [];
    return [
      for (final e in list)
        if (e is Map<String, dynamic>)
          LiturgyDay(
            id: (e['id'] as String?) ?? '',
            title: (e['title_ar'] as String?) ?? '',
            file: (e['file'] as String?) ?? '',
            pages: (e['pages'] as num?)?.toInt() ?? 0,
            paragraphs: (e['paragraphs'] as num?)?.toInt() ?? 0,
          ),
    ];
  }

  /// أقسام ملف صلاة. [itemIndex] للقانات: الملف فيه تلات لقانات، كل واحد عنصر.
  static Future<List<LiturgySection>> sections(String path, {int? itemIndex}) async {
    final root = await _json(path);
    if (root == null) return const [];
    var node = root;
    if (itemIndex != null) {
      final items = root['items'] as List?;
      if (items == null || itemIndex < 0 || itemIndex >= items.length) return const [];
      final it = items[itemIndex];
      if (it is! Map<String, dynamic>) return const [];
      node = it;
    }
    final out = <LiturgySection>[];

    // مقدمة الترتيب لو موجودة (صلاة السجدة، لقان الرسل).
    for (final key in ['order_ar', 'order']) {
      final intro = node[key];
      if (intro is List && intro.isNotEmpty) {
        final paras = _paras(intro);
        if (paras.isNotEmpty) {
          out.add(LiturgySection(id: 'intro', title: 'الترتيب', pages: [LiturgyPage(paras: paras)]));
        }
      }
    }

    final secs = node['sections'];
    final parts = node['parts'];
    if (secs is List && secs.isNotEmpty) {
      for (var i = 0; i < secs.length; i++) {
        final s = _section(secs[i], i);
        if (s != null) out.add(s);
      }
    } else if (parts is List && parts.isNotEmpty) {
      for (var i = 0; i < parts.length; i++) {
        final s = _section(parts[i], i);
        if (s != null) out.add(s);
      }
    } else {
      final s = _section(node, 0);
      if (s != null) out.add(s);
    }
    return out;
  }

  static LiturgySection? _section(dynamic raw, int i) {
    if (raw is! Map<String, dynamic>) return null;
    final title = (raw['title_ar'] as String?) ??
        (raw['source_title'] as String?) ??
        (raw['title_en'] as String?) ??
        'الجزء ${i + 1}';
    final pages = <LiturgyPage>[];

    final rawPages = raw['pages'];
    if (rawPages is List && rawPages.isNotEmpty && rawPages.first is Map) {
      for (final p in rawPages) {
        if (p is! Map<String, dynamic>) continue;
        final paras = _paras(p['paragraphs']);
        if (paras.isEmpty) continue;
        pages.add(LiturgyPage(title: (p['title_ar'] as String?) ?? '', paras: paras));
      }
    }
    if (pages.isEmpty) {
      final paras = _paras(raw['paragraphs']);
      if (paras.isNotEmpty) pages.add(LiturgyPage(paras: paras));
    }
    if (pages.isEmpty) return null;
    return LiturgySection(id: (raw['id'] as String?) ?? 'sec$i', title: title, pages: pages);
  }

  static List<LiturgyPara> _paras(dynamic raw) {
    if (raw is! List) return const [];
    final out = <LiturgyPara>[];
    for (final p in raw) {
      if (p is String) {
        final tt = p.trim();
        if (tt.isNotEmpty) out.add(LiturgyPara(tt, 'ar'));
      } else if (p is Map<String, dynamic>) {
        final t = ((p['text'] as String?) ?? '').trim();
        if (t.isNotEmpty) out.add(LiturgyPara(t, (p['lang'] as String?) ?? 'ar'));
      }
    }
    return out;
  }
}
