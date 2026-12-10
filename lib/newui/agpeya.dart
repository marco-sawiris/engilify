import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app_state.dart';

import '../hosted_audio.dart'
    show agpeyaUrlFor, kAgpeyaCombinedEntries, kAgpeyaTitleToEntry;
import '../widgets.dart' show SectionBackdrop, kAgpeyaSectionBg;
import 'tokens.dart';
import 'widgets.dart';

/// صلاة واحدة في الأجبية. العنوان والوصف جايين من ملف محتوى الأجبية نفسه
/// (`assets/local_content/agpeya_hours.json`) — مفيش نص مكتوب هنا.
class NxAgpeyaPrayer {
  final String id;
  final String title;
  final String time;
  final String description;
  final IconData icon;
  final bool night;

  /// بانر الساعة (985×400) — من صور ماركو المصمّمة.
  final String? banner;
  const NxAgpeyaPrayer({
    required this.id,
    required this.title,
    required this.time,
    required this.description,
    required this.icon,
    required this.night,
    this.banner,
  });
}

/// (وقت الصلاة، الأيقونة، ليل ولا نهار) لكل صلاة — الأوقات هي أوقات السواعي
/// المعروفة، والأرقام لاتينية زي باقي الواجهة.
const Map<String, (String, IconData, bool)> _nxAgpeyaMeta = {
  'prime': ('6 ص', Icons.wb_twilight_rounded, false),
  'terce': ('9 ص', Icons.light_mode_outlined, false),
  'sext': ('12 م', Icons.wb_sunny_outlined, false),
  'none': ('3 م', Icons.wb_sunny_rounded, false),
  'vespers': ('6 م', Icons.nights_stay_outlined, false),
  'compline': ('9 م', Icons.bedtime_outlined, true),
  'veil': ('12 ص', Icons.dark_mode_outlined, true),
  'midnight': ('12 ص', Icons.nights_stay_rounded, true),
  'midnight2': ('1 ص', Icons.bedtime_rounded, true),
  'midnight3': ('2 ص', Icons.dark_mode_rounded, true),
};

/// الأيقونة الدائرية لكل ساعة — صور ماركو الموجودة في التطبيق (`ap_*.jpg`)،
/// مستخدمة في شريط الساعات (مش بديل عن البانر).
const Map<String, String> nxAgpeyaRoundIcon = {
  'prime': 'assets/img/ap_prime.jpg',
  'terce': 'assets/img/ap_terce.jpg',
  'sext': 'assets/img/ap_sext.jpg',
  'none': 'assets/img/ap_none.jpg',
  'vespers': 'assets/img/ap_vespers.jpg',
  'compline': 'assets/img/ap_compline.jpg',
  'veil': 'assets/img/ap_veil.jpg',
  'midnight': 'assets/img/ap_midnight.jpg',
  'midnight2': 'assets/img/ap_midnight2.jpg',
  'midnight3': 'assets/img/ap_midnight3.jpg',
};

/// بانر كل ساعة: صور ماركو المصمّمة (985×400) اللي فيها اسم الصلاة والنص،
/// مستخدمة في الكارت وفي الهيدر. نفس ملفات `module_screen.dart`.
const Map<String, String> nxAgpeyaBanner = {
  'prime': 'assets/img/hdr_prime_full.jpg',
  'terce': 'assets/img/hdr_terce_full.jpg',
  'sext': 'assets/img/hdr_sext_full.jpg',
  'none': 'assets/img/hdr_none_full.jpg',
  'vespers': 'assets/img/hdr_vespers_full.jpg',
  'compline': 'assets/img/hdr_compline_full.jpg',
  'veil': 'assets/img/hdr_veil_full.jpg',
  'midnight': 'assets/img/hdr_night1_full.jpg',
  'midnight2': 'assets/img/hdr_night2_full.jpg',
  'midnight3': 'assets/img/hdr_night3_full.jpg',
};

/// ترتيب السواعي زي ما هو في الملف، والقايمة بتتبني منه مباشرة.
const List<String> nxAgpeyaOrder = [
  'prime',
  'terce',
  'sext',
  'none',
  'vespers',
  'compline',
  'veil',
  'midnight',
  'midnight2',
  'midnight3',
];

