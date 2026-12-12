import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../agpeya_player.dart';
import '../app_state.dart';
import '../hosted_audio.dart';
import '../offline.dart';
import '../content/models.dart';
import '../content/registry.dart';
import '../content/store.dart';
import '../widgets.dart';
import 'module_screen.dart';
import '../newui/widgets.dart' show NxGlassCard, NxGlassIconButton, NxPressable;
import '../newui/tokens.dart' show Nx;
import '../liquid_glass.dart' show RefGlass;

class _Reader {
  final String name;
  final String? image;
  const _Reader(this.name, [this.image]);
}

/// الأجبية: اختيار القارئ بدواير + قايمة الصلوات (شاشة كاملة).
class AgpeyaScreen extends StatefulWidget {
  const AgpeyaScreen({super.key});

  @override
  State<AgpeyaScreen> createState() => _AgpeyaScreenState();
}

class _AgpeyaScreenState extends State<AgpeyaScreen> with SingleTickerProviderStateMixin {
  static const readers = [
    _Reader('برسوم القمص إسحق', 'assets/img/reader_barsoum.jpg'),
    _Reader('بولس ملاك', 'assets/img/reader_boles.jpg'),
    _Reader('عادل ماهر', 'assets/img/reader_adel.jpg'),
    _Reader('فريق الشهيد العظيم أبو فام', 'assets/img/reader_abofam.jpg'),
    _Reader('جرجس فلتاؤس', 'assets/img/reader_gergis.jpg'),
    _Reader('ساتر ميخائيل', 'assets/img/reader_sater.jpg'),
  ];
  int _sel = 0;
  double _from = 0; // الرتبة اللي الحركة بدأت منها (ممكن تكون كسرية)
  late final AnimationController _dock = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 320), value: 1);

  double get _dockT => Curves.easeOutCubic.transform(_dock.value);
  double get _dockPos => _from + (_sel - _from) * _dockT;

  void _pick(int i) {
    if (i == _sel) return;
    final p = _dockPos;
    setState(() {
      _from = p;
      _sel = i;
    });
    _dock.forward(from: 0);
  }
  final _q = TextEditingController();
  final Set<String> _have = {};
  final _p = AgpeyaPlayer.instance;
  bool _warmed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_warmed) return;
    _warmed = true;
    // تحميل صور الرواة مقدّمًا، عشان الدايرة اللي بتظهر أثناء الحركة
    // ما تبانش قرص فاضي لكادر.
    for (final r in readers) {
      if (r.image != null) precacheImage(AssetImage(r.image!), context);
    }
  }

  String _url(String slug, String n) => '$kAgpeyaBase$slug/$n.opus';

  Future<void> _togglePlay(String url, String entryId, String title) async {
    await _p.toggle(link: url, entry: entryId, name: title);
  }

  Future<void> _download(String url) async {
    final ok = await OfflineStore.download(url);
    if (!mounted) return;
    setState(() { if (ok) _have.add(url); });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'اتحمّل للاستماع أوفلاين' : 'فشل التحميل، جرّب تاني')));
  }

  /// ملفات فيها أكتر من صلاة في تسجيل واحد: الاسم المعروض والتوضيح.
  static const _combinedLabel = {
    'الغروب والنوم': 'الغروب والنوم مع بعض',
  };
  static const _combinedNote = {
    'الغروب والنوم': 'تسجيل واحد بيبدأ بالغروب وبعده النوم',
  };

  static const _titleToEntry = kAgpeyaTitleToEntry;

  /// ملفات القارئ المختار: entryId -> (url, عنوان) للي ليه صلاة مطابقة، والباقي (مقدمة، ملف مجمّع) لوحده،
  /// ومجموعة العناصر اللي بتشتغل من تسجيل واحد طويل (نصف الليل عند برسوم مثلاً).
  (Map<String, String>, List<(String, String)>, Set<String>) _filesFor() {
    final slug = kAgpeyaReaderSlug[readers[_sel].name];
    final files = slug == null ? const <(String, String)>[] : kAgpeyaFiles[slug]!;
    final byEntry = <String, String>{};
    final extra = <(String, String)>[];
    final combined = <String>{};
    for (final f in files) {
      final id = _titleToEntry[f.$2];
      final url = _url(slug!, f.$1);
      if (id != null) {
        byEntry[id] = url;
        final rest = kAgpeyaCombinedEntries[f.$2];
        if (rest != null) {
          combined.add(id);
          // نفس التسجيل بيفتح باقي الخدمات، بدل ما تفضل من غير صوت.
          for (final r in rest) { byEntry.putIfAbsent(r, () => url); combined.add(r); }
        }
      } else {
        extra.add((url, f.$2));
      }
    }
    return (byEntry, extra, combined);
  }

  Widget _audioControls(String url, Color fg, String entryId, String title) {
    OfflineStore.existing(url).then((x) {
      if (x != null && !_have.contains(url) && mounted) setState(() => _have.add(url));
    });
    return Row(mainAxisSize: MainAxisSize.min, children: [
      ValueListenableBuilder<double?>(
        valueListenable: OfflineStore.progressOf(url),
        builder: (_, p, __) => p != null
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('${(p * 100).round()}%',
                    style: TextStyle(color: cyan, fontSize: 12, fontWeight: FontWeight.w700)))
            : _have.contains(url)
                ? NxGlassIconButton(
                    tooltip: 'متشال من الجهاز',
                    icon: Icon(Icons.download_done_rounded, color: cyan.withValues(alpha: 0.85), size: 22),
                    onPressed: () async {
                      await OfflineStore.delete(url);
                      if (mounted) setState(() => _have.remove(url));
                    })
                : NxGlassIconButton(
                    tooltip: 'تحميل للاستماع أوفلاين',
                    icon: Icon(Icons.download_rounded, color: fg.withValues(alpha: 0.7), size: 22),
                    onPressed: () => _download(url)),
      ),
      // الزرار بيسمع للمشغّل المشترك، عشان يقلب تشغيل/إيقاف أول ما الصوت يبدأ.
      ValueListenableBuilder<String?>(
        valueListenable: _p.url,
        builder: (_, curUrl, __) => ValueListenableBuilder<bool>(
          valueListenable: _p.playing,
          builder: (_, isOn, __) {
            final live = curUrl == url && isOn;
            return NxGlassIconButton(
              tooltip: live ? 'إيقاف مؤقت' : 'تشغيل',
              icon: Icon(live ? Icons.pause_rounded : Icons.play_arrow_rounded, color: cyan, size: 28),
              onPressed: () => _togglePlay(url, entryId, title),
            );
          },
        ),
      ),
    ]);
  }

  @override
  void dispose() {
    _dock.dispose();
    _q.dispose();
    super.dispose();
  }

  // ===== الصلاة المناسبة للوقت الحالي =====
  // ساعات الصلوات المعتادة في الأجبية القبطية (بالساعة ٢٤). مفيش أي تغيير في
  // المحتوى: دي ساعات عرض بس، والاسم والوصف جايين من الـregistry زي ما هما.
  static const Map<String, int> _hourOf = {
    'agpeya-night1': 0,
    'agpeya-prime': 6,
    'agpeya-terce': 9,
    'agpeya-sext': 12,
    'agpeya-none': 15,
    'agpeya-vespers': 18,
    'agpeya-compline': 21,
  };
  static const Map<String, String> _hourLabel = {
    'agpeya-night1': '١٢ ص',
    'agpeya-prime': '٦ ص',
    'agpeya-terce': '٩ ص',
    'agpeya-sext': '١٢ م',
    'agpeya-none': '٣ م',
    'agpeya-vespers': '٦ م',
    'agpeya-compline': '٩ م',
  };

  String _nowEntry() => _nowHourId();

  static String _nowHourId() {
    final h = DateTime.now().hour;
    var best = 'agpeya-night1';
    var bestHour = -1;
    _hourOf.forEach((id, hr) {
      if (hr <= h && hr > bestHour) {
        bestHour = hr;
        best = id;
      }
    });
    return best;
  }

  /// صيغة عدد الصلوات: ١ صلاة واحدة، ٢ صلاتين، ٣-١٠ صلوات، وأكتر من كده صلاة.
  String _prayerCount(int n) {
    if (n == 1) return 'صلاة واحدة';
    if (n == 2) return 'صلاتين';
    if (n <= 10) return '$n صلوات';
    return '$n صلاة';
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final m = ContentRegistry.byId('agpeya');
    final q = _q.text.trim();
    final list = m.entries
        .where((e) => q.isEmpty || e.title.contains(q) || (e.subtitle ?? '').contains(q))
        .toList();
    final last = ContentStore.lastEntry('agpeya');
    final (byEntry, extra, combined) = _filesFor();
    _p.links = byEntry;
    _p.readerName = readers[_sel].name;
    final showExtra = q.isEmpty;
    final nowId = _nowEntry();
    final nowTitle = (m.entries.where((e) => e.id == nowId).toList().firstOrNull)?.title ?? '';
    final catTitle = {for (final c in m.categories) c.id: c.title};

    // تجميع الصلوات تحت تصنيفاتها الأصلية (صلوات النهار / صلوات الليل).
    final grouped = <String, List<ContentEntry>>{};
    for (final e in list) {
      grouped.putIfAbsent(e.category, () => <ContentEntry>[]).add(e);
    }
    final order = <String>[
      'hours',
      'night',
      ...grouped.keys.where((k) => k != 'hours' && k != 'night'),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF04122A),
      body: SectionBackdrop(
          asset: kAgpeyaSectionBg,
          blur: 4,
          veil: const Color(0x1F030711),
          scrim: const [Color(0xC4030711), Color(0x99030711), Color(0xAD030711), Color(0xE6030711)],
          child: SafeArea(
        child: Column(
          children: [
            _header(fg, nowTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 30),
                children: [
                  _heroCard(fg, list.length),
                  const SizedBox(height: 22),
                  _readersHeader(fg),
                  const SizedBox(height: 12),
                  _readersRow(),
                  const SizedBox(height: 20),
                  NxGlassCard(
                    radius: Nx.rCard,
                    strength: 0.48,
                    fill: 0.65,
                    // أفقي cardPad=16، والرأسي زي ما هو لأن ده حقل إدخال.
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
                    child: TextField(
                      controller: _q,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.search,
                      style: TextStyle(color: fg, fontSize: 13.5),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'ابحث في صلوات الأجبية',
                        hintStyle: TextStyle(color: fg.withValues(alpha: 0.43), fontSize: 12.5),
                        prefixIcon: const Icon(Icons.search_rounded, color: cyan, size: 20),
                        suffixIconConstraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                        suffixIcon: _q.text.isEmpty
                            ? null
                            : NxGlassIconButton(
                                tooltip: 'مسح البحث',
                                size: 34,
                                onPressed: () { _q.clear(); setState(() {}); },
                                icon: Icon(Icons.close_rounded, color: fg.withValues(alpha: 0.6), size: 18),
                              ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  _listHeader(fg, list.length),
                  // القارئ اللي عنده تسجيلات كاملة بس (مش تسجيل لكل صلاة): سطر واضح بدل قايمة من غير أزرار صوت.
                  if (byEntry.isEmpty && extra.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Row(children: [
                        const Icon(Icons.info_outline_rounded, color: cyan, size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                              extra.length == 1
                                  ? 'القارئ ده عنده تسجيل واحد كامل بس، مش تسجيل لكل صلاة — موجود تحت في «تسجيلات أخرى»'
                                  : 'القارئ ده عنده تسجيلين كاملين بس، مش تسجيل لكل صلاة — موجودين تحت في «تسجيلات أخرى»',
                              style: TextStyle(color: cyan.withValues(alpha: 0.75), fontSize: 11, height: 1.5)),
                        ),
                      ]),
                    ),
                  const SizedBox(height: 15),
                  for (final cid in order)
                    if ((grouped[cid] ?? const <ContentEntry>[]).isNotEmpty) ...[
                      _categoryHeader(fg, catTitle[cid] ?? '', grouped[cid]!.length),
                      const SizedBox(height: 10),
                      for (final e in grouped[cid]!)
                        _prayerCard(
                          e,
                          fg,
                          isNow: e.id == nowId,
                          isLast: e.id == last,
                          combined: combined.contains(e.id),
                          url: byEntry[e.id],
                        ),
                    ],
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 34),
                      child: Column(children: [
                        Icon(Icons.search_off_rounded, color: fg.withValues(alpha: 0.35), size: 34),
                        const SizedBox(height: 10),
                        Text('مفيش نتيجة للبحث ده',
                            style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 13)),
                      ]),
                    ),
                  if (showExtra && extra.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      const Icon(Icons.library_music_rounded, color: cyan, size: 18),
                      const SizedBox(width: 8),
                      Text('تسجيلات أخرى',
                          style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 10),
                    for (final f in extra) _extraCard(fg, f),
                  ],
                ],
              ),
            ),
          ],
        ),
      )),
    );
  }

  // ===== الهيدر: رجوع + الاسم + الصلاة اللي وقتها دلوقتي =====
  Widget _header(Color fg, String nowTitle) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 2, appScreenGutter, 6),
        child: Row(children: [
          NxGlassIconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: fg, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          // مسافة بين العنوان ودايرة الرجوع — نفس قيمة الشريط العلوي المشترك.
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('الأجبية',
                  style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w800, height: 1.2)),
              const SizedBox(height: 4),
              Row(children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(color: cyan, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text('دلوقتي: $nowTitle',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: cyan, fontSize: 11.5, fontWeight: FontWeight.w700)),
                ),
              ]),
            ]),
          ),
        ]),
      );

  // ===== كارت التعريف: أيقونة + وصف + عدد الصلوات =====
  Widget _heroCard(Color fg, int count) => NxGlassCard(
        radius: Nx.rCard,
        strength: 0.62,
        // البايلوت: cardPad = 16 (توكن مش موجود على الفرع، فالقيمة صريحة).
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 54,
            height: 62,
            decoration: RefGlass.glassSurface(17),
            child: const Icon(Icons.menu_book_rounded, color: cyan, size: 27),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('صلوات السواعي',
                    style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text('صلوات الكنيسة اليومية من باكر حتى صلاة النوم',
                    style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 11.5, height: 1.55)),
                const SizedBox(height: 9),
                Row(children: [
                  const Icon(Icons.schedule_rounded, color: cyan, size: 14),
                  const SizedBox(width: 5),
                  Text('${_prayerCount(count)} في القائمة',
                      style: const TextStyle(
                          color: cyan, fontSize: 10.5, fontWeight: FontWeight.w700)),
                ]),
              ],
            ),
          ),
        ]),
      );

  // ===== عنوان اختيار الراوي + عدّاد القرّاء =====
  Widget _readersHeader(Color fg) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('اختار الراوي',
                  style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text('استمع للصلوات بصوتك المفضل',
                  style: TextStyle(color: fg.withValues(alpha: 0.52), fontSize: 11)),
            ]),
          ),
          Text('${readers.length} قرّاء',
              style: TextStyle(color: fg.withValues(alpha: 0.48), fontSize: 10.5)),
        ],
      );

  // صفّ الرواة بقى دوك (ماركو، ١٢ ديسمبر): الدواير قريبة من بعض،
  // والمختار بيروح نص الصف وهو الأكبر، واللي جنبه بيصغر بالمسافة زي
  // دوك الماك. الحركة كلها على التحديد بس، ومفيش أي حاجة بتتحرك مع
  // التمرير.
  static const List<double> _dockScale = [1.15, 0.68, 0.55, 0.46, 0.40, 0.36];

  /// معامل التكبير على مسافة [d] عن المختار، بيمشي بين القيم بالتدريج
  /// عشان الانتقال يبقى ناعم.
  double _dockAt(double d) {
    final i = d.floor().clamp(0, _dockScale.length - 1);
    final j = (i + 1).clamp(0, _dockScale.length - 1);
    final f = (d - i).clamp(0.0, 1.0);
    return _dockScale[i] + (_dockScale[j] - _dockScale[i]) * f;
  }

  Widget _readersRow() {
    const band = 68.0; // أقصى قطر للدايرة، وكل الدواير على نفس المحور
    const gap = 2.0;
    const base = 58.0;
    return SizedBox(
      height: 104,
      child: LayoutBuilder(
        builder: (context, c) {
          final vw = c.maxWidth;
          final n = readers.length;
          final half = n / 2;
          // مسافة مركز كل رتبة عن المركز، بتراكم أنصاف الأقطار + الفاصل.
          final cum = <double>[0];
          for (var k = 1; k <= 6; k++) {
            cum.add(cum[k - 1] + base * _dockAt(k - 1) / 2 + gap + base * _dockAt(k.toDouble()) / 2);
          }
          double at(double u) {
            final i = u.floor().clamp(0, cum.length - 1);
            final j = (i + 1).clamp(0, cum.length - 1);
            final f = (u - i).clamp(0.0, 1.0);
            return cum[i] + (cum[j] - cum[i]) * f;
          }

          // رتبة الدايرة i بالنسبة لاختيار p، في المدى [-n/2, n/2). عدد
          // الرتب = عدد القراء بالظبط، فكل قارئ بيظهر مرة واحدة ومفيش حد مخفي.
          double slot(int i, double p) {
            var d = (i - p + half) % n;
            if (d < 0) d += n;
            return d - half;
          }

          return AnimatedBuilder(
            animation: _dock,
            builder: (context, _) {
              final t = _dockT;
              final beads = <Widget>[];
              var label = _sel;
              var bestU = 1e9;
              for (var i = 0; i < n; i++) {
                final from = slot(i, _from);
                final to = slot(i, _sel.toDouble());
                final delta = to - from;
                double c;
                double op;
                if (delta.abs() <= 3) {
                  c = from + delta * t;
                  op = 1;
                } else {
                  // دايرة واحدة بس بتلف من طرف للتاني في كل خطوة: بتختفي
                  // عند الطرف اللي طالعة منه وبتظهر عند الطرف التاني،
                  // فمفيش نسختين منها على الشاشة في نفس اللحظة.
                  if (t < 0.5) {
                    c = from;
                    op = 1 - t * 2;
                  } else {
                    c = to;
                    op = t * 2 - 1;
                  }
                }
                final u = c.abs();
                final size = base * _dockAt(u);
                if (op > 0.5 && u < bestU) {
                  bestU = u;
                  label = i;
                }
                if (op <= 0.001) continue;
                // RTL: اللي بعده في الترتيب على الشمال.
                final x = vw / 2 - c.sign * at(u);
                beads.add(Positioned(
                  // مفتاح ثابت عشان الدايرة تفضل هي هي لما ترتيبها يتغيّر،
                  // فالصورة ما تتحمّلش من الأول كل مرة.
                  key: ValueKey<int>(i),
                  left: x - size / 2,
                  top: (band - size) / 2,
                  width: size,
                  height: size,
                  child: Opacity(
                    opacity: op.clamp(0.0, 1.0),
                    child: ReaderCircle(
                      name: readers[i].name,
                      image: readers[i].image,
                      selected: i == _sel,
                      size: size,
                      onTap: () => _pick(i),
                    ),
                  ),
                ));
              }
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  ...beads,
                  // اسم الراوي المختار بس، تحت المختار اللي في النص.
                  Positioned(
                    left: (vw / 2 - 90).clamp(0.0, math.max(0.0, vw - 180)),
                    top: band + 4,
                    width: 180,
                    child: Text(
                      readers[label].name,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 11, height: 1.25, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // ===== عنوان قايمة الصلوات: الاسم + العدد + صوت مين =====
  Widget _listHeader(Color fg, int count) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text('صلوات الأجبية',
                  style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            Text(_prayerCount(count),
                style: const TextStyle(color: cyan, fontSize: 11.5, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 5),
          Text('التسجيلات بصوت ${readers[_sel].name}',
              style: TextStyle(color: fg.withValues(alpha: 0.56), fontSize: 12)),
        ],
      );

  Widget _categoryHeader(Color fg, String title, int count) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 2, end: 2, top: 3),
        child: Row(children: [
          Container(
            width: 3,
            height: 17,
            decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(title,
                style: TextStyle(
                    color: fg.withValues(alpha: 0.88), fontSize: 13, fontWeight: FontWeight.w800)),
          ),
          Text(_prayerCount(count),
              style: TextStyle(color: fg.withValues(alpha: 0.42), fontSize: 11)),
        ]),
      );

  Widget _prayerCard(
    ContentEntry e,
    Color fg, {
    required bool isNow,
    required bool isLast,
    required bool combined,
    required String? url,
  }) {
    final img = entryHeaderImage(e);
    final hour = _hourLabel[e.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      // ماركو (١٢ ديسمبر): التحديد مالوش لون. الصلاة الحالية كارتاها أغمق
      // من الباقي، فبنحط لوح غامق تحت الزجاج بدل أي سيان.
      child: Container(
        decoration: isNow
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(Nx.rCard),
                color: Nx.navyDeep.withValues(alpha: 0.9),
              )
            : null,
        child: NxGlassCard(
        radius: Nx.rCard,
        strength: isNow ? 1.0 : 0.55,
        fill: isNow ? 0.45 : 0.6,
        padding: EdgeInsets.zero,
        child: Stack(children: [
          Material(
            color: Colors.transparent,
            child: NxPressable(
              borderRadius: BorderRadius.circular(18),
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e)));
                if (mounted) setState(() {});
              },
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 9, 8, 9),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: navy,
                      border: Border.all(color: Colors.white24, width: 1.1),
                    ),
                    child: ClipOval(
                      child: img == null
                          ? Center(
                              child: Text(
                                e.title.characters.first,
                                style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800),
                              ),
                            )
                          : Image.asset(img,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.auto_stories_rounded,
                                  color: Colors.white70, size: 21)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: fg, fontSize: 14.5, fontWeight: FontWeight.w700, height: 1.25)),
                      const SizedBox(height: 4),
                      Row(children: [
                        if (isNow) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: RefGlass.glassSurface(100),
                            child: Text('دلوقتي',
                                style: TextStyle(
                                    color: fg.withValues(alpha: 0.8),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (hour != null) ...[
                          Text(hour,
                              style: TextStyle(
                                  color: cyan.withValues(alpha: isNow ? 1 : 0.8),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(width: 8),
                          Container(
                            width: 3,
                            height: 3,
                            decoration: BoxDecoration(
                                color: fg.withValues(alpha: 0.35), shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 8),
                        ],
                        if (e.subtitle != null)
                          Flexible(
                            child: Text(e.subtitle!,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 11.5)),
                          ),
                      ]),
                      if (combined && kAgpeyaCombinedNote[e.id] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(kAgpeyaCombinedNote[e.id]!,
                              style: TextStyle(color: cyan.withValues(alpha: 0.8), fontSize: 11)),
                        ),
                      if (isLast)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('آخر ما فتحت',
                              style: TextStyle(color: cyan.withValues(alpha: 0.85), fontSize: 11)),
                        ),
                    ]),
                  ),
                  if (url != null) _audioControls(url, fg, e.id, e.title),
                  Icon(Icons.chevron_left_rounded, color: cyan.withValues(alpha: 0.8), size: 20),
                ]),
              ),
            ),
          ),
        ]),
      ),
      ),
    );
  }

  /// تسجيل مش تابع لصلاة معيّنة (مقدمة، ملف مجمّع): أزرار الصوت الأول وبعدها الاسم.
  Widget _extraCard(Color fg, (String, String) f) {
    final note = _combinedNote[f.$2];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: NxGlassCard(
        radius: Nx.rCard,
        strength: 0.42,
        fill: 0.6,
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_combinedLabel[f.$2] ?? f.$2,
                  style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600)),
              if (note != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(note,
                      style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 10.5)),
                ),
            ]),
          ),
          const SizedBox(width: 6),
          _audioControls(f.$1, fg, '', f.$2),
        ]),
      ),
    );
  }
}

