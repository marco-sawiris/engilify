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

  static Future<List<HeroEpisode>> load([String section = 'heroes']) async {
    final hit = _cache[section];
    if (hit != null) return hit;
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
        out.add(HeroEpisode(
          id: '${section == 'heroines' ? 'q' : 'h'}-$id',
          // المدخل الأول «المقدمة» (ماركو ٢٦/١٢).
          title: n == 1 ? 'المقدمة' : _titleOf(lines),
          lines: lines,
        ));
      } catch (_) {
        // ملف مش موجود = وقفنا.
        break;
      }
    }
    _cache[section] = out;
    return out;
  }
}