/// أول فقرة في الصلاة هي وصفها — نص موجود في الملف، مش مكتوب بإيدي.
List<NxAgpeyaPrayer> nxAgpeyaPrayers(Map<String, dynamic> hours) {
  final out = <NxAgpeyaPrayer>[];
  for (final id in nxAgpeyaOrder) {
    final h = hours[id];
    if (h is! Map) continue;
    final meta = _nxAgpeyaMeta[id];
    if (meta == null) continue;
    var desc = '';
    final sections = h['sections'];
    if (sections is List) {
      for (final s in sections) {
        if (s is Map) {
          final p = s['p'];
          final first = (p is List && p.isNotEmpty) ? '${p.first}'.trim() : '';
          if (first.isNotEmpty) {
            desc = first;
            break;
          }
        }
      }
    }
    out.add(
      NxAgpeyaPrayer(
        id: id,
        title: '${h['title'] ?? ''}',
        time: meta.$1,
        description: desc,
        icon: meta.$2,
        night: meta.$3,
        banner: nxAgpeyaBanner[id],
      ),
    );
  }
  return out;
}

/// الصلاة المناسبة للساعة الحالية (الساعة 0-23).
String nxAgpeyaCurrentId(int hour) {
  if (hour >= 6 && hour < 9) return 'prime';
  if (hour >= 9 && hour < 12) return 'terce';
  if (hour >= 12 && hour < 15) return 'sext';
  if (hour >= 15 && hour < 18) return 'none';
  if (hour >= 18 && hour < 21) return 'vespers';
  if (hour >= 21 && hour < 24) return 'compline';
  return 'midnight';
}

/// قارئ في الأجبية: الاسم زي ما هو في الكود بالكامل، وصورته.
class NxAgpeyaReader {
  final String name;
  final String? photo;
  const NxAgpeyaReader(this.name, this.photo);
}

/// نفس قايمة قرّاء الأجبية اللي في الكود (`agpeya_screen.dart`)، بنفس الأسماء
/// بالحرف ومن غير أي إضافة زي «أبونا».
const List<NxAgpeyaReader> nxAgpeyaReaders = [
  NxAgpeyaReader('برسوم القمص إسحق', 'assets/img/reader_barsoum.jpg'),
  NxAgpeyaReader('بولس ملاك', 'assets/img/reader_boles.jpg'),
  NxAgpeyaReader('عادل ماهر', 'assets/img/reader_adel.jpg'),
  NxAgpeyaReader('فريق الشهيد العظيم أبو فام', 'assets/img/reader_abofam.jpg'),
  NxAgpeyaReader('جرجس فلتاؤس', 'assets/img/reader_gergis.jpg'),
  NxAgpeyaReader('ساتر ميخائيل', 'assets/img/reader_sater.jpg'),
];

/// رقم العنصر في بيانات الصوت (`agpeya-*`) لكل ساعة في الشاشة.
const Map<String, String> nxAgpeyaEntryId = {
  'prime': 'agpeya-prime',
  'terce': 'agpeya-terce',
  'sext': 'agpeya-sext',
  'none': 'agpeya-none',
  'vespers': 'agpeya-vespers',
  'compline': 'agpeya-compline',
  'veil': 'agpeya-veil',
  'midnight': 'agpeya-night1',
  'midnight2': 'agpeya-night2',
  'midnight3': 'agpeya-night3',
};

/// رابط تسجيل الساعة عند قارئ معيّن، أو null لو مفيش تسجيل. البيانات من
/// `hosted_audio.dart` نفسها، ومعاها التسجيلات اللي بتغطي أكتر من صلاة
/// (`kAgpeyaCombinedEntries`، زي «نصف الليل» عند برسوم).
String? nxAgpeyaUrlFor(String reader, String prayerId) {
  final entry = nxAgpeyaEntryId[prayerId];
  if (entry == null) return null;
  final direct = agpeyaUrlFor(reader, entry);
  if (direct != null) return direct;
  for (final c in kAgpeyaCombinedEntries.entries) {
    if (!c.value.contains(entry)) continue;
    final base = kAgpeyaTitleToEntry[c.key];
    if (base == null) continue;
    final url = agpeyaUrlFor(reader, base);
    if (url != null) return url;
  }
  return null;
}

