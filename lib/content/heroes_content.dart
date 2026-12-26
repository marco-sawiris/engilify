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

  /// الجرد الرسمي الوحيد: heroes_manifest.json — عنوان، مدة، صوت، غلاف، ملف النص.
  static const String _manifestPath = 'assets/heroes/manifest.json';

  static final Map<String, List<HeroEpisode>> _cache = {};

  static String _dirOf(String section) =>
      section == 'heroines' ? _heroinesDir : _heroesDir;

  static Future<List<HeroEpisode>> load([String section = 'heroes']) async {
    final hit = _cache[section];
    if (hit != null) return hit;
    final out = <HeroEpisode>[];
    try {
      final raw = await rootBundle.loadString(_manifestPath);
      final root = jsonDecode(raw) as Map<String, dynamic>;
      final ser = root[section == 'heroines' ? 'amirat' : 'abtal'] as Map?;
      for (final e in (ser?['entries'] as List? ?? const [])) {
        final m = e as Map<String, dynamic>;
        final n = (m['number'] as num?)?.toInt() ?? 0;
        final id = n.toString().padLeft(2, '0');
        final title = (m['title'] as String? ?? '').trim();
        final lines = <String>[];
        try {
          final txt = await rootBundle.loadString('${_dirOf(section)}$id.txt');
          final all = [
            for (final l in txt.split('\n'))
              if (l.trim().isNotEmpty) l.trim(),
          ];
          // أول سطر في الملف = اسم الحكاية، مش جزء من النص.
          if (all.isNotEmpty && all.first == title) {
            lines.addAll(all.skip(1));
          } else {
            lines.addAll(all);
          }
        } catch (_) {}
        final dur = (m['duration_seconds'] as num?)?.toInt();
        out.add(HeroEpisode(
          id: '${section == 'heroines' ? 'q' : 'h'}-$id',
          title: title,
          lines: lines,
          durMs: dur == null ? null : dur * 1000,
          audio: m['audio'] as String?,
          cover: m['cover'] as String?,
        ));
      }
    } catch (_) {}
    _cache[section] = out;
    return out;
  }
}
