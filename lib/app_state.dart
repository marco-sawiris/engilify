import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerPhase;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bible.dart';
import 'offline.dart';

/// عيلة خط للنص الكتابي. زوّد عيلة جديدة بسطر واحد هنا + ملفاتها في
/// pubspec، والشيت والقارئ وكل نص كتابي في التطبيق هيشوفوها لوحدهم.
class ScriptureFont {
  final String id;
  final String family;

  /// درجات الوزن اللي الشيت بيعرضها، من الأخف للأتقل: الوزن الحقيقي اللي
  /// ملفه موجود في assets + اسمه. مفيش وزن مصطنع ومفيش وزن ملفه مش موجود.
  final List<(int, String)> grades;
  const ScriptureFont(this.id, this.family, this.grades);

  int get gradeCount => grades.length;
  (int, String) gradeAt(int i) => grades[i.clamp(0, gradeCount - 1)];
  List<int> get weights => [for (final g in grades) g.$1];
}

/// الترتيب هو ترتيب الشرائح في شيت الخط: الأول Cairo، التاني Amiri،
/// التالت Almarai (قرار ماركو). الليبلات موضعية: النمط الأول/الثاني/…،
/// فإضافة عيلة رابعة بتاخد «النمط الرابع» لوحدها.
/// خطوط النص الكتابي. الأميري أول واحد وهو الافتراضي في كل شاشات
/// القراءة (ماركو، ١٣ ديسمبر: «الأقرب لشكل الكتاب المقدس»)، والباقي اختيارات.
const List<ScriptureFont> _scriptureFonts = [
  ScriptureFont('amiri', 'Amiri', [(400, 'عادي'), (700, 'عريض')]),
  ScriptureFont('cairo', 'Cairo', [
    (400, 'عادي'),
    (500, 'متوسط'),
    (700, 'عريض'),
    (800, 'عريض جدًا'),
  ]),
  ScriptureFont('almarai', 'Almarai', [
    (400, 'عادي'),
    (700, 'عريض'),
    (800, 'عريض جدًا'),
  ]),
  ScriptureFont('alexandria', 'Alexandria', [
    (300, 'خفيف'),
    (400, 'عادي'),
    (500, 'متوسط'),
    (800, 'عريض جدًا'),
  ]),
  ScriptureFont('readex', 'ReadexPro', [
    (200, 'خفيف'),
    (400, 'عادي'),
    (500, 'متوسط'),
    (700, 'عريض جدًا'),
  ]),
  ScriptureFont('naskh', 'Naskh', [(400, 'عادي'), (700, 'عريض')]),
];

// Marco Sawiris Design System — القيم من صفحة الـ HTML الأصلية
const Color primary = Color(0xFF267AFF);
const Color cyan = Color(0xFF20C7E8);
const Color royal = Color(0xFF123FCE);

/// اللبني: لون النص والأيقونات على الخلفية الداكنة (زي مار جرجس، بدل الأبيض)
const Color lbni = Color(0xFFFFFFFF);
const Color violet = Color(0xFF6548F5);
const Color indigo = Color(0xFF3020A0);
const Color navy = Color(0xFF071B3B);
const Color midnight = Color(0xFF030711);
const Color glassEdge = Color(0x66FFFFFF);
const Color glassTint = Color(0xFF153C72);

// Shared UI geometry: keep interactive controls consistent across screens.
const double appButtonHeight = 48;
const double appControlRadius = 16;
const double appScreenGutter = 18;
const double appContentGap = 12;

const Color gold = primary; // الأكسنت الأساسي
const Color indigoDeep = midnight; // خلفية
const Color indigoMid = navy;
const Color deepNavy = midnight;

// زجاج النظام: تعبئة + حدود + ظل
Color get glassFill => const Color(0xFF071B3B).withValues(alpha: 0.62);
Color get glassFill2 => const Color(0xFF071B3B).withValues(alpha: 0.82);
Color get glassBorder => cyan.withValues(alpha: 0.20);
Color get glassBorderHi => cyan.withValues(alpha: 0.42);
Color get glassInset => cyan.withValues(alpha: 0.30);

class BgTheme {
  final String id;
  final String label;
  final String? asset;
  final String? video;
  final Color? color;

  /// اللون التاني لو الخلفية تدرج لوني (ماركو ٢١/١٢). null = لون سادة.
  final Color? color2;

  /// «النعّم»: التدرج الناعم بتاع جمناي (ماركو ٢١/١٢).
  final bool soft;
  final bool light;
  final bool warm;
  final double scrim;
  final String credit;
  final String ambient;
  final int size;

  /// مجموعة الخلفية في شبكة الاختيار: sky/sea/rain/nature/night/places.
  final String group;

  /// معاينة قصيرة صامتة (٣ ثواني، ٢٤٠×٢٤٠) تتكرر جوه المربع في شبكة الاختيار.
  final String? preview;

  const BgTheme({
    required this.id,
    required this.label,
    this.asset,
    this.video,
    this.color,
    this.color2,
    this.soft = false,
    this.light = false,
    this.warm = false,
    this.scrim = 1,
    this.credit = '',
    this.ambient = 'none',
    this.size = 0,
    this.group = '',
    this.preview,
  });

