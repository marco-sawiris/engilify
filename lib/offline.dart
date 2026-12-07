import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// تحميل الصوت المستضاف (Cloudflare Pages) للاستماع أوفلاين.
/// ONAV بث فقط ومش مسموح تحميله، فأي رابط مش على Pages الخاص بينا بيترفض.
class OfflineStore {
  OfflineStore._();
  static const _host = '.pages.dev';
  static final Map<String, ValueNotifier<double?>> _progress = {};

  static bool allowed(String url) {
    final u = Uri.tryParse(url);
    return u != null && u.scheme == 'https' && u.host.startsWith('engilify-') && u.host.endsWith(_host);
  }

  static String _name(String url) {
    final u = Uri.parse(url);
    final proj = u.host.replaceFirst('engilify-', '').replaceFirst(_host, '');
    return '$proj-${u.pathSegments.join('-')}';
  }

  static Future<File> _file(String url) async {
    final d = await getApplicationSupportDirectory();
    final dir = Directory('${d.path}/offline_audio');
    if (!await dir.exists()) await dir.create(recursive: true);
    return File('${dir.path}/${_name(url)}');
  }

  /// الملف المحلي لو اتحمّل بالكامل، وإلا null.
  static Future<File?> existing(String url) async {
    if (!allowed(url)) return null;
    try {
      final f = await _file(url);
      return await f.exists() ? f : null;
    } catch (_) {
      return null;
    }
  }

  /// نسبة التحميل الجارية (0..1) أو null لو مفيش تحميل.
  static ValueNotifier<double?> progressOf(String url) =>
      _progress.putIfAbsent(url, () => ValueNotifier<double?>(null));

  static final Map<String, ValueNotifier<int?>> _total = {};

  /// حجم الملف بالبايت (من السيرفر وقت التنزيل، أو من الملف المتخزّن).
  static ValueNotifier<int?> totalOf(String url) =>
      _total.putIfAbsent(url, () => ValueNotifier<int?>(null));

  /// حجم الملف من السيرفر من غير تنزيل (عشان زرار «نزّل 13 ميجا»).
  static Future<void> probeSize(String url) async {
    if (!allowed(url) || totalOf(url).value != null) return;
    final client = HttpClient();
    try {
      final req = await client.headUrl(Uri.parse(url));
      final res = await req.close();
      if (res.statusCode == 200 && res.contentLength > 0) {
        totalOf(url).value = res.contentLength;
      }
      await res.drain<void>();
    } catch (_) {
      // من غير حجم معروف الشاشة بتكتب «نزّل الساعة» وخلاص.
    } finally {
      client.close();
    }
  }

  static Future<bool> download(String url) async {
    if (!allowed(url)) return false;
    final p = progressOf(url);
    if (p.value != null) return false;
    final f = await _file(url);
    final tmp = File('${f.path}.part');
    final client = HttpClient();
    try {
      p.value = 0;
      final req = await client.getUrl(Uri.parse(url));
      final res = await req.close();
      if (res.statusCode != 200) return false;
      final total = res.contentLength;
      if (total > 0) totalOf(url).value = total;
      var got = 0;
      final sink = tmp.openWrite();
      await for (final chunk in res) {
        sink.add(chunk);
        got += chunk.length;
        if (total > 0) p.value = got / total;
      }
      await sink.close();
      if (total > 0 && got != total) {
        await tmp.delete();
        return false;
      }
      await tmp.rename(f.path);
      return true;
    } catch (_) {
      if (await tmp.exists()) await tmp.delete();
      return false;
    } finally {
      client.close();
      p.value = null;
    }
  }

  static Future<void> delete(String url) async {
    final f = await existing(url);
    if (f != null) await f.delete();
  }
}