/// قارئ في دايرة: صورة أو أول حرف من الاسم، المختار بيتوهج سيان.
class ReaderCircle extends StatelessWidget {
  final String name;
  final String? image;
  final bool selected;
  final double size;
  final VoidCallback onTap;
  const ReaderCircle({
    super.key,
    required this.name,
    this.image,
    required this.selected,
    this.size = 58,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NxPressable(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: navy,
          // ماركو (١٢ ديسمبر): مفيش لبني في التحديد. المختار حلقته بيضا
          // (Nx.ink) وهالته ظل أسود، وغير المختار صورة أبيض وأسود.
          border: Border.all(
              color: selected ? Nx.ink : Colors.white.withValues(alpha: 0.22),
              width: selected ? 2.2 : 1.1),
          boxShadow: selected
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.34), blurRadius: 12, spreadRadius: 1)]
              : null,
        ),
        child: ClipOval(
          child: SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: selected ? 1.0 : 0.0),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => ColorFiltered(
                colorFilter: ColorFilter.matrix(_grey(t)),
                child: image != null
                    ? Image.asset(image!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _initial())
                    : _initial(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// مصفوفة تشبّع للصورة: t=1 ألوان كاملة، t=0 أبيض وأسود.
  static List<double> _grey(double t) {
    const r = 0.2126, g = 0.7152, b = 0.0722;
    final i = 1 - t;
    return <double>[
      r * i + t, g * i, b * i, 0, 0,
      r * i, g * i + t, b * i, 0, 0,
      r * i, g * i, b * i + t, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  Widget _initial() => Center(
        child: Text(name.replaceFirst('القمص ', '').characters.first,
            style: TextStyle(
                color: selected ? Nx.ink : Colors.white70, fontSize: 26, fontWeight: FontWeight.w700)),
      );
}


/// صلاة الساعة الحالية للرئيسية: (اسم الصلاة من الـregistry، وقتها).
/// نفس اختيار شاشة الأجبية بالظبط — مصدر واحد.
(String, String) agpeyaHourNow() {
  final id = _AgpeyaScreenState._nowHourId();
  final time = _AgpeyaScreenState._hourLabel[id] ?? '';
  var name = '';
  final m = ContentRegistry.byId('agpeya');
  if (m != null) {
    for (final e in m.entries) {
      if (e.id == id) {
        name = e.title;
        break;
      }
    }
  }
  return (name, time);
}