  static BgTheme fromJson(Map<String, dynamic> m) {
    final c = m['color'] as String?;
    final c2 = m['color2'] as String?;
    return BgTheme(
      id: m['id'] as String,
      label: m['label'] as String,
      asset: m['asset'] as String?,
      video: m['video'] as String?,
      color: c == null
          ? null
          : Color(int.parse(c.replaceFirst('0x', ''), radix: 16)),
      color2: c2 == null
          ? null
          : Color(int.parse(c2.replaceFirst('0x', ''), radix: 16)),
      soft: (m['soft'] as bool?) ?? false,
      light: (m['light'] as bool?) ?? false,
      warm: (m['warm'] as bool?) ?? false,
      scrim: ((m['scrim'] as num?) ?? 1).toDouble(),
      credit: (m['credit'] as String?) ?? '',
      ambient: (m['ambient'] as String?) ?? 'none',
      size: (m['size'] as num?)?.toInt() ?? 0,
      group: (m['group'] as String?) ?? '',
      preview: m['preview'] as String?,
    );
  }
}

class Ambient {
  final String id;
  final String label;
  final String asset;

  /// نسخة 8D (ستيريو بدوران مكاني) — بتشتغل لما «طريقة الصوت» = 8D.
  /// فاضية = مفيش نسخة، فبيرجع للف الأصلية + لف الميزان وقت التشغيل.
  final String asset8d;
  final String credit;

  /// فيديوهات الصوت ده: روابط مستضافة (Cloudflare Pages)، اتنين لكل صوت.
  final List<String> videos;
  const Ambient({
    required this.id,
    required this.label,
    required this.asset,
    required this.credit,
    this.asset8d = '',
    this.videos = const [],
  });

  static Ambient fromJson(Map<String, dynamic> m) => Ambient(
    id: m['id'] as String,
    label: m['label'] as String,
    asset: m['asset'] as String,
    credit: (m['credit'] as String?) ?? '',
    asset8d: (m['asset8d'] as String?) ?? '',
    videos: ((m['videos'] as List?) ?? const []).map((e) => '$e').toList(),
  );
}

class AppState {
  static late SharedPreferences prefs;

  /// الخلفية الافتراضية لكل الشاشات: فيديو الوهج الأزرق (من مارك).
  // خلفية صورة ورا كل الشاشات عشان الزجاج يبان (ماركو ١٩/١٢: «كله بلور»).
  static const String defaultBg = 'ph-sanctuary2';

  /// صورة ثابتة بديلة: لو الخلفية المختارة فيديو والفيديو ما اشتغلش على
  /// الجهاز، الشاشة تعرض الصورة دي بدل ما تبقى سودة (ماركو ٢٠/١٢).
  static const String fallbackBgPhoto = 'assets/bg/ph-sanctuary2.jpg';
  static final bgId = ValueNotifier<String>(defaultBg);
  static final ambientId = ValueNotifier<String>('none');
  static final ambientVolume = ValueNotifier<double>(0.35);
  /// الصوت بيلف حوالين الودن (8D) ولا ثابت في النص.
  static final ambient8d = ValueNotifier<bool>(false);
  /// تظليل النص مع الصوت: 0 = مقفول، 1 = سطر-سطر، 2 = كلمة-كلمة.
  /// الافتراضي كلمة-كلمة (ماركو ٢٢/١٢)، والاختيار لسه في شيت الخيارات.
  static final syncHighlight = ValueNotifier<int>(2);

  /// شكل التظليل (ماركو ٢٥/١٢): true = «كل ما اتقرأ» — الكلمات اللي عدّت
  /// تفضل متلوّنة بلون أهدى والكلمة الحالية قوية. false = الكلمة الحالية بس.
  /// الافتراضي «كل ما اتقرأ»، وبيطبق على البايبل والأجبية.
  static final syncTrail = ValueNotifier<bool>(true);

  /// شكل تحديد الكلمة الحالية: 0 = إضاءة ناعمة (وهج)، 1 = مستطيل شفاف
  /// متحرك بكيرف. اختيار المستخدم ومحفوظ (ماركو ٢٥/١٢).
  static final syncStyle = ValueNotifier<int>(0);

  static void setSyncStyle(int v) {
    syncStyle.value = v;
    prefs.setInt('sync_style', v);
  }

  /// لون الآية اللي بتتقرأ دلوقتي (التظليل مع الصوت) — اختيار مستقل عن
  /// لون النص، والافتراضي لبني. null = بدون تظليل (ماركو ٢٢/١٢).
  static final ValueNotifier<int?> syncColor = ValueNotifier<int?>(0xFF20C7E8);

  /// آخر لون تظليل اتختار — بيرجع لما سويتش التظليل يتفتح تاني (ماركو ٢٤/١٢).
  static int lastSyncColor = 0xFF2B3037;

  static void setSyncColor(int? v) {
    if (v != null) lastSyncColor = v;
    syncColor.value = v;
    prefs.setInt('sync_color', v ?? -1);
  }

  /// سويتش التظليل: مقفول = مفيش تظليل، مفتوح = آخر لون اتختار.
  static void setShadingOn(bool on) =>
      setSyncColor(on ? lastSyncColor : null);