/// القرّاء اللي ليهم تسجيل فعلي للساعة دي — اللي مالوش تسجيل مبيظهرش خالص.
List<NxAgpeyaReader> nxAgpeyaReadersFor(String prayerId) => [
  for (final r in nxAgpeyaReaders)
    if (nxAgpeyaUrlFor(r.name, prayerId) != null) r,
];

/// شاشة الأجبية — تصميم جديد مبني على بند 1 في المواصفة، وكل الصلوات العشرة
/// ظاهرة في شاشة واحدة من غير أي سكرول.
///
/// التصميم: هيدر خاص بالأجبية، كارت مضغوط للصلاة الحالية، وبعده لوح زجاجي واحد
/// فيه صفوف الصلوات العشرة (صورة الساعة مربعة + الاسم والوقت والوصف + التشغيل
/// والتحميل). الصفوف بتتقاسم الارتفاع المتاح، فمفيش overflow على أي مقاس.
///
/// الصور: نفس بانرات ماركو `assets/img/hdr_*_full.jpg` مقصوصة مربّع بـ
/// BoxFit.cover من ناحية الأيقونة — مفيش تمديد ولا تشويه.
///
/// الخلفية صورة أيقونة الراعي الصالح بتاعت ماركو بنفس تغميق الشاشة القديم.
/// الوظائف كلها زي ما هي: فتح الصلاة، تشغيل، تحميل، بحث، المزيد، رجوع.
class NxAgpeyaScreen extends StatelessWidget {
  const NxAgpeyaScreen({
    super.key,
    required this.prayers,
    this.currentId,
    this.showBack = true,
    this.onOpen,
    this.onPlay,
    this.onDownload,
    this.onSearch,
    this.onMore,
    this.bgBlur = 4,
    this.bgAsset = kAgpeyaSectionBg,
  });

  final List<NxAgpeyaPrayer> prayers;
  final String? currentId;
  final bool showBack;
  final void Function(NxAgpeyaPrayer p)? onOpen;

  /// بيتنادى بعد ما المستخدم يختار القارئ من شيت الصوت.
  final void Function(NxAgpeyaPrayer p, String reader, String url)? onPlay;
  final void Function(NxAgpeyaPrayer p)? onDownload;
  final VoidCallback? onSearch;
  final VoidCallback? onMore;
  final double bgBlur;
  final String bgAsset;

