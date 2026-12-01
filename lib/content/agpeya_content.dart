import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// نصوص الأجبية المخزّنة محليًا (من موقع الأنبا تكلا)، ساعة لكل مفتاح.
/// الملف مش في المستودع العام، ولو مش موجود التطبيق بيرجع لهيكل الأجزاء بس.
class AgpeyaContent {
  static const String _path = 'assets/local_content/agpeya_hours.json';

  /// مفتاح الساعة في الملف لكل عنصر في الأجبية.
  static const Map<String, String> _keys = {
    'agpeya-prime': 'prime',
    'agpeya-terce': 'terce',
    'agpeya-sext': 'sext',
    'agpeya-none': 'none',
    'agpeya-vespers': 'vespers',
    'agpeya-compline': 'compline',
    'agpeya-veil': 'veil',
    'agpeya-night1': 'midnight',
    'agpeya-night2': 'midnight2',
    'agpeya-night3': 'midnight3',
  };

  static Map<String, dynamic>? _cache;

  static Future<List<ContentSection>?> sections(String entryId) async {
    final key = _keys[entryId];
    if (key == null) return null;
    try {
      _cache ??= jsonDecode(await rootBundle.loadString(_path)) as Map<String, dynamic>;
      final hours = _cache!['hours'] as Map<String, dynamic>?;
      final hour = hours?[key] as Map<String, dynamic>?;
      final list = hour?['sections'] as List?;
      if (list == null) return null;
      final out = <ContentSection>[];
      for (var i = 0; i < list.length; i++) {
        final m = list[i] as Map<String, dynamic>;
        final title = (m['t'] as String?) ?? '';
        out.add(ContentSection(
          id: '$key-$i',
          title: title.isEmpty ? 'الصلاة' : title,
          paragraphs: (m['p'] as List).cast<String>(),
          repeat: (m['n'] as int?) ?? 0,
        ));
      }
      return out;
    } catch (_) {
      return null;
    }
  }
}