  /// الصوت التاني اللي بيشتغل مع الأول، ولكل واحد مستوى (ماركو ٢٢/١٢).
  static final ambientSecond = ValueNotifier<String>('none');
  static final ambientVolume2 = ValueNotifier<double>(0.35);
  static final fontScale = ValueNotifier<double>(1.0);

  /// تشكيل النص العربي: true = بتشكيل، false = من غير تشكيل.
  static final tashkeel = ValueNotifier<bool>(true);
  /// طريقة عرض القارئ: 0 = نص كامل، 1 = تركيز، 2 = فقرة.
  static final displayMode = ValueNotifier<int>(0);
  static final focusMode = ValueNotifier<bool>(false);

  /// القارئ المختار لصوت الكتاب المقدس (اسم القارئ زي ما هو في tracks).
  /// فاضي = أول صوت متاح للإصحاح.
  static final bibleVoice = ValueNotifier<String>('');

  /// عرض فقرة فقرة: فقرة واحدة في المرة.
  static final paraMode = ValueNotifier<bool>(false);

  /// تغميق الخلفية: 0 بدون، 1 خفيف، 2 متوسط، 3 قوي. اللون: 0 أسود، 1 كحلي
  static final bgDim = ValueNotifier<int>(0);
  static final bgTint = ValueNotifier<int>(0);
  static const dimAlpha = [0.0, 0.15, 0.30, 0.50];

  /// درجة وزن خط الآيات: رقم الدرجة في عيلة الخط المختارة (شوف
  /// [ScriptureFont.grades]). الافتراضي 0 = أخف درجة حقيقية في العيلة.
  static final fontWeightStep = ValueNotifier<int>(0);

  /// خط نص الآيات: amiri (الافتراضي، قرار ماركو)، cairo، almarai.
  /// واجهة التطبيق تفضل Cairo دايماً — التغيير على نص الآيات بس.
  static final fontFamily = ValueNotifier<String>('amiri');

  /// كل عائلات خط النص المتاحة، بترتيب شرائح شيت الخط.
  static const List<ScriptureFont> scriptureFonts = _scriptureFonts;

  /// أسماء أنماط خط النص («النمط الأول، الثاني…»). بتتولّد من العدد الحقيقي
  /// للخطوط المسجلة، عشان أي نمط جديد يطلع باسمه بدل ما يتكرر آخر اسم
  /// (ماركو ٢١/١٢: النمط السادس كان بيتعرض باسم «النمط الخامس»).
  static const List<String> fontStyleOrdinals = [
    'الأول',
    'الثاني',
    'الثالث',
    'الرابع',
    'الخامس',
    'السادس',
    'السابع',
    'الثامن',
    'التاسع',
    'العاشر',
  ];

  static String fontStyleLabel(int i) =>
      'النمط ${fontStyleOrdinals[i.clamp(0, fontStyleOrdinals.length - 1)]}';

  /// عيلة خط للنص الكتابي: المعرّف اللي بيتحفظ، اسم العيلة في pubspec،
  /// والأوزان الحقيقية اللي ملفاتها موجودة في assets/fonts.
  /// مفيش وزن هنا معناها إن الملف مش موجود، ومابنخترعش وزن بداله.
  static ScriptureFont scriptureFontById(String id) => scriptureFonts
      .firstWhere((f) => f.id == id, orElse: () => scriptureFonts[1]);

  static ScriptureFont get scriptureFont => scriptureFontById(fontFamily.value);

  static String get verseFontFamily => scriptureFont.family;

  /// وزن الدرجة المختارة: الوزن الحقيقي بس، مفيش تقريب ولا وزن مصطنع.
  static FontWeight weightForStep(int step, {ScriptureFont? font}) {
    final w = (font ?? scriptureFont).gradeAt(step).$1;
    return FontWeight.values[(w ~/ 100) - 1];
  }

  /// اسم الدرجة اللي بتتكتب في الشيت.
  static String gradeLabel(int step, {ScriptureFont? font}) =>
      (font ?? scriptureFont).gradeAt(step).$2;

  /// الوزن المختار من شيت الخط الجديد: ٣٠٠/٤٠٠/٧٠٠/٨٠٠. null = الدرجات القديمة.
  static final verseWeightValue = ValueNotifier<int?>(null);

  /// لون نص القراية (ماركو ١٨/١٢): null = لون الثيم الافتراضي.
  static final verseColor = ValueNotifier<int?>(null);

