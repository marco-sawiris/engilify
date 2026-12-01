import 'dart:convert';
import 'dart:io';

void main() {
  final failures = <String>[];

  Map<String, dynamic>? readJson(String path) {
    final file = File(path);
    if (!file.existsSync()) {
      failures.add('Missing: $path');
      return null;
    }
    try {
      return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    } catch (error) {
      failures.add('Invalid JSON in $path: $error');
      return null;
    }
  }

  final bible = readJson('assets/bible.json');
  final deutero = readJson('assets/deutero.json');
  final bibleCount = (bible?['books'] as List?)?.length;
  final deuteroCount = (deutero?['books'] as List?)?.length;
  if (bibleCount != 66) {
    failures.add('assets/bible.json must contain 66 books; found ${bibleCount ?? 'unavailable'}.');
  }
  if (deuteroCount != 7) {
    failures.add('assets/deutero.json must contain 7 books; found ${deuteroCount ?? 'unavailable'}.');
  }

  for (final path in [
    'assets/mark_commentary.json',
    'assets/timings.json',
    'assets/fonts/Cairo-400.ttf',
    'assets/fonts/Cairo-500.ttf',
    'assets/fonts/Cairo-600.ttf',
    'assets/fonts/Cairo-700.ttf',
    'assets/fonts/Cairo-800.ttf',
  ]) {
    if (!File(path).existsSync()) failures.add('Missing: $path');
  }

  void verifyManifest(String path, {required bool checkVideo}) {
    final file = File(path);
    if (!file.existsSync()) {
      failures.add('Missing manifest: $path');
      return;
    }
    try {
      final entries = jsonDecode(file.readAsStringSync()) as List<dynamic>;
      for (final item in entries.cast<Map<String, dynamic>>()) {
        for (final key in checkVideo ? ['asset', 'video'] : ['asset']) {
          final value = item[key];
          if (value is String && !File(value).existsSync()) {
            failures.add('Missing media referenced by $path: $value');
          }
        }
      }
      if (checkVideo) {
        final videos = entries.where((e) => e is Map && e['video'] is String).length;
        if (videos != 3) failures.add('$path must reference 3 videos; found $videos.');
      } else if (entries.length != 13) {
        failures.add('$path must contain 13 ambient entries; found ${entries.length}.');
      }
    } catch (error) {
      failures.add('Invalid manifest $path: $error');
    }
  }

  verifyManifest('assets/bg/manifest.json', checkVideo: true);
  verifyManifest('assets/ambient/manifest.json', checkVideo: false);

  final audioDir = Directory('assets/audio');
  if (!audioDir.existsSync() ||
      !audioDir.listSync().any((entry) => entry is File)) {
    failures.add('No local reader recordings found under assets/audio/.');
  }

  if (failures.isEmpty) {
    stdout.writeln('PASS: local v0.9 inputs are present and structurally valid.');
    return;
  }
  stderr.writeln('LOCAL INPUT VALIDATION FAILED:');
  for (final failure in failures) {
    stderr.writeln('- $failure');
  }
  exitCode = 1;
}
