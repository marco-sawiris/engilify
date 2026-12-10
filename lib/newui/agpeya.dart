import 'package:flutter/material.dart';

import '../widgets.dart' show SectionBackdrop, kAgpeyaSectionBg;
import 'tokens.dart';
import 'widgets.dart';

/// صلاة واحدة في قايمة الأجبية. العنوان والوصف جايين من ملف محتوى الأجبية
/// نفسه (`assets/local_content/agpeya_hours.json`) — مفيش نص مكتوب هنا.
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

/// بانر كل ساعة: صور ماركو المصمّمة (985×400) اللي فيها اسم الصلاة والنص،
/// مستخدمة في القايمة وفي جوه الصلاة. نفس الملفات اللي في `module_screen.dart`.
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

/// شاشة الأجبية: صلوات السواعي كروت مرتّبة، مع الصلاة الحالية معلّمة بالسماوي.
/// الخلفية صورة أيقونة الراعي الصالح بتاعت ماركو، مظلّمة بنفس التغميق القديم
/// (`SectionBackdrop`) عشان القوايم تفضل مقروءة.
class NxAgpeyaScreen extends StatelessWidget {
  const NxAgpeyaScreen({
    super.key,
    required this.prayers,
    this.currentId,
    this.showBack = true,
    this.onOpen,
    this.onPlay,
    this.onDownload,
    this.bgBlur = 2,
    this.bgAsset = kAgpeyaSectionBg,
  });

  final List<NxAgpeyaPrayer> prayers;
  final String? currentId;
  final bool showBack;
  final void Function(NxAgpeyaPrayer p)? onOpen;
  final void Function(NxAgpeyaPrayer p)? onPlay;
  final void Function(NxAgpeyaPrayer p)? onDownload;
  /// بلور صورة الخلفية (زي الشاشة القديمة: 4).
  final double bgBlur;
  final String bgAsset;

  @override
  Widget build(BuildContext context) {
    final day = [for (final p in prayers) if (!p.night) p];
    final night = [for (final p in prayers) if (p.night) p];
    final current = prayers.where((p) => p.id == currentId).cast<NxAgpeyaPrayer?>().firstWhere(
          (p) => p != null,
          orElse: () => null,
        );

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
          bottom: false,
          child: Column(children: [
            NxTopBar(
              title: 'الأجبية',
              subtitle: 'صلوات السواعي · برسوم القمص إسحق',
              showBack: showBack,
              actions: const [
                NxIconButton(icon: Icons.search_rounded),
                NxIconButton(icon: Icons.more_vert_rounded),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 28),
                children: [
                  if (current != null) ...[
                    _hero(current),
                    const SizedBox(height: 20),
                  ],
                  _label('صلوات النهار', day.length),
                  const SizedBox(height: 12),
                  for (final p in day) ...[
                    _row(p, p.id == currentId),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 10),
                  _label('صلوات الليل', night.length),
                  const SizedBox(height: 12),
                  for (final p in night) ...[
                    _row(p, p.id == currentId),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _label(String text, int count) => Row(children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(color: Nx.cyan, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 8),
        Text(text,
            style: const TextStyle(
                fontFamily: 'Cairo', color: Nx.ink, fontSize: 15, fontWeight: FontWeight.w800)),
        const Spacer(),
        Text('$count صلوات',
            style: const TextStyle(fontFamily: 'Cairo', color: Nx.ink45, fontSize: 11.5)),
      ]);

  Widget _banner(NxAgpeyaPrayer p, {required double radius}) => ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
        child: AspectRatio(
          aspectRatio: 985 / 400,
          child: p.banner == null
              ? const SizedBox.expand()
              : Image.asset(p.banner!, fit: BoxFit.fill, width: double.infinity),
        ),
      );

  Widget _hero(NxAgpeyaPrayer p) => NxGlassCard(
        radius: Nx.rCardBig,
        padding: EdgeInsets.zero,
        onTap: onOpen == null ? null : () => onOpen!(p),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                      color: Nx.cyan.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8)),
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
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700)),
                const Spacer(),
                const Icon(Icons.chevron_right_rounded, size: 20, color: Nx.ink45),
              ]),
            ),
            _banner(p, radius: 0),
          ]),
        ),
      );

  Widget _row(NxAgpeyaPrayer p, bool on) => NxGlassCard(
        radius: 20,
        padding: EdgeInsets.zero,
        onTap: onOpen == null ? null : () => onOpen!(p),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _banner(p, radius: 20),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 12, 10),
              child: Row(children: [
                if (on)
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.only(left: 6),
                    decoration: const BoxDecoration(color: Nx.cyan, shape: BoxShape.circle),
                  ),
                Text(p.time,
                    style: const TextStyle(
                        fontFamily: 'Cairo',
                        color: Nx.cyan,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700)),
                const Spacer(),
                NxIconButton(
                    icon: Icons.play_arrow_rounded,
                    size: 20,
                    onTap: onPlay == null ? null : () => onPlay!(p)),
                NxIconButton(
                    icon: Icons.download_rounded,
                    size: 18,
                    color: Nx.ink45,
                    onTap: onDownload == null ? null : () => onDownload!(p)),
                const Icon(Icons.chevron_right_rounded, size: 20, color: Nx.ink45),
              ]),
            ),
          ]),
        ),
      );
}