  /// ألوان النص الفاتحة (الخلفيات الغامقة) — الخمسة اللي ماركو اعتمدها.
  /// ألوان النص على الخلفيات الغامقة — سبعة بترتيب ماركو (٢٢/١٢):
  /// كحلي، أغمق، لبني، أزرق فاتح، ذهبي، بيج، أبيض.
  /// الترتيب من الفاتح للغامق (ماركو ٢٢/١٢: «رتب الألوان حسب درجتهم وخلي
  /// الألوان تبدأ من الفاتح إلى الغامق»).
  /// بالِت النص/التظليل: ٩ ألوان، من الغامق للفاتح، ونفس الترتيب في الصفين
  /// وفي الثيمين (ماركو ٢٤/١٢: «الصفين بنفس العدد ونفس الترتيب»، و«ضيف
  /// الرمادي الغامق والفاتح والأبيض في الاتنين»).
  static const List<(String, int)> inkPalette = [
    ('كحلي', 0xFF071B3B),
    ('بني', 0xFF3B2A17),
    ('زيتي', 0xFF243521),
    ('عنابي', 0xFF3E1E28),
    ('رمادي غامق', 0xFF2B3037),
    ('أسود', 0xFF000000),
    ('رمادي فاتح', 0xFF9AA3AE),
    ('بيج', 0xFFE8D3A9),
    ('ذهبي', 0xFFD9B25F),
    ('أبيض', 0xFFFFFFFF),
  ];

  /// في الثيم الفاتح الألوان الفاتحة (الأبيض والرمادي الفاتح) مقفولة في صف
  /// «لون النص» — مش ينفع تختارها. في التظليل متاحة عادي (ماركو ٢٤/١٢).
  /// في الغامق كله متاح (ماركو ٢٤/١٢) — مفيش أي لون مقفول.
  static bool inkDisabledAsText(int argb) =>
      bgIsLight && (argb == 0xFFFFFFFF || argb == 0xFF9AA3AE);

  /// الخلفية الحالية فاتحة؟
  static bool get bgIsLight => bgById(bgId.value).light;

  /// ألوان النص/التظليل المتاحة — نفس التسعة في الثيمين.
  static List<(String, int)> get verseInks => inkPalette;

  /// لون النص الحالي مش مقروء على الخلفية الجديدة؟ يتبدّل لأول لون مقروء
  /// (ماركو ٢١/١٢: «يبدّله أوتوماتيك بدل ما يسيب نص غير مقروء»).
  static void ensureReadableInk() {
    final c = verseColor.value;
    if (c == null) return;
    if (verseInks.any((e) => e.$2 == c)) return;
    setVerseColor(verseInks.first.$2);
  }

  static void setVerseColor(int? argb) {
    verseColor.value = argb;
    if (argb == null) {
      prefs.remove('verse_color');
    } else {
      prefs.setInt('verse_color', argb);
    }
  }

  static void setVerseWeight(int w) {
    verseWeightValue.value = w;
    prefs.setInt('verse_weight', w);
  }

  static FontWeight get verseWeight {
    final w = verseWeightValue.value;
    if (w != null) return FontWeight.values[((w ~/ 100) - 1).clamp(0, 8)];
    return weightForStep(fontWeightStep.value);
  }

  /// شكل قائمة الأسفار: 'list' (الحالي) أو 'grid' (شبكة اختصار واسم).
  /// طريقة القفز بين أجزاء الصلاة: 'fab' (زر عايم بقايمة) أو 'chips' (شريط أجزاء ثابت فوق).
  static final partNav = ValueNotifier<String>('fab');
  static final booksLayout = ValueNotifier<String>('squares');

  /// النقل التلقائي بين الحكايات: الافتراضي وقوف عند آخر حكاية
  /// (ماركو ٢٦/١٢). لو اتفتح، لما الحكاية تخلص يدخل على اللي بعدها
  /// ويكمّل تشغيل.
  static final heroAutoNext = ValueNotifier<bool>(false);

  static void setHeroAutoNext(bool v) {
    heroAutoNext.value = v;
    prefs.setBool('hero_auto_next', v);
  }

  /// طريقة عرض السواعي في شاشة الأجبية — نفس أزرار الكتاب المقدس
  /// (ماركو ٢٤/١٢): 'compact' / 'list' / 'squares' / 'grid'.
  static final agpeyaLayout = ValueNotifier<String>('compact');

  /// شكل اسم السفر على كروت الكتاب المقدس: 'full' الاسم الكامل
  /// («سفر صموئيل الأول»)، 'short' الاسم المختصر («صموئيل الأول»).
  static final bookNameStyle = ValueNotifier<String>('full');

  /// عرض إصحاحات السفر: قائمة أو شبكة دواير. الاختيار بيتحفظ.
  static final chapterLayout = ValueNotifier<String>('list');

  static List<BgTheme> backgrounds = const [];
  static List<Ambient> ambients = const [];
  static Map<String, List<int>> timings = {};

  /// مدة كل إصحاح صوت مستضاف بالثواني (assets/durations.json).
  /// السيرفر (Cloudflare Pages) مابيدعمش Range، فالمشغّل بيرجّع مدة = ٠
  /// للصوت المستضاف، والجدول ده بديل محلي بدون أي تنزيل.
  static Map<String, int> durations = {};

  /// مدة تراك بالثواني من الجدول المحلي، أو ٠ لو مش موجود.
  static int durationFor(String trackId) => durations[trackId] ?? 0;

  /// المدة اللي بنحسب بيها بالمللي ثانية: مدة المشغّل لو معروفة،
  /// وإلا المدة المحلية من الجدول (الصوت المستضاف: السيرفر مابيدعمش Range).
  static int effectiveMs(int playerMs, String? trackId) {
    if (playerMs > 0) return playerMs;
    final s = trackId == null ? 0 : durationFor(trackId);
    return s > 0 ? s * 1000 : 0;
  }

