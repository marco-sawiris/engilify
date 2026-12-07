import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'models.dart';

/// نصوص مخزّنة محليًا لكل قسم، من موقع الأنبا تكلا هيمانوت.
/// الملفات دي مش في المستودع العام: بتتحمّل من assets/local_content وقت التشغيل،
/// ولو مش موجودة التطبيق بيرجع لهيكل الأقسام بس من غير نص.
class LocalContent {
  static const Map<String, String> _paths = {
    'khulagy': 'assets/local_content/khulagy.json',
    'psalmody': 'assets/local_content/psalmody.json',
  };

  static final Map<String, Map<String, dynamic>> _cache = {};

  static bool has(String moduleId) => _paths.containsKey(moduleId);

  static Future<String> _read(String path) async {
    try {
      final data = await rootBundle.load('$path.gz');
      return utf8.decode(gzip.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)));
    } catch (_) {
      return rootBundle.loadString(path);
    }
  }

  /// عدد المقاطع لكل مدخل، من غير ما نحمّل النصوص نفسها.
  static Future<Map<String, int>> counts(String moduleId) async {
    final path = _paths[moduleId];
    if (path == null) return const {};
    try {
      final root = _cache[moduleId] ??= jsonDecode(await _read(path)) as Map<String, dynamic>;
      final entries = (root['entries'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
      return {
        for (final e in entries.entries)
          e.key: ((e.value as Map<String, dynamic>)['sections'] as List?)?.length ?? 0,
      };
    } catch (_) {
      return const {};
    }
  }

  static Future<List<ContentSection>?> sections(String moduleId, String entryId) async {
    final path = _paths[moduleId];
    if (path == null) return null;
    try {
      final root = _cache[moduleId] ??= jsonDecode(await _read(path)) as Map<String, dynamic>;
      final entry = (root['entries'] as Map<String, dynamic>?)?[entryId] as Map<String, dynamic>?;
      final list = entry?['sections'] as List?;
      if (list == null || list.isEmpty) return null;
      final out = <ContentSection>[];
      for (var i = 0; i < list.length; i++) {
        final m = list[i] as Map<String, dynamic>;
        final title = (m['t'] as String?) ?? '';
        final p = (m['p'] as List?)?.cast<String>() ?? const <String>[];
        if (p.isEmpty) continue;
        out.add(ContentSection(id: '$entryId-$i', title: title.isEmpty ? 'الجزء ${i + 1}' : title, paragraphs: p));
      }
      return out.isEmpty ? null : out;
    } catch (_) {
      return null;
    }
  }
}
