import 'package:flutter/material.dart';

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
    out.add(NxAgpeyaPrayer(
      id: id,
      title: '${h['title'] ?? ''}',
      time: meta.$1,
      description: desc,
      icon: meta.$2,
      night: meta.$3,
      banner: nxAgpeyaBanner[id],
    ));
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

/// شاشة الأجبية — تصميم جديد من أول وجديد (مش تعديل على الشاشة القديمة):
/// هيدر خاص بالأجبية، شريط ساعات بزجاج خفيف بيوصّلك لأي صلاة، كارت كبير
/// للصلاة الحالية، وبعدها كروت مرتّبة لكل ساعة وبانرها كعنصرها البصري
/// الأساسي مع اسم الصلاة ووقتها ووصفها مكتوبين تحت البانر.
///
/// الخلفية صورة أيقونة الراعي الصالح بتاعت ماركو، بنفس تغميق الشاشة القديم
/// عشان الكروت تفضل مقروءة. الوظائف كلها زي ما هي: فتح الصلاة، تشغيل، تحميل،
/// بحث، المزيد، رجوع — كل زرار شغّال بنفس وظيفته.
class NxAgpeyaScreen extends StatefulWidget {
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
  final void Function(NxAgpeyaPrayer p)? onPlay;
  final void Function(NxAgpeyaPrayer p)? onDownload;
  final VoidCallback? onSearch;
  final VoidCallback? onMore;
  final double bgBlur;
  final String bgAsset;

  @override
  State<NxAgpeyaScreen> createState() => _NxAgpeyaScreenState();
}

class _NxAgpeyaScreenState extends State<NxAgpeyaScreen> {
  final _scroll = ScrollController();
  final _keys = <String, GlobalKey>{};
  String? _focused;