  static List<String> bookmarks = [];
  // آخر موضع قراءة منفصل لكل ترجمة (٢٥/١٢).
  static String _lastBookVd = '';
  static int _lastChapterVd = 1;
  static String _lastBookOnav = '';
  static int _lastChapterOnav = 1;

  static String get lastBook =>
      Bible.translation == kTransOnav ? _lastBookOnav : _lastBookVd;
  static set lastBook(String v) {
    if (Bible.translation == kTransOnav) {
      _lastBookOnav = v;
    } else {
      _lastBookVd = v;
    }
  }

  static int get lastChapter =>
      Bible.translation == kTransOnav ? _lastChapterOnav : _lastChapterVd;
  static set lastChapter(int v) {
    if (Bible.translation == kTransOnav) {
      _lastChapterOnav = v;
    } else {
      _lastChapterVd = v;
    }
  }

  /// الترجمات اللي المستخدم شاف رسالة التبديل بتاعتها (مرة واحدة لكل ترجمة).
  static final Set<String> _noticeSeen = <String>{};
  static bool noticeSeen(String t) => _noticeSeen.contains(t);
  static void markNoticeSeen(String t) {
    if (_noticeSeen.add(t)) prefs.setStringList('translation_notice', _noticeSeen.toList());
  }

  /// عدّاد بيتحرّك كل مرة آخر موضع قراءة يتغيّر. أي شاشة بتعرض «تابع
  /// القراءة» بتسمع عليه، عشان الكارت مايفضلش على سفر قديم بعد ما الموضع
  /// يتغيّر من شاشة تانية (باج ماركو ٢٢/١٢: كارت مكتوب عليه مرقس وبيفتح يونان).
  static final ValueNotifier<int> positionTick = ValueNotifier<int>(0);

  /// إصحاحات اتفتحت واتقرأت: "bookIndex:chapter".
  static Set<String> readChapters = {};

  /// أيام خلصت في خطط القراءة: "planId:day".
  static Set<String> planDone = {};

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    bgId.value =
        prefs.getString('bg_v3') ??
        defaultBg; // مفتاح جديد: الخلفية القديمة المحفوظة (سحاب) ما تغلبش الفيديو
    ambientId.value = prefs.getString('ambient') ?? 'none';
    ambientVolume.value = prefs.getDouble('ambientVolume') ?? 0.35;
    ambient8d.value = prefs.getBool('ambient8d') ?? false;
    syncHighlight.value = prefs.getInt('sync_hl') ?? 2;
  syncTrail.value = prefs.getBool('sync_trail') ?? true;
    syncStyle.value = prefs.getInt('sync_style') ?? 0;
    final sc = prefs.getInt('sync_color');
    syncColor.value = sc == null ? 0xFF20C7E8 : (sc == -1 ? null : sc);
    ambientSecond.value = prefs.getString('ambient2') ?? 'none';
    ambientVolume2.value = prefs.getDouble('ambientVolume2') ?? 0.35;
    fontScale.value = prefs.getDouble('fontScale') ?? 1.0;
    verseWeightValue.value = prefs.getInt('verse_weight');
    verseColor.value = prefs.getInt('verse_color');
    tashkeel.value = prefs.getBool('tashkeel') ?? true;
    bibleVoice.value = _migrateVoiceName(prefs.getString('bible_voice') ?? '');
    // طريقة العرض: المفتاح الجديد، ولو مش موجود بنشتقها من المفتاحين القديمين.
    final dm = prefs.getInt('display_mode');
    if (dm != null) {
      displayMode.value = dm.clamp(0, 2);
    } else if (prefs.getBool('para_mode') ?? false) {
      displayMode.value = 2;
    } else if (prefs.getBool('focus_mode') ?? false) {
      displayMode.value = 1;
    } else {
      displayMode.value = 0;
    }
    focusMode.value = displayMode.value == 1;
    paraMode.value = displayMode.value == 2;
    bgDim.value = (prefs.getInt('bg_dim') ?? 0).clamp(0, 3);
    bgTint.value = (prefs.getInt('bg_tint') ?? 0).clamp(0, 1);
    fontWeightStep.value = prefs.getInt('font_weight_grade') ?? 0;
    fontFamily.value = prefs.getString('font_family') ?? 'amiri';
    partNav.value = prefs.getString('part_nav') ?? 'fab';
    booksLayout.value = prefs.getString('books_layout') ?? 'squares';
    heroAutoNext.value = prefs.getBool('hero_auto_next') ?? false;
    agpeyaLayout.value = prefs.getString('agpeya_layout') ?? 'compact';
    bookNameStyle.value = prefs.getString('book_name_style') ?? 'full';
    chapterLayout.value = prefs.getString('chapter_layout') ?? 'list';
    bookmarks = prefs.getStringList('bookmarks') ?? [];
    _lastBookVd = prefs.getString('lastBook') ?? '';
    _lastChapterVd = prefs.getInt('lastChapter') ?? 1;
    _lastBookOnav = prefs.getString('lastBook_onav') ?? '';
    _lastChapterOnav = prefs.getInt('lastChapter_onav') ?? 1;
    _noticeSeen
      ..clear()
      ..addAll(prefs.getStringList('translation_notice') ?? const <String>[]);
    _bumpPosition();
    readChapters = (prefs.getStringList('readChapters') ?? []).toSet();
    planDone = (prefs.getStringList('planDone') ?? []).toSet();

