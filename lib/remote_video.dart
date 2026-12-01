import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// فيديوهات الخلفية اللي بتتنزل وقت الطلب من الريبو (مش جوه الـ APK).
/// بعد التنزيل بتتحفظ على الجهاز وتشتغل بدون إنترنت.
class RemoteVideo {
  static const base = 'https://raw.githubusercontent.com/marco-sawiris/engilify/main/videos/';
  static const prefix = 'remote:';

  static bool isRemote(String? v) => v != null && v.startsWith(prefix);
  static String nameOf(String v) => v.substring(prefix.length);

  static Directory? _dir;
  static final Set<String> _have = {};

  /// بيتغير مع كل تقدم أو انتهاء تنزيل.
  static final ValueNotifier<int> tick = ValueNotifier(0);
  static final Map<String, double> progress = {};

  static Future<Directory> _folder() async {
    final d = _dir;
    if (d != null) return d;
    final root = await getApplicationSupportDirectory();
    final dir = Directory('${root.path}/bgvideos');
    if (!await dir.exists()) await dir.create(recursive: true);
    return _dir = dir;
  }

  static Future<void> refresh() async {
    try {
      final dir = await _folder();
      _have
        ..clear()
        ..addAll(dir
            .listSync()
            .whereType<File>()
            .map((f) => f.uri.pathSegments.last)
            .where((n) => n.endsWith('.mp4')));
      tick.value++;
    } catch (_) {}
  }

  static bool has(String name) => _have.contains(name);
  static bool downloading(String name) => progress.containsKey(name);

  static Future<String?> path(String name) async {
    if (!has(name)) return null;
    return '${(await _folder()).path}/$name';
  }

  /// لأغراض الاختبار والـ render فقط.
  @visibleForTesting
  static void debugSet({Set<String> have = const {}, Map<String, double> loading = const {}}) {
    _have
      ..clear()
      ..addAll(have);
    progress
      ..clear()
      ..addAll(loading);
    tick.value++;
  }

  /// بيرجع true لو الملف بقى موجود على الجهاز.
  static Future<bool> download(String name) async {
    if (has(name)) return true;
    if (downloading(name)) return false;
    progress[name] = 0;
    tick.value++;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    File? part;
    try {
      final dir = await _folder();
      part = File('${dir.path}/$name.part');
      final req = await client.getUrl(Uri.parse('$base$name'));
      final res = await req.close();
      if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}');
      final total = res.contentLength;
      var got = 0;
      final sink = part.openWrite();
      await for (final chunk in res) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) {
          progress[name] = got / total;
          tick.value++;
        }
      }
      await sink.close();
      await part.rename('${dir.path}/$name');
      _have.add(name);
      return true;
    } catch (e) {
      debugPrint('video download failed ($name): $e');
      try {
        if (part != null && await part.exists()) await part.delete();
      } catch (_) {}
      return false;
    } finally {
      client.close(force: true);
      progress.remove(name);
      tick.value++;
    }
  }
}
