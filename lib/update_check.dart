import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'newui/v3/version.g.dart' show kAppVersion;

/// تغذية التحديث الداخلي (ماركو ٢٥/١٢): ملف JSON صغير على Cloudflare Pages
/// في مشروع لوحده ومسار غير متوقع، مش في الجذر ومش باسم واضح، عشان مايتلاقاش
/// بالصدفة قبل إذن القس. المسار ثابت في الكود، فتغييره يحتاج بناء جديد.
const String kUpdateFeedUrl =
    'https://engilify-app.pages.dev/u/9f3c1b7e2a/version.json';

/// قناة التثبيت: رقم النسخة المثبّتة من أندرويد نفسه، وفتح مثبّت النظام.
const MethodChannel _ch = MethodChannel('engilify/install');

/// النسخة المثبّتة على الجهاز فعلاً، مش رقم مكتوب في الكود.
class InstalledApp {
  const InstalledApp({this.version = '', this.build = 0});
  final String version;
  final int build;

  String get label => build > 0 ? '$version ($build)' : version;
}

/// اللي مكتوب في ملف التغذية.
class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.build,
    required this.url,
    required this.notes,
  });
  final String version;
  final int build;
  final String url;
  final String notes;
}

/// رقم النسخة من نظام التشغيل. لو القناة مش موجودة (مثلاً في تست أو رندر)
/// بنرجع لرقم الملف المولّد من pubspec.
Future<InstalledApp> installedApp() async {
  try {
    final m = await _ch.invokeMapMethod<String, Object?>('installed');
    if (m != null) {
      final v = (m['version'] ?? '').toString().trim();
      if (v.isNotEmpty) {
        return InstalledApp(
            version: v, build: (m['build'] as num?)?.toInt() ?? 0);
      }
    }
  } catch (_) {
    // القناة مش موجودة: نكمل بالرقم المكتوب في الكود.
  }
  return const InstalledApp(version: kAppVersion);
}

/// بيقرأ ملف التغذية. بيرجع null لو الملف مش موجود أو مش مفهوم.
Future<UpdateInfo?> fetchUpdateInfo() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  try {
    final req = await client.getUrl(Uri.parse(kUpdateFeedUrl));
    req.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
    final res = await req.close().timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return null;
    final body = await res.transform(utf8.decoder).join();
    final m = jsonDecode(body);
    if (m is! Map) return null;
    final v = '${m['v'] ?? ''}'.trim();
    final url = '${m['url'] ?? ''}'.trim();
    if (v.isEmpty || url.isEmpty) return null;
    return UpdateInfo(
      version: v,
      build: int.tryParse('${m['b'] ?? ''}') ?? 0,
      url: url,
      notes: '${m['notes'] ?? ''}'.trim(),
    );
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}

/// مقارنة نسختين "x.y.z" رقم برقم.
bool versionNewer(String a, String b) {
  final pa = a.split(RegExp(r'[.\-+ ]'));
  final pb = b.split(RegExp(r'[.\-+ ]'));
  final n = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < n; i++) {
    final x = i < pa.length ? _num(pa[i]) : 0;
    final y = i < pb.length ? _num(pb[i]) : 0;
    if (x != y) return x > y;
  }
  return false;
}

int _num(String s) =>
    int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

/// هل اللي في التغذية أحدث من المثبّت؟ رقم البناء هو الحكم لو الاتنين معروفين،
/// وإلا بنقارن الإصدار.
bool isNewer(UpdateInfo feed, InstalledApp cur) {
  if (feed.build > 0 && cur.build > 0 && feed.build != cur.build) {
    return feed.build > cur.build;
  }
  return versionNewer(feed.version, cur.version);
}

/// بينزّل الـAPK في كاش التطبيق وبيبلّغ بالنسبة ٠..١ (null لو الحجم مش معروف).
Future<File?> downloadApk(
    String url, void Function(double? progress) onProgress) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  File? out;
  try {
    final dir = Directory('${(await getTemporaryDirectory()).path}/update');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    out = File('${dir.path}/engilify-update.apk');
    if (out.existsSync()) out.deleteSync();
    final req = await client.getUrl(Uri.parse(url));
    final res = await req.close().timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) return null;
    final total = res.contentLength;
    final sink = out.openWrite();
    var got = 0;
    try {
      await for (final chunk in res) {
        sink.add(chunk);
        got += chunk.length;
        onProgress(total > 0 ? (got / total).clamp(0.0, 1.0) : null);
      }
    } finally {
      await sink.close();
    }
    if (total > 0 && got < total) return null;
    return out;
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}

/// بيفتح مثبّت أندرويد على الملف. بيرجع:
/// started (المثبّت اتفتح) / permission (محتاج إذن مصادر غير معروفة) /
/// missing (الملف مش موجود) / failed.
Future<String> installApk(File f) async {
  try {
    final r = await _ch.invokeMethod<String>('install', {'path': f.path});
    return r ?? 'failed';
  } catch (_) {
    return 'failed';
  }
}