    backgrounds = await _loadManifest<BgTheme>(
      'assets/bg/manifest.json',
      BgTheme.fromJson,
    );
    ambients = await _loadManifest<Ambient>(
      'assets/ambient/manifest.json',
      Ambient.fromJson,
    );
    if (backgrounds.isEmpty) {
      backgrounds = const [
        BgTheme(
          id: 'c-navy',
          label: 'كحلي سادة',
          color: deepNavy,
          credit: 'لون سادة',
        ),
      ];
    }
    // فيديوهات الأصوات المحيطة: بتتولد من manifest الأصوات نفسه عشان الروابط تتكتب مرة واحدة.
    backgrounds = [...backgrounds, ..._ambientVideoThemes()];
    try {
      final raw = await rootBundle.loadString('assets/timings.json');
      final map = json.decode(raw) as Map<String, dynamic>;
      timings = map.map((k, v) => MapEntry(k, (v as List).cast<int>()));
    } catch (_) {}
    try {
      final raw = await rootBundle.loadString('assets/durations.json');
      final map = json.decode(raw) as Map<String, dynamic>;
      durations = map.map((k, v) => MapEntry(k, (v as num).toInt()));
    } catch (_) {}
  }

  static Future<List<T>> _loadManifest<T>(
    String path,
    T Function(Map<String, dynamic>) build,
  ) async {
    try {
      final raw = await rootBundle.loadString(path);
      final list = json.decode(raw) as List;
      return list.map((e) => build(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return <T>[];
    }
  }

  /// خلفية التطبيق الثابتة (كل الشاشات ما عدا القراءة). اختيار المستخدم من خيارات القراءة بيأثر على شاشة القراءة بس.
  /// خلفية التطبيق الأساسية: اللي المستخدم اختاره من الإعدادات (bgId)، وإلا
  /// الافتراضي. [baseBgId] تجاوز للرندرات والاختبارات بس (null = اختيار المستخدم).
  /// قبل كده كانت قيمة ثابتة 'v-appglow'، فاختيار الخلفية كان بيتحفظ ومابيتعرضش.
  static String? baseBgId;
  static BgTheme baseBg() => bgById(baseBgId ?? bgId.value);

  /// خلفية ثابتة للطوارئ: أول كادر قبل ما manifest الخلفيات يتحمّل، أو لو
  /// الملف فشل. من غيرها أول build بيرمي «Bad state: No element».
  static const BgTheme _fallbackBg =
      BgTheme(id: 'c-navy', label: 'كحلي سادة', color: deepNavy, credit: 'لون سادة');

  static BgTheme bgById(String id) => backgrounds.isEmpty
      ? _fallbackBg
      : backgrounds.firstWhere(
          (b) => b.id == id,
          orElse: () => backgrounds.first,
        );

  static Ambient? ambientById(String id) {
    if (id == 'none') return null;
    for (final a in ambients) {
      if (a.id == id) return a;
    }
    return null;
  }

  /// آخر خلفية اتختارت في كل وضع (فاتح/غامق)، عشان تبديل الثيم مايضيّعش
  /// اختيار ماركو: فاتح ثم غامق بيرجّعه لصورته مش لكحلي سادة (١٩/١٢).
  static String? lastBgFor(bool light) {
    final v = prefs.getString(light ? 'bg_light' : 'bg_dark');
    if (v == null || v.isEmpty) return null;
    if (bgById(v).light != light) return null;
    return v;
  }

  static void setBg(String id) {
    final prev = bgId.value;
    if (prev.isNotEmpty) {
      prefs.setString(bgById(prev).light ? 'bg_light' : 'bg_dark', prev);
    }
    bgId.value = id;
    prefs.setString('bg_v3', id);
    prefs.setString(bgById(id).light ? 'bg_light' : 'bg_dark', id);
    // لون النص لازم يفضل مقروء على الخلفية الجديدة (ماركو ٢١/١٢).
    ensureReadableInk();
    // الفيديو المستضاف بيتحفظ محليًا بعد الاختيار، فبعد كده بيشتغل من الملف من غير نت.
    final v = bgById(id).video;
    if (v != null && v.startsWith('http')) OfflineStore.download(v);
  }

  /// مجموعة الخلفية في شبكة الاختيار لكل صوت محيط.
  static const Map<String, String> _ambientGroup = {
    // تقسيمة ماركو ٢١/١٢ (خطة شات جي بي تي) — ٨ مجموعات للفيديو.
    'rain': 'storm-rain',
    'rain_after': 'storm-rain',
    'storm': 'storm-rain',
    'thunder': 'storm-rain',
    'fire': 'fire-warm',
    'sea': 'sea-lake',
    'lake': 'sea-lake',
    'stream': 'sea-lake',
    'forest': 'forest-nature',
    'birds': 'forest-nature',
    'crickets': 'forest-nature',
    'wind': 'forest-nature',
    'night': 'night-stars',
    'train': 'travel',
  };

  /// أسماء فيديوهات الخلفية — اختارها شات جي بي تي في مشروع «انجليفي»
  /// (ماركو ٢١/١٢: «مفيش رعد ١ ورعد ٢، أسماء بسيطة وهادية»). المفتاح
  /// «معرّف الصوت-رقم الفيديو». أي مفتاح ناقص بيرجع للاسم القديم بالرقم.
  static const Map<String, String> _ambientVideoLabels = {
    'rain-1': 'مطر ناعم',
    'rain_after-1': 'أثر المطر',
    'storm-1': 'مطر عاصف',
    'storm-2': 'مطر غزير',
    'thunder-1': 'رعد بعيد',
    'thunder-2': 'برق بعيد',
    'lake-1': 'بحيرة ساكنة',
    'lake-2': 'تموجات البحيرة',
    'birds-1': 'زقزقة العصافير',
    'forest-1': 'غابة هادئة',
    'forest-2': 'أعماق الغابة',
    'crickets-1': 'صراصير الليل',
    'crickets-2': 'همس الليل',
    'night-1': 'سكون الليل',
    'night-2': 'ليل ساكن',
    'fire-1': 'نار متقدة',
    'fire-2': 'حطب مشتعل',
    'sea-1': 'أمواج البحر',
    'train-1': 'قطار عابر',
    'train-2': 'رحلة القطار',
  };

  /// خلفية فيديو لكل فيديو من فيديوهات الأصوات المحيطة (اتنين لكل صوت).
  /// الأرقام لاتينية زي باقي التطبيق لأن الهندي بيتقري غلط في القاهرة.
  static List<BgTheme> _ambientVideoThemes() {
    final out = <BgTheme>[];
    for (final a in ambients) {
      for (var i = 0; i < a.videos.length; i++) {
        final n = i + 1;
        out.add(
          BgTheme(
            id: 'av-${a.id}-$n',
            label: _ambientVideoLabels['${a.id}-$n'] ?? '${a.label} $n',
            asset: 'assets/bg/av/${a.id}-$n.jpg',
            video: a.videos[i],
            light: false,
            warm: false,
            scrim: 0.95,
            credit: 'فيديو: Pexels — مستضاف على engilify-ambience',
            ambient: a.id,
            group: _ambientGroup[a.id] ?? 'nature',
          ),
        );
      }
    }
    return out;
  }

  static void setAmbient(String id) {
    ambientId.value = id;
    prefs.setString('ambient', id);
  }

  static void setVolume(double v) {
    ambientVolume.value = v;
    prefs.setDouble('ambientVolume', v);
  }

  static void set8d(bool v) {
    ambient8d.value = v;
    prefs.setBool('ambient8d', v);
  }

  static void setSyncHighlight(int v) {
    syncHighlight.value = v.clamp(0, 2);
    prefs.setInt('sync_hl', syncHighlight.value);
  }

  static void setSyncTrail(bool v) {
    syncTrail.value = v;
    prefs.setBool('sync_trail', v);
  }

  static void setAmbientSecond(String id) {
    ambientSecond.value = id;
    prefs.setString('ambient2', id);
  }

  static void setVolume2(double v) {
    ambientVolume2.value = v;
    prefs.setDouble('ambientVolume2', v);
  }

  static void setPartNav(String v) {
    partNav.value = v;
    prefs.setString('part_nav', v);
  }

  static void setBooksLayout(String v) {
    booksLayout.value = v;
    prefs.setString('books_layout', v);
  }

  static void setAgpeyaLayout(String v) {
    agpeyaLayout.value = v;
    prefs.setString('agpeya_layout', v);
  }

  static void setBookNameStyle(String v) {
    bookNameStyle.value = v;
    prefs.setString('book_name_style', v);
  }

  static void setChapterLayout(String v) {
    chapterLayout.value = v;
    prefs.setString('chapter_layout', v);
  }

  static void setFontWeightStep(int v) {
    final step = v.clamp(0, scriptureFont.gradeCount - 1);
    fontWeightStep.value = step;
    prefs.setInt('font_weight_grade', step);
  }

  static void setBgDim(int v) {
    bgDim.value = v;
    prefs.setInt('bg_dim', v);
  }

  static void setBgTint(int v) {
    bgTint.value = v;
    prefs.setInt('bg_tint', v);
  }

  static void setDisplayMode(int v) {
    final m = v.clamp(0, 2);
    displayMode.value = m;
    // التوافق مع الشاشات القديمة اللي لسه بتقرا المفتاحين.
    focusMode.value = m == 1;
    paraMode.value = m == 2;
    prefs.setInt('display_mode', m);
  }

  static void setFocusMode(bool v) =>
      setDisplayMode(v ? 1 : (paraMode.value ? 2 : 0));

  static void setParaMode(bool v) =>
      setDisplayMode(v ? 2 : (focusMode.value ? 1 : 0));

  static void setBibleVoice(String v) {
    bibleVoice.value = v;
    prefs.setString('bible_voice', v);
  }

  static void setTashkeel(bool v) {
    tashkeel.value = v;
    prefs.setBool('tashkeel', v);
  }

  /// شيل الحركات من النص العربي.
  static String stripTashkeel(String s) => s.replaceAll(
    RegExp(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]'),
    '',
  );

  static void setFontFamily(String v) {
    fontFamily.value = v;
    prefs.setString('font_family', v);
  }

  static void setFontScale(double v) {
    fontScale.value = v;
    prefs.setDouble('fontScale', v);
  }

  static void savePosition(String book, int chapter) {
    final changed = lastBook != book || lastChapter != chapter;
    lastBook = book;
    lastChapter = chapter;
    final onav = Bible.translation == kTransOnav;
    prefs.setString(onav ? 'lastBook_onav' : 'lastBook', book);
    prefs.setInt(onav ? 'lastChapter_onav' : 'lastChapter', chapter);
    if (changed) _bumpPosition();
  }

  /// تنبيه المستمعين بموضع جديد. لو إحنا جوه بناء واجهة بنأجّله لبعد
  /// الفريم، وإلا markNeedsBuild وقت البناء بيفشل.
  static void _bumpPosition() {
    final b = WidgetsBinding.instance;
    if (b.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      b.addPostFrameCallback((_) => positionTick.value++);
    } else {
      positionTick.value++;
    }
  }

  /// الآية المحفوظة صراحة لهذا الأصحاح (أو 0 لو مفيش).
  static int savedVerseFor(String book, int chapter) {
    final k = prefs.getString('lastVerseKey') ?? '';
    final parts = k.split('|');
    if (parts.length != 3 || parts[0] != book || parts[1] != '$chapter')
      return 0;
    return int.tryParse(parts[2]) ?? 0;
  }

  static void saveReading(String book, int chapter, int verse) {
    savePosition(book, chapter);
    prefs.setString('lastVerseKey', '$book|$chapter|$verse');
  }

  /// سجل آخر القراءات: كل إصحاح بيتفتح بيتسجل هنا (الأحدث أولاً، بحد أقصى ٣٠)،
  /// والتقدم بيقرأ لحظيا من الآية المحفوظة — فكل اللي بيتعرض حقيقي.
  static List<String> get recentReads =>
      prefs.getStringList('recentReads') ?? [];

  static void recordChapterOpen(int bookIndex, int chapter) {
    final key = '$bookIndex|$chapter';
    final l = recentReads;
    l.removeWhere((e) => e.startsWith('$key|'));
    l.insert(0, '$key|${DateTime.now().millisecondsSinceEpoch ~/ 60000}');
    if (l.length > 30) l.removeRange(30, l.length);
    prefs.setStringList('recentReads', l);
  }

  static void markRead(int bookIndex, int chapter) {
    final key = '$bookIndex:$chapter';
    if (readChapters.add(key)) {
      prefs.setStringList('readChapters', readChapters.toList());
    }
  }

  static bool isRead(int bookIndex, int chapter) =>
      readChapters.contains('$bookIndex:$chapter');

  static int readCountInBook(int bookIndex) {
    var n = 0;
    for (final k in readChapters) {
      if (k.startsWith('$bookIndex:')) n++;
    }
    return n;
  }

  static bool isPlanDayDone(String planId, int day) =>
      planDone.contains('$planId:$day');

  static void togglePlanDay(String planId, int day) {
    final key = '$planId:$day';
    if (!planDone.add(key)) planDone.remove(key);
    prefs.setStringList('planDone', planDone.toList());
  }

  static bool isBookmarked(String ref) => bookmarks.contains(ref);

  static void toggleBookmark(String ref) {
    if (bookmarks.contains(ref)) {
      bookmarks.remove(ref);
    } else {
      bookmarks.add(ref);
    }
    prefs.setStringList('bookmarks', bookmarks);
  }

  static List<String> searchBookmarks(String query) {
    final q = query.trim();
    if (q.isEmpty) return bookmarks;
    return bookmarks.where((b) => b.contains(q)).toList();
  }
}

/// أسماء القراء اتقصرت (ماركو ٢٣/١٢)، والقارئ المختار محفوظ بالاسم في
/// الإعدادات — بنحوّل الاسم القديم للجديد عند التحميل عشان الاختيار
/// مايتلخبطش بعد التحديث.
String _migrateVoiceName(String v) {
  switch (v) {
    case 'برسوم القمص إسحق':
    case 'برسوم القمص':
      return 'برسوم ق. إسحق';
    case 'د.عادل نصحي':
    case 'عادل نصحي':
      return 'د. عادل نصحي';
    case 'الكتاب المقدس الدرامي':
    case 'الدرامي':
      return 'صوت درامي';
    case 'الترجمة العربية الجديدة':
    case 'الترجمة الجديدة':
      return 'العربية الجديدة';
    // إبراهيم عياد (٢٥/١٢): الاسم الرسمي في التطبيق «المعلم إبراهيم عياد»،
    // وأي اختيار قديم بالاسم المختصر بيتحوّل عليه بدل ما يضيع.
    case 'إبراهيم عياد':
    case 'ابراهيم عياد':
    case 'م. إبراهيم عياد':
      return 'المعلم إبراهيم عياد';
  }
  return v;
}
