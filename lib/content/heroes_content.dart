import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// حلقة من «أبطال وأميرات»: عنوان + أسطر النص (سطر لكل جملة).
/// العنوان والمدة والصوت بييجوا من index لما يوصل؛ ودلوقتي العنوان
/// من أول جملة في الملف، والمدة لسه مش معروفة.
class HeroEpisode {
  final String id;
  final String title;
  final List<String> lines;
  final String? audio;
  final String? cover;
  final int? durMs;

  const HeroEpisode({
    required this.id,
    required this.title,
    required this.lines,
    this.audio,
    this.cover,
    this.durMs,
  });

  String get durationLabel => durMs == null
      ? '—'
      : '${(durMs! ~/ 60000)}:${((durMs! ~/ 1000) % 60).toString().padLeft(2, '0')}';
}

class HeroesContent {
  /// قسمين: أبطال وأميرات — كل واحد ٣١ حلقة (مقدمة + ٣٠).
  static const String _heroesDir = 'assets/heroes/text/';
  static const String _heroinesDir = 'assets/heroes/heroines/text/';

  /// عدد الحلقات اللي وصلت (٠١…٣١). لما index يوصل بياخد مكانه.
  static const int _count = 31;

  /// الجرد الرسمي: عناوين ومدد وأسماء ملفات الصوت والغلاف.
  static const String _indexPath = 'assets/heroes/index.json';

  static final Map<String, List<HeroEpisode>> _cache = {};

  static String _dirOf(String section) =>
      section == 'heroines' ? _heroinesDir : _heroesDir;

  /// أول جملة في الملف = عنوان الحكاية (زي «آدم بطل على صورته.»).
  static String _titleOf(List<String> lines) {
    if (lines.isEmpty) return '';
    final first = lines.first;
    final i = first.indexOf('.');
    final t = (i > 0 ? first.substring(0, i) : first).trim();
    return t.isEmpty ? first.trim() : t;
  }

  /// يحمّل الجرد مرة واحدة: key (abtal/amirat) → رقم الحلقة → بياناتها.
  static Map<String, Map<int, Map<String, dynamic>>>? _index;

  static Future<Map<String, Map<int, Map<String, dynamic>>>> _loadIndex() async {
    final hit = _index;
    if (hit != null) return hit;
    final out = <String, Map<int, Map<String, dynamic>>>{};
    try {
      final raw = await rootBundle.loadString(_indexPath);
      final root = jsonDecode(raw) as Map<String, dynamic>;
      for (final ser in (root['series'] as List? ?? const [])) {
        final key = (ser as Map)['key'] as String? ?? '';
        final m = <int, Map<String, dynamic>>{};
        for (final t in (ser['tracks'] as List? ?? const [])) {
          final tm = t as Map<String, dynamic>;
          final n = (tm['number'] as num?)?.toInt();
          if (n != null) m[n] = tm;
        }
        out[key] = m;
      }
    } catch (_) {}
    _index = out;
    return out;
  }

  static Future<List<HeroEpisode>> load([String section = 'heroes']) async {
    final hit = _cache[section];
    if (hit != null) return hit;
    final index = await _loadIndex();
    final tracks = index[section == 'heroines' ? 'amirat' : 'abtal'] ?? const {};
    final out = <HeroEpisode>[];
    for (var n = 1; n <= _count; n++) {
      final id = n.toString().padLeft(2, '0');
      try {
        final raw = await rootBundle.loadString('${_dirOf(section)}$id.txt');
        final lines = [
          for (final l in raw.split('\n'))
            if (l.trim().isNotEmpty) l.trim(),
        ];
        if (lines.isEmpty) continue;
        final t = tracks[n];
        final dur = (t?['duration_seconds'] as num?)?.toInt();
        out.add(HeroEpisode(
          id: '${section == 'heroines' ? 'q' : 'h'}-$id',
          // العنوان من الجرد الرسمي (ماركو ٢٦/١٢).
          title: (t?['title'] as String?)?.trim().isNotEmpty == true
              ? (t!['title'] as String).trim()
              : (n == 1 ? 'المقدمة' : _titleOf(lines)),
          lines: lines,
          durMs: dur == null ? null : dur * 1000,
          audio: t?['audio_file'] as String?,
          cover: t?['image_file'] as String?,
        ));
      } catch (_) {
        break;
      }
    }
    _cache[section] = out;
    return out;
  }
}
