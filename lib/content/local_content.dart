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
    'katamars': 'assets/local_content/katamars.json',
  };

  /// داتا الإبصلمودية من التطبيق المرجعي: عربي + معرب لكل فقرة.
  /// بتتقدّم على الملف القديم للمداخل اللي موجودة فيها (ps-01…)،
  /// والباقي بيرجع للملف القديم.
  static const String _psalmodyMa3rab = 'assets/local_content/psalmody_ar_ma3rab.json';
  static Map<String, dynamic>? _ma3rabRoot;

  static final Map<String, Map<String, dynamic>> _cache = {};
  /// خريطة تسبيحات الأيام من التطبيق المرجعي: لكل يوم قايمة ألحان مرتّبة
  /// (رقم اللحن + عنوانه). الملف مش في المستودع، فلو مش موجود بنرجع فاضي.
  static const String _psalmodyDaysMapPath = 'assets/local_content/psalmody_days_map.json';
  static List<Map<String, dynamic>>? _daysMapCache;

  static Future<List<Map<String, dynamic>>> psalmodyDaysMap() async {
    final cached = _daysMapCache;
    if (cached != null) return cached;
    try {
      final raw = await _read(_psalmodyDaysMapPath);
      final root = jsonDecode(raw) as Map<String, dynamic>;
      final days = root['days'] as Map<String, dynamic>;
      _daysMapCache = [
        for (final e in days.entries)
          <String, dynamic>{
            'key': e.key,
            'label': ((e.value as Map)['label'] ?? '').toString(),
            'hymns': ((e.value as Map)['hymns'] as List?) ?? const [],
          },
      ];
    } catch (_) {
      _daysMapCache = const [];
    }
    return _daysMapCache!;
  }


  static bool has(String moduleId) => _paths.containsKey(moduleId);

  /// فهرس مداخل موديول من غير تحميل النصوص: العنوان والقسم وعدد المقاطع.
  static Future<List<Map<String, dynamic>>> index(String moduleId) async {
    final path = _paths[moduleId];
    if (path == null) return const [];
    try {
      final root = _cache[moduleId] ??= jsonDecode(await _read(path)) as Map<String, dynamic>;
      final entries = (root['entries'] as Map<String, dynamic>?) ?? const <String, dynamic>{};
      return [
        for (final e in entries.entries)
          <String, dynamic>{
            'id': e.key,
            'title': ((e.value as Map)['title'] ?? '').toString(),
            'category': ((e.value as Map)['category'] ?? '').toString(),
            'count': ((e.value as Map)['sections'] as List?)?.length ?? 0,
          },
      ];
    } catch (_) {
      return const [];
    }
  }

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

  /// مدخل من داتا المرجع (عربي + معرب)، أو null لو المدخل مش فيها.
  static Future<List<ContentSection>?> _sectionsMa3rab(String entryId) async {
    try {
      final root = _ma3rabRoot ??= jsonDecode(await _read(_psalmodyMa3rab)) as Map<String, dynamic>;
      final entry = (root['entries'] as Map<String, dynamic>?)?[entryId] as Map<String, dynamic>?;
      final list = entry?['sections'] as List?;
      if (list == null || list.isEmpty) return null;
      final out = <ContentSection>[];
      for (var i = 0; i < list.length; i++) {
        final m = list[i] as Map<String, dynamic>;
        final title = (m['t'] as String?) ?? '';
        final ps = (m['p'] as List?) ?? const [];
        final ar = <String>[];
        final ma = <String>[];
        for (final p in ps) {
          if (p is Map) {
            ar.add((p['arabic'] as String?) ?? '');
            ma.add((p['ma3rab'] as String?) ?? '');
          } else if (p is String) {
            ar.add(p);
            ma.add('');
          }
        }
        if (ar.isEmpty) continue;
        final hasMa = ma.any((x) => x.trim().isNotEmpty);
        out.add(ContentSection(
          id: '$entryId-$i',
          title: title.isEmpty ? 'الجزء ${i + 1}' : title,
          paragraphs: ar,
          ma3rab: hasMa ? ma : null,
        ));
      }
      return out.isEmpty ? null : out;
    } catch (_) {
      return null;
    }
  }

  static Future<List<ContentSection>?> sections(String moduleId, String entryId) async {
    if (moduleId == 'psalmody') {
      final m = await _sectionsMa3rab(entryId);
      if (m != null) return m;
    }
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
        final ps = (m['p'] as List?) ?? const [];
        // الفقرات بتيجي يا نص عربي لوحده (النصوص القديمة)، يا خريطة
        // {ar, ma3rab} (دلل أسبوع الآلام). بنحوّل الاتنين لصفوف عربي + معرّب،
        // والسطر اللي مالهوش معرّب بيفضل عربي بس من غير ما يبان ناقص.
        final ar = <String>[];
        final ma = <String>[];
        for (final p in ps) {
          if (p is Map) {
            ar.add((p['ar'] as String?) ?? (p['arabic'] as String?) ?? '');
            ma.add((p['ma3rab'] as String?) ?? '');
          } else if (p is String) {
            ar.add(p);
            ma.add('');
          }
        }
        if (ar.isEmpty) continue;
        final hasMa = ma.any((x) => x.trim().isNotEmpty);
        out.add(ContentSection(
          id: '$entryId-$i',
          title: title.isEmpty ? 'الجزء ${i + 1}' : title,
          paragraphs: ar,
          ma3rab: hasMa ? ma : null,
        ));
      }
      return out.isEmpty ? null : out;
    } catch (_) {
      return null;
    }
  }
}