  @override
  Widget build(BuildContext context) {
    final day = [
      for (final p in prayers)
        if (!p.night) p,
    ];
    final night = [
      for (final p in prayers)
        if (p.night) p,
    ];
    NxAgpeyaPrayer? current;
    for (final p in prayers) {
      if (p.id == currentId) current = p;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF030711),
      body: SectionBackdrop(
        asset: bgAsset,
        blur: bgBlur,
        veil: const Color(0x14030711),
        scrim: const [
          Color(0x8A030711),
          Color(0x66030711),
          Color(0x78030711),
          Color(0xCC030711),
        ],
        child: SafeArea(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context),
                if (current != null) _hero(context, current),
                const SizedBox(height: 10),
                Expanded(
                  child: _panel([
                    _section('صلوات النهار', day.length),
                    for (var i = 0; i < day.length; i++)
                      _row(context, day[i], last: i == day.length - 1),
                    _section('صلوات الليل', night.length),
                    for (var i = 0; i < night.length; i++)
                      _row(context, night[i], last: i == night.length - 1),
                  ]),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- الهيدر

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Nx.gutter, 4, Nx.gutter, 6),
    child: Row(
      children: [
        if (showBack)
          NxIconButton(
            icon: Icons.arrow_forward_rounded,
            onTap: () => Navigator.of(context).maybePop(),
          ),
        Container(
          width: 3,
          height: 24,
          decoration: BoxDecoration(
            color: Nx.cyan,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الأجبية',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  color: Nx.ink,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const Align(
                alignment: Alignment.centerRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'صلوات السواعي · برسوم القمص إسحق',
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Nx.ink45,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        NxIconButton(icon: Icons.search_rounded, onTap: onSearch),
        NxIconButton(icon: Icons.more_vert_rounded, onTap: onMore),
      ],
    ),
  );

  // ------------------------------------------------- الصلاة الحالية (مضغوط)

  Widget _hero(BuildContext context, NxAgpeyaPrayer p) => Padding(
    padding: const EdgeInsets.fromLTRB(Nx.gutter, 2, Nx.gutter, 0),
    child: SizedBox(
      height: 64,
      child: NxGlassCard(
        radius: Nx.rCard,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        onTap: () => _tapPrayer(context, p),
        child: Row(
          children: [
            _thumb(p, 50),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الصلاة الحالية',
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Nx.cyan,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            p.title,
                            maxLines: 1,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              color: Nx.ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _timeChip(p.time),
                    ],
                  ),
                ],
              ),
            ),
            _playButton(context, p, 34),
          ],
        ),
      ),
    ),
  );

  // -------------------------------------------------------------- اللوح

  Widget _panel(List<Widget> rows) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Nx.gutter),
    child: NxGlassCard(
      radius: Nx.rCardBig,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    ),
  );

  Widget _section(String text, int count) => SizedBox(
    height: 24,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Cairo',
              color: Nx.ink,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            '$count صلوات',
            style: const TextStyle(
              fontFamily: 'Cairo',
              color: Nx.ink45,
              fontSize: 9.5,
            ),
          ),
        ],
      ),
    ),
  );

  /// صف صلاة: صورة الساعة مربعة + الاسم والوقت والوصف + تشغيل وتحميل.
  /// الارتفاع بياخده من المساحة الفاضلة (Expanded) فمفيش overflow.
  Widget _row(BuildContext context, NxAgpeyaPrayer p, {required bool last}) =>
      Expanded(
        child: LayoutBuilder(
          builder: (context, c) {
            final h = c.maxHeight;
            final on = p.id == currentId;
            final thumb = (h - 12).clamp(22.0, 46.0);
            final showDesc = h >= 44;
            final btn = (thumb * 0.74).clamp(22.0, 34.0);
            return Container(
              decoration: BoxDecoration(
                color: on ? Nx.cyan.withValues(alpha: 0.07) : null,
                border: last
                    ? null
                    : const Border(
                        bottom: BorderSide(color: Nx.hair, width: 0.7),
                      ),
              ),
              padding: const EdgeInsets.fromLTRB(10, 2, 8, 2),
              child: InkWell(
                onTap: () => _tapPrayer(context, p),
                child: Row(
                  children: [
                    _thumb(p, thumb),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    p.title,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      color: on ? Nx.cyan : Nx.ink,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              _timeChip(p.time),
                            ],
                          ),
                          if (showDesc) ...[
                            const SizedBox(height: 1),
                            Text(
                              p.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppState.verseFontFamily,
                                color: Nx.ink45,
                                fontSize: 10.5,
                                height: 1.25,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    _playButton(context, p, btn),
                    _circle(
                      icon: Icons.download_rounded,
                      size: btn - 4,
                      tint: Nx.ink45,
                      onTap: onDownload == null ? null : () => onDownload!(p),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );

  // ------------------------------------------------------------ عناصر صغيرة

  /// اختيار الصلاة نفسها بيسأل «تحب تسمعها بصوت مين؟» زي زرار التشغيل
  /// بالظبط. الصلاة اللي مفيش لها أي تسجيل بتتفتح على طول من غير شيت.
  void _tapPrayer(BuildContext context, NxAgpeyaPrayer p) {
    final readers = nxAgpeyaReadersFor(p.id);
    if (readers.isEmpty) {
      onOpen?.call(p);
      return;
    }
    _pickVoice(context, p, readers);
  }

  /// زرار التشغيل: بيفتح شيت اختيار القارئ. لو مفيش قارئ عنده تسجيل للساعة
  /// دي، الزرار بيفضل ظاهر بس مطفّي (مفيش شيت فاضي).
  Widget _playButton(BuildContext context, NxAgpeyaPrayer p, double size) {
    final readers = nxAgpeyaReadersFor(p.id);
    final enabled = readers.isNotEmpty && onPlay != null;
    return _circle(
      icon: Icons.play_arrow_rounded,
      size: size,
      tint: enabled ? Nx.cyan : Nx.ink25,
      onTap: enabled ? () => _pickVoice(context, p, readers) : null,
    );
  }

  Future<void> _pickVoice(
    BuildContext context,
    NxAgpeyaPrayer p,
    List<NxAgpeyaReader> readers,
  ) async {
    final pick = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: const Color(0xB3030711),
      builder: (_) => NxAgpeyaVoiceSheet(prayer: p, readers: readers),
    );
    if (pick == null) return;
    final url = nxAgpeyaUrlFor(pick, p.id);
    if (url == null) return;
    onPlay?.call(p, pick, url);
    onOpen?.call(p);
  }

  /// صورة الساعة: قص مربّع بـ cover من ناحية الأيقونة (شمال الصورة)،
  /// فالوش والهالة بيبانوا كاملين ومفيش تمديد للصورة.
  Widget _thumb(NxAgpeyaPrayer p, double size) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.26),
    child: SizedBox(
      width: size,
      height: size,
      child: p.banner == null
          ? const SizedBox.expand()
          : Image.asset(
              p.banner!,
              fit: BoxFit.cover,
              alignment: Alignment.centerLeft,
            ),
    ),
  );

  Widget _timeChip(String time) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      time,
      style: const TextStyle(
        fontFamily: 'Cairo',
        color: Nx.cyan,
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  /// زرار أيقونة بزجاج هادي (تعبئة خفيفة + شعرة، من غير ظل).
  Widget _circle({
    required IconData icon,
    required double size,
    required Color tint,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(size / 2),
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.09),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 0.9,
            ),
          ),
          child: Icon(icon, size: size * 0.58, color: tint),
        ),
      ),
    );
  }
}

