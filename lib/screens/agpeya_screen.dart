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

class _AgpeyaScreenState extends State<AgpeyaScreen> {
  static const readers = [
    _Reader('برسوم القمص إسحق', 'assets/img/reader_barsoum.jpg'),
    _Reader('بولس ملاك', 'assets/img/reader_boles.jpg'),
    _Reader('عادل ماهر', 'assets/img/reader_adel.jpg'),
    _Reader('فريق الشهيد العظيم أبو فام', 'assets/img/reader_abofam.jpg'),
    _Reader('جرجس فلتاؤس', 'assets/img/reader_gergis.jpg'),
    _Reader('ساتر ميخائيل', 'assets/img/reader_sater.jpg'),
  ];
  int _sel = 0;
  final _q = TextEditingController();
  final Set<String> _have = {};
  final _p = AgpeyaPlayer.instance;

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
    final on = _p.url.value == url && _p.playing.value;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      ValueListenableBuilder<double?>(
        valueListenable: OfflineStore.progressOf(url),
        builder: (_, p, __) => p != null
            ? Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('${(p * 100).round()}%', style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12)))
            : _have.contains(url)
                ? IconButton(
                    icon: Icon(Icons.download_done_rounded, color: fg.withValues(alpha: 0.7), size: 22),
                    onPressed: () async {
                      await OfflineStore.delete(url);
                      if (mounted) setState(() => _have.remove(url));
                    })
                : IconButton(icon: Icon(Icons.download_rounded, color: fg.withValues(alpha: 0.7), size: 22), onPressed: () => _download(url)),
      ),
      IconButton(
        icon: Icon(on ? Icons.pause_rounded : Icons.play_arrow_rounded, color: cyan, size: 28),
        onPressed: () => _togglePlay(url, entryId, title),
      ),
    ]);
  }

  @override
  void dispose() {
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

  String _nowEntry() {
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
      backgroundColor: const Color(0xFF030711),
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
                padding: const EdgeInsets.fromLTRB(18, 2, 18, 30),
                children: [
                  _readersRow(),
                  const SizedBox(height: 16),
                  GlassCard(
                    radius: appControlRadius,
                    strength: 0.5,
                    fill: 0.65,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    child: TextField(
                      controller: _q,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(color: fg, fontSize: 14),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'ابحث في الصلوات',
                        hintStyle: TextStyle(color: fg.withValues(alpha: 0.5)),
                        prefixIcon: const Icon(Icons.search, color: cyan, size: 20),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final cid in order)
                    if ((grouped[cid] ?? const <ContentEntry>[]).isNotEmpty) ...[
                      _sectionLabel(catTitle[cid] ?? ''),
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
                      padding: const EdgeInsets.only(top: 28),
                      child: Column(children: [
                        Icon(Icons.search_off_rounded, color: fg.withValues(alpha: 0.35), size: 34),
                        const SizedBox(height: 10),
                        Text('مفيش نتيجة', style: TextStyle(color: fg.withValues(alpha: 0.6))),
                      ]),
                    ),
                  if (showExtra && extra.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _sectionLabel('تسجيلات أخرى'),
                    for (final f in extra)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          radius: appControlRadius,
                          strength: 0.45,
                          fill: 0.6,
                          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                          child: Row(children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: navy,
                                border: Border.all(color: Colors.white24, width: 1.2),
                              ),
                              child: const Icon(Icons.graphic_eq_rounded, color: cyan, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_combinedLabel[f.$2] ?? f.$2,
                                      style: TextStyle(color: fg, fontSize: 14.5, fontWeight: FontWeight.w700)),
                                  if (_combinedNote[f.$2] != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 3),
                                      child: Text(_combinedNote[f.$2]!,
                                          style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 11.5)),
                                    ),
                                ],
                              ),
                            ),
                            _audioControls(f.$1, fg, '', f.$2),
                          ]),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      )),
    );
  }

  Widget _header(Color fg, String nowTitle) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 2, 18, 6),
        child: Row(children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: fg, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 2),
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

  Widget _readersRow() => SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          itemCount: readers.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) => ReaderCircle(
            name: readers[i].name,
            image: readers[i].image,
            selected: i == _sel,
            onTap: () => setState(() => _sel = i),
          ),
        ),
      );

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 2),
        child: Row(children: [
          Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        radius: appControlRadius,
        strength: isNow ? 1.0 : 0.45,
        fill: isNow ? 1.0 : 0.6,
        padding: EdgeInsets.zero,
        child: Stack(children: [
          if (isNow)
            PositionedDirectional(
              top: 12,
              bottom: 12,
              start: 0,
              child: Container(
                width: 3,
                decoration: BoxDecoration(
                  color: cyan,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(appControlRadius),
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e)));
              if (mounted) setState(() {});
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
              child: Row(children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: navy,
                    border: Border.all(color: isNow ? cyan : Colors.white24, width: isNow ? 1.8 : 1.1),
                    boxShadow: isNow
                        ? [BoxShadow(color: cyan.withValues(alpha: 0.28), blurRadius: 14)]
                        : null,
                  ),
                  child: ClipOval(
                    child: img == null
                        ? Center(
                            child: Text(
                              e.title.characters.first,
                              style: TextStyle(
                                  color: isNow ? cyan : Colors.white70,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800),
                            ),
                          )
                        : Image.asset(img,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.auto_stories_rounded, color: Colors.white70, size: 22)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: fg, fontSize: 15.5, fontWeight: FontWeight.w800, height: 1.25)),
                    const SizedBox(height: 5),
                    Row(children: [
                      if (isNow) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: cyan.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: cyan.withValues(alpha: 0.5)),
                          ),
                          child: const Text('دلوقتي',
                              style: TextStyle(color: cyan, fontSize: 9.5, fontWeight: FontWeight.w800)),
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
                              style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 12)),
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
                Icon(Icons.chevron_left, color: cyan.withValues(alpha: 0.8), size: 20),
              ]),
            ),
          ),
        ),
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
  final VoidCallback onTap;
  const ReaderCircle({super.key, required this.name, this.image, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.baseBg());
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 70,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: navy,
                border: Border.all(
                    color: selected ? cyan : Colors.white.withValues(alpha: 0.22),
                    width: selected ? 2.2 : 1.1),
                boxShadow: selected
                    ? [BoxShadow(color: cyan.withValues(alpha: 0.32), blurRadius: 16, spreadRadius: 1)]
                    : null,
              ),
              child: ClipOval(
                child: SizedBox.expand(
                  child: image != null
                      ? Image.asset(image!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _initial())
                      : _initial(),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: selected ? Colors.white : fg.withValues(alpha: 0.7),
                    fontSize: 10.5,
                    height: 1.25,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _initial() => Center(
        child: Text(name.replaceFirst('القمص ', '').characters.first,
            style: TextStyle(color: selected ? cyan : Colors.white70, fontSize: 26, fontWeight: FontWeight.w700)),
      );
}
