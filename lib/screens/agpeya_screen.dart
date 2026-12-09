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
    return Row(mainAxisSize: MainAxisSize.min, children: [
      ValueListenableBuilder<double?>(
        valueListenable: OfflineStore.progressOf(url),
        builder: (_, p, __) => p != null
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('${(p * 100).round()}%',
                    style: TextStyle(color: cyan, fontSize: 12, fontWeight: FontWeight.w700)))
            : _have.contains(url)
                ? IconButton(
                    tooltip: 'متشال من الجهاز',
                    icon: Icon(Icons.download_done_rounded, color: cyan.withValues(alpha: 0.85), size: 22),
                    onPressed: () async {
                      await OfflineStore.delete(url);
                      if (mounted) setState(() => _have.remove(url));
                    })
                : IconButton(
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
            return IconButton(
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
                padding: const EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 30),
                children: [
                  _heroCard(fg, list.length),
                  const SizedBox(height: 22),
                  _readersHeader(fg),
                  const SizedBox(height: 12),
                  _readersRow(),
                  const SizedBox(height: 20),
                  GlassCard(
                    radius: 17,
                    strength: 0.48,
                    fill: 0.65,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1),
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
                            : IconButton(
                                tooltip: 'مسح البحث',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(width: 34, height: 34),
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

  // ===== كارت التعريف: أيقونة + وصف + عدد الصلوات =====
  Widget _heroCard(Color fg, int count) => GlassCard(
        radius: 24,
        strength: 0.62,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
        child: Row(children: [
          Container(
            width: 54,
            height: 62,
            decoration: BoxDecoration(
              color: cyan.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: cyan.withValues(alpha: 0.24)),
            ),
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

  Widget _readersRow() => SizedBox(
        height: 96,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.only(end: 2, bottom: 4),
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
      child: GlassCard(
        radius: 18,
        strength: isNow ? 1.0 : 0.55,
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
                decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(2)),
              ),
            ),
          Material(
            color: Colors.transparent,
            child: InkWell(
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
                      border: Border.all(
                          color: isNow ? cyan : Colors.white24,
                          width: isNow ? 1.8 : 1.1),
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
                            decoration: BoxDecoration(
                              color: cyan.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(100),
                              border: Border.all(color: cyan.withValues(alpha: 0.5)),
                            ),
                            child: const Text('دلوقتي',
                                style: TextStyle(
                                    color: cyan, fontSize: 9.5, fontWeight: FontWeight.w800)),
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
    );
  }

  /// تسجيل مش تابع لصلاة معيّنة (مقدمة، ملف مجمّع): أزرار الصوت الأول وبعدها الاسم.
  Widget _extraCard(Color fg, (String, String) f) {
    final note = _combinedNote[f.$2];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        radius: 16,
        strength: 0.42,
        fill: 0.6,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
  final VoidCallback onTap;
  const ReaderCircle({super.key, required this.name, this.image, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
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