/// شيت اختيار الصوت: «تحب تسمعها بصوت مين؟» — بيظهر فيه بس القرّاء اللي ليهم
/// تسجيل فعلي للساعة دي. بيرجّع اسم القارئ المختار لصاحب الشاشة.
class NxAgpeyaVoiceSheet extends StatelessWidget {
  const NxAgpeyaVoiceSheet({
    super.key,
    required this.prayer,
    required this.readers,
  });

  final NxAgpeyaPrayer prayer;
  final List<NxAgpeyaReader> readers;

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(Nx.rCardBig);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: ClipRRect(
          borderRadius: br,
          child: BackdropFilter(
            filter: ui.ImageFilter.compose(
              outer: ui.ColorFilter.matrix(Nx.glassColorMatrix()),
              inner: ui.ImageFilter.blur(
                sigmaX: Nx.glassBlur,
                sigmaY: Nx.glassBlur,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: br,
                gradient: Nx.glassFill,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: NxGlassRim(radius: Nx.rCardBig),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prayer.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                color: Nx.cyan,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'تحب تسمعها بصوت مين؟',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                color: Nx.ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      for (final r in readers)
                        InkWell(
                          onTap: () => Navigator.of(context).pop(r.name),
                          child: Container(
                            height: 54,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Nx.hair, width: 0.7),
                              ),
                            ),
                            child: Row(
                              children: [
                                ClipOval(
                                  child: SizedBox(
                                    width: 38,
                                    height: 38,
                                    child: r.photo == null
                                        ? const ColoredBox(color: Nx.navyCard)
                                        : Image.asset(
                                            r.photo!,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    r.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Cairo',
                                      color: Nx.ink,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.09),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.16,
                                      ),
                                      width: 0.9,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.play_arrow_rounded,
                                    size: 18,
                                    color: Nx.cyan,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
