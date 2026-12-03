import 'dart:convert';

import 'package:flutter/services.dart';

/// قراءات يوم من القطمارس + تذكارات السنكسار، من مصدر محلي مخزّن.
/// الملف اختياري: لو مش موجود، التطبيق بيشتغل عادي من غير قراءات.
class DailyReadingVerse {
  final int n;
  final String t;
  const DailyReadingVerse(this.n, this.t);
}

class DailyReading {
  final String type;
  final String ref;
  final List<DailyReadingVerse> verses;
  const DailyReading({required this.type, required this.ref, required this.verses});

  bool get hasText => verses.isNotEmpty;
}

class DailyService {
  final String name;
  final List<DailyReading> readings;
  const DailyService({required this.name, required this.readings});

  bool get hasText => readings.any((r) => r.hasText);
}

class DailyReadings {
  final String gregorian;
  final String coptic;
  final List<DailyService> services;
  final List<String> synaxariumMemorials;
  final List<(String, String)> synaxariumEntries; // (عنوان، نص)
  final String source;
  const DailyReadings({
    required this.gregorian,
    required this.coptic,
    required this.services,
    required this.synaxariumMemorials,
    this.synaxariumEntries = const [],
    required this.source,
  });

  bool get hasText => services.any((s) => s.hasText);

  static DailyReadings? fromJson(Map<String, dynamic> m) {
    final g = m['gregorian'];
    if (g is! String || g.isEmpty) return null;
    final services = <DailyService>[];
    for (final s in (m['services'] as List? ?? const [])) {
      final sm = s as Map<String, dynamic>;
      final readings = <DailyReading>[];
      for (final r in (sm['readings'] as List? ?? const [])) {
        final rm = r as Map<String, dynamic>;
        final verses = <DailyReadingVerse>[];
        for (final v in (rm['verses'] as List? ?? const [])) {
          final vm = v as Map<String, dynamic>;
          final n = vm['n'];
          final t = vm['t'];
          if (n is int && t is String && t.trim().isNotEmpty) {
            verses.add(DailyReadingVerse(n, t.trim()));
          }
        }
        readings.add(DailyReading(
          type: (rm['type'] as String? ?? '').trim(),
          ref: (rm['ref'] as String? ?? '').trim(),
          verses: verses,
        ));
      }
      services.add(DailyService(name: (sm['name'] as String? ?? '').trim(), readings: readings));
    }
    return DailyReadings(
      gregorian: g,
      coptic: (m['coptic'] as String? ?? '').trim(),
      services: services,
      synaxariumMemorials:
          ((m['synaxariumMemorials'] as List?) ?? const []).whereType<String>().toList(),
      synaxariumEntries: [
        for (final e in (m['synaxariumEntries'] as List? ?? const []))
          if (e is Map && (e['title'] is String))
            ((e['title'] as String).trim(), ((e['body'] as String?) ?? '').trim())
      ],
      source: (m['source'] as String? ?? '').trim(),
    );
  }
}

/// يقرأ الملف المحلي المخزّن. مفيش شبكة هنا ومفيش نصوص مؤلّفة.
class DailyReadingsStore {
  static const assetPath = 'assets/local_content/daily_readings.json';
  static Map<String, DailyReadings>? _byDate;

  static Future<Map<String, DailyReadings>> all() async {
    if (_byDate != null) return _byDate!;
    final out = <String, DailyReadings>{};
    try {
      final raw = await rootBundle.loadString(assetPath);
      final map = json.decode(raw) as Map<String, dynamic>;
      for (final d in (map['days'] as List? ?? const [])) {
        final r = DailyReadings.fromJson(d as Map<String, dynamic>);
        if (r != null) out[r.gregorian] = r;
      }
    } catch (_) {
      // ملف مش موجود أو تالف: نرجّع فاضي، والشاشة بتقول إن النص غير متاح.
    }
    return _byDate = out;
  }

  static Future<DailyReadings?> forDate(DateTime date) async {
    final key = '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    return (await all())[key];
  }
}
