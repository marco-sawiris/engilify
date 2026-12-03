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

  /// عدد جمل الافتتاحية اللي مكتوبة جوّه صورة الهيدر لكل ساعة.
  static const Map<String, int> _sentencesInBanner = {
    'agpeya-prime': 1, 'agpeya-terce': 2, 'agpeya-sext': 3, 'agpeya-none': 2, 'agpeya-vespers': 2,
    'agpeya-compline': 3, 'agpeya-veil': 1, 'agpeya-night1': 1,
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
        var paras = (m['p'] as List).cast<String>();
        // الهيدر المصمّم فيه أول جمل الافتتاحية، فالجمل دي بتتشال من الجسم والباقي بيفضل.
        // خدمتا نصف الليل التانية والتالتة: الهيدر فيه أول فقرة من "بدء الصلاة".
        if (i == 0 && (entryId == 'agpeya-night2' || entryId == 'agpeya-night3') && paras.length > 1) {
          paras = paras.sublist(1);
        }
        final shown = _sentencesInBanner[entryId];
        if (i == 0 && title.isEmpty && shown != null && paras.length == 1) {
          final sents = paras.first.split(RegExp(r'(?<=\.)\s+'));
          final rest = sents.skip(shown).toList();
          if (rest.isEmpty) continue;
          paras = [rest.join(' ')];
        }
        out.add(ContentSection(
          id: '$key-$i',
          title: title.isEmpty ? 'الصلاة' : title,
          paragraphs: paras,
          repeat: (m['n'] as int?) ?? 0,
        ));
      }
      return out;
    } catch (_) {
      return null;
    }
  }
}