  @override
  void initState() {
    super.initState();
    _focused = widget.currentId;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  GlobalKey _key(String id) => _keys.putIfAbsent(id, () => GlobalKey());

  void _jumpTo(NxAgpeyaPrayer p) {
    setState(() => _focused = p.id);
    final ctx = _keys[p.id]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 420), curve: Curves.easeOutCubic, alignment: 0.06);
  }

  @override
  Widget build(BuildContext context) {
    final day = [for (final p in widget.prayers) if (!p.night) p];
    final night = [for (final p in widget.prayers) if (p.night) p];
    NxAgpeyaPrayer? current;
    for (final p in widget.prayers) {
      if (p.id == widget.currentId) current = p;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF030711),
      body: SectionBackdrop(
        asset: widget.bgAsset,
        blur: widget.bgBlur,
        veil: const Color(0x14030711),
        scrim: const [
          Color(0x8A030711),
          Color(0x66030711),
          Color(0x78030711),
          Color(0xCC030711),
        ],
        child: SafeArea(
          bottom: false,
          child: Column(children: [
            _header(day.length + night.length),
            _rail(),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(Nx.gutter, 8, Nx.gutter, 32),
                children: [
                  if (current != null) ...[
                    _hero(current),
                    const SizedBox(height: 22),
                  ],
                  _label('صلوات النهار', day.length),
                  const SizedBox(height: 10),
                  for (final p in day) _card(p, day.indexOf(p) + 1, p.id == widget.currentId),
                  const SizedBox(height: 16),
                  _label('صلوات الليل', night.length),
                  const SizedBox(height: 10),
                  for (final p in night) _card(p, day.length + night.indexOf(p) + 1, p.id == widget.currentId),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- الهيدر

  Widget _header(int total) => Padding(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 8, Nx.gutter, 4),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (widget.showBack)
                NxIconButton(
                    icon: Icons.arrow_forward_rounded,
                    onTap: () => Navigator.of(context).maybePop()),
              const Spacer(),
              NxIconButton(icon: Icons.search_rounded, onTap: widget.onSearch),
              NxIconButton(icon: Icons.more_vert_rounded, onTap: widget.onMore),
            ]),
            const SizedBox(height: 2),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Container(
                width: 3,
                height: 26,
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(color: Nx.cyan, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 9),
              const Text('الأجبية',
                  style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Nx.ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.1)),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('$total صلوات',
                    style: const TextStyle(fontFamily: 'Cairo', color: Nx.ink45, fontSize: 11.5)),
              ),
            ]),
            const SizedBox(height: 3),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Text('صلوات السواعي · برسوم القمص إسحق',
                  style: TextStyle(fontFamily: 'Cairo', color: Nx.ink45, fontSize: 11.5)),
            ),
            const SizedBox(height: 10),
          ]),
        ),
      );

  /// شريط الساعات: زجاج خفيف + أيقونة الساعة الدائرية، الصلاة الحالية (أو اللي
  /// دوست عليها) معلّمة بالسماوي، والدوس بينقلك لكارتها في القايمة.
  Widget _rail() => SizedBox(
        height: 48,
        width: double.infinity,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Nx.gutter),
            child: Row(children: [
              for (var i = 0; i < widget.prayers.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _railChip(widget.prayers[i]),
              ],
            ]),
          ),
        ),
      );

  Widget _railChip(NxAgpeyaPrayer p) {
    final on = p.id == _focused;
    final icon = nxAgpeyaRoundIcon[p.id];
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _jumpTo(p),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 40,
        padding: const EdgeInsets.only(left: 12, right: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: on ? Nx.cyan.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.07),
          border: Border.all(
              color: Nx.cyan.withValues(alpha: on ? 0.55 : 0.18), width: 0.9),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null)
            ClipOval(
              child: SizedBox(
                width: 30,
                height: 30,
                child: Image.asset(icon, fit: BoxFit.cover),
              ),
            )
          else
            Icon(p.icon, size: 15, color: on ? Nx.cyan : Nx.ink45),
          const SizedBox(width: 7),
          Text(p.time,
              style: TextStyle(
                  fontFamily: 'Cairo',
                  color: on ? Nx.cyan : Nx.ink70,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }

  Widget _label(String text, int count) => Directionality(
        textDirection: TextDirection.rtl,
        child: Row(children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(color: Nx.cyan, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 8),
          Text(text,
              style: const TextStyle(
                  fontFamily: 'Cairo', color: Nx.ink, fontSize: 14, fontWeight: FontWeight.w800)),
          const Spacer(),
          Text('$count صلوات',
              style: const TextStyle(fontFamily: 'Cairo', color: Nx.ink45, fontSize: 11)),
        ]),
      );

  // --------------------------------------------------------------- الكروت

  Widget _banner(NxAgpeyaPrayer p, {required double radius}) => ClipRRect(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
        child: AspectRatio(
          aspectRatio: 985 / 400,
          child: p.banner == null
              ? const SizedBox.expand()
              : Image.asset(p.banner!, fit: BoxFit.fill, width: double.infinity),
        ),
      );

  /// الصلاة الحالية: بانرها + شارة الوقت + الوصف + زرار التشغيل.
  Widget _hero(NxAgpeyaPrayer p) => NxGlassCard(
        radius: Nx.rCardBig,
        padding: EdgeInsets.zero,
        onTap: widget.onOpen == null ? null : () => widget.onOpen!(p),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 12, 10),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: Nx.cyan.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(9)),
                  child: const Text('الصلاة الحالية',
                      style: TextStyle(
                          fontFamily: 'Cairo',
                          color: Nx.cyan,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Text(p.time,
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: Nx.cyan,
                        fontSize: 12,
                        fontWeight: FontWeight.w800)),
                const Spacer(),
                const Icon(Icons.chevron_right_rounded, size: 20, color: Nx.ink45),
              ]),
            ),
            _banner(p, radius: 0),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 12),
              child: Row(children: [
                Expanded(
                  child: Text(p.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: 'Amiri',
                          color: Nx.ink70,
                          fontSize: 13.5,
                          height: 1.5)),
                ),
                const SizedBox(width: 10),
                _glassIcon(
                    icon: Icons.play_arrow_rounded,
                    size: 42,
                    tint: Nx.cyan,
                    onTap: widget.onPlay == null ? null : () => widget.onPlay!(p)),
              ]),
            ),
          ]),
        ),
      );

  Widget _card(NxAgpeyaPrayer p, int order, bool on) => Padding(
        key: _key(p.id),
        padding: const EdgeInsets.only(bottom: 12),
        child: NxGlassCard(
          radius: Nx.rCard,
          padding: EdgeInsets.zero,
          onTap: widget.onOpen == null ? null : () => widget.onOpen!(p),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Stack(children: [
                _banner(p, radius: 0),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF030711).withValues(alpha: 0.42),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.22), width: 0.9),
                    ),
                    child: Text('$order',
                        style: const TextStyle(
                            fontFamily: 'Cairo',
                            color: Nx.ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
                if (on)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    left: 0,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Nx.cyan.withValues(alpha: 0.0),
                          Nx.cyan.withValues(alpha: 0.85),
                          Nx.cyan.withValues(alpha: 0.0),
                        ]),
                      ),
                    ),
                  ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
                child: Row(children: [
                    Expanded(
                      child: Text(p.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontFamily: 'Cairo',
                              color: on ? Nx.cyan : Nx.ink,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(p.time,
                          style: const TextStyle(
                              fontFamily: 'Cairo',
                              color: Nx.cyan,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 6),
                    _glassIcon(
                        icon: Icons.play_arrow_rounded,
                        size: 32,
                        tint: Nx.cyan,
                        onTap: widget.onPlay == null ? null : () => widget.onPlay!(p)),
                    _glassIcon(
                        icon: Icons.download_rounded,
                        size: 30,
                        tint: Nx.ink45,
                        onTap: widget.onDownload == null ? null : () => widget.onDownload!(p)),
                    const Icon(Icons.chevron_right_rounded, size: 18, color: Nx.ink25),
                ]),
              ),
            ]),
          ),
        ),
      );

  /// زرار أيقونة بزجاج هادي (تعبئة خفيفة + شعرة، من غير ظل).
  Widget _glassIcon(
      {required IconData icon, required double size, required Color tint, VoidCallback? onTap}) {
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
            border: Border.all(color: Colors.white.withValues(alpha: 0.16), width: 0.9),
          ),
          child: Icon(icon, size: size * 0.56, color: tint),
        ),
      ),
    );
  }
}
