import 'package:flutter/material.dart';

import '../app_state.dart';
import '../audio.dart';
import '../hosted_audio.dart';
import '../offline.dart';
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
  ReaderAudio? _audio;
  String? _playingUrl;
  bool _isPlaying = false;
  final Set<String> _have = {};

  String _url(String slug, String n) => '$kAgpeyaBase$slug/$n.opus';

  Future<void> _togglePlay(String url) async {
    final a = _audio ??= ReaderAudio();
    if (_playingUrl == url) {
      if (_isPlaying) {
        await a.pause();
        setState(() => _isPlaying = false);
      } else {
        await a.play();
        setState(() => _isPlaying = true);
      }
      return;
    }
    a.ready = false;
    await a.load(url);
    await a.play();
    a.player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
    });
    if (mounted) setState(() { _playingUrl = url; _isPlaying = true; });
  }

  Future<void> _download(String url) async {
    final ok = await OfflineStore.download(url);
    if (!mounted) return;
    setState(() { if (ok) _have.add(url); });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'اتحمّل للاستماع أوفلاين' : 'فشل التحميل، جرّب تاني')));
  }

  static const _titleToEntry = {
    'باكر': 'agpeya-prime', 'الساعة الثالثة': 'agpeya-terce', 'الساعة السادسة': 'agpeya-sext',
    'الساعة التاسعة': 'agpeya-none', 'الغروب': 'agpeya-vespers', 'النوم': 'agpeya-compline',
    'نصف الليل (الخدمة الأولى)': 'agpeya-night1', 'نصف الليل (الخدمة الثانية)': 'agpeya-night2',
    'نصف الليل (الخدمة الثالثة)': 'agpeya-night3',
  };

  /// ملفات القارئ المختار: entryId -> (url, عنوان) للي ليه صلاة مطابقة، والباقي (مقدمة، ملف مجمّع) لوحده.
  (Map<String, String>, List<(String, String)>) _filesFor() {
    final slug = kAgpeyaReaderSlug[readers[_sel].name];
    final files = slug == null ? const <(String, String)>[] : kAgpeyaFiles[slug]!;
    final byEntry = <String, String>{};
    final extra = <(String, String)>[];
    for (final f in files) {
      final id = _titleToEntry[f.$2];
      final url = _url(slug!, f.$1);
      if (id != null) { byEntry[id] = url; } else { extra.add((url, f.$2)); }
    }
    return (byEntry, extra);
  }

  Widget _audioControls(String url, Color fg) {
    OfflineStore.existing(url).then((x) {
      if (x != null && !_have.contains(url) && mounted) setState(() => _have.add(url));
    });
    final on = _playingUrl == url && _isPlaying;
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
        onPressed: () => _togglePlay(url),
      ),
    ]);
  }

  Widget _flatRow({required Widget child}) => Container(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: cyan.withValues(alpha: 0.18)))),
        child: child,
      );

  @override
  void dispose() {
    _audio?.dispose();
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final module = ContentRegistry.byId('agpeya');
    final query = _q.text.trim();
    final entries = module.entries.where((e) => query.isEmpty || e.title.contains(query) || (e.subtitle ?? '').contains(query)).toList();
    final last = ContentStore.lastEntry('agpeya');
    final (byEntry, extra) = _filesFor();
    final categories = module.categories;
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 4),
                child: TopBar(title: 'الأجبية', color: fg),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 30),
                  children: [
                    GlassCard(
                      radius: 24,
                      strength: 0.62,
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
                      child: Row(
                        children: [
                          Container(
                            width: 54, height: 62,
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
                                Text('صلوات السواعي', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w800)),
                                const SizedBox(height: 5),
                                Text('صلوات الكنيسة اليومية من باكر حتى صلاة النوم', style: TextStyle(color: fg.withValues(alpha: 0.65), fontFamily: 'Cairo', fontSize: 11.5, height: 1.55)),
                                const SizedBox(height: 9),
                                Row(children: [
                                  const Icon(Icons.schedule_rounded, color: cyan, size: 14),
                                  const SizedBox(width: 5),
                                  Text('${entries.length} صلاة في القائمة', style: const TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700)),
                                ]),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('اختار الراوي', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text('استمع للصلوات بصوتك المفضل', style: TextStyle(color: fg.withValues(alpha: 0.52), fontFamily: 'Cairo', fontSize: 11)),
                        ])),
                        Text('${readers.length} قرّاء', style: TextStyle(color: fg.withValues(alpha: 0.48), fontFamily: 'Cairo', fontSize: 10.5)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 126,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsetsDirectional.only(end: 2, bottom: 4),
                        itemCount: readers.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, i) => ReaderCircle(
                          name: readers[i].name,
                          image: readers[i].image,
                          selected: i == _sel,
                          onTap: () => setState(() => _sel = i),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GlassCard(
                      radius: 17,
                      strength: 0.48,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1),
                      child: TextField(
                        controller: _q,
                        onChanged: (_) => setState(() {}),
                        textInputAction: TextInputAction.search,
                        style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 13.5),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'ابحث في صلوات الأجبية',
                          hintStyle: TextStyle(color: fg.withValues(alpha: 0.43), fontFamily: 'Cairo', fontSize: 12.5),
                          prefixIcon: const Icon(Icons.search_rounded, color: cyan, size: 20),
                          suffixIcon: _q.text.isEmpty ? null : IconButton(
                            tooltip: 'مسح البحث',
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
                    Row(children: [
                      Expanded(child: Text('صلوات الأجبية', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w800))),
                      Text('${entries.length} صلاة', style: const TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 5),
                    Text('التسجيلات بصوت ${readers[_sel].name}', style: TextStyle(color: fg.withValues(alpha: 0.56), fontFamily: 'Cairo', fontSize: 12)),
                    const SizedBox(height: 15),
                    for (final category in categories)
                      if (entries.any((e) => e.category == category.id)) ...[
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 2, end: 2, top: 3),
                          child: Row(children: [
                            Container(width: 3, height: 17, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))),
                            const SizedBox(width: 9),
                            Expanded(child: Text(category.title, style: TextStyle(color: fg.withValues(alpha: 0.88), fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w800))),
                            Text('${entries.where((e) => e.category == category.id).length}', style: TextStyle(color: fg.withValues(alpha: 0.42), fontFamily: 'Cairo', fontSize: 11)),
                          ]),
                        ),
                        const SizedBox(height: 10),
                        for (final entry in entries.where((e) => e.category == category.id))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: GlassCard(
                              radius: 18,
                              strength: 0.55,
                              padding: const EdgeInsetsDirectional.fromSTEB(14, 9, 8, 9),
                              child: Row(children: [
                                Expanded(
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () async {
                                      await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: entry)));
                                      if (mounted) setState(() {});
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 5),
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text(entry.title, style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 14.5, fontWeight: FontWeight.w700)),
                                        if (entry.subtitle != null) Text(entry.subtitle!, style: TextStyle(color: fg.withValues(alpha: 0.55), fontFamily: 'Cairo', fontSize: 11.5)),
                                        if (entry.id == last) const Text('آخر ما فتحت', style: TextStyle(color: cyan, fontFamily: 'Cairo', fontSize: 10.5, fontWeight: FontWeight.w700)),
                                      ]),
                                    ),
                                  ),
                                ),
                                if (ContentStore.isMarked(entry.id)) const Padding(padding: EdgeInsetsDirectional.only(start: 4), child: Icon(Icons.bookmark_rounded, color: cyan, size: 17)),
                                if (byEntry[entry.id] != null) _audioControls(byEntry[entry.id]!, fg),
                                const Icon(Icons.chevron_left_rounded, color: cyan, size: 20),
                              ]),
                            ),
                          ),
                      ],
                    if (entries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 34),
                        child: Column(children: [
                          Icon(Icons.search_off_rounded, color: fg.withValues(alpha: 0.35), size: 34),
                          const SizedBox(height: 10),
                          Text('مفيش نتيجة للبحث ده', style: TextStyle(color: fg.withValues(alpha: 0.65), fontFamily: 'Cairo', fontSize: 13)),
                        ]),
                      ),
                    if (query.isEmpty && extra.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.library_music_rounded, color: cyan, size: 18),
                        const SizedBox(width: 8),
                        Text('تسجيلات أخرى', style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 10),
                      for (final file in extra)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GlassCard(
                            radius: 16,
                            strength: 0.42,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            child: Row(children: [
                              _audioControls(file.$1, fg),
                              const SizedBox(width: 8),
                              Expanded(child: Text(file.$2, textAlign: TextAlign.end, style: TextStyle(color: fg, fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600))),
                            ]),
                          ),
                        ),
                    ],
                    const SizedBox(height: 12),
                    GlassCard(
                      radius: 16,
                      strength: 0.35,
                      padding: const EdgeInsets.all(14),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.info_outline_rounded, color: cyan, size: 19),
                        const SizedBox(width: 10),
                        Expanded(child: Text('نص الأجبية والصوت لسه في مرحلة التوثيق. القايمة والتنقل جاهزين، والنصوص هتتضاف أول ما يتوثق كل نص.', style: TextStyle(color: fg.withValues(alpha: 0.62), fontFamily: 'Cairo', fontSize: 11.5, height: 1.7))),
                      ]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0B1B3A),
                border: Border.all(color: selected ? cyan : cyan.withValues(alpha: 0.18), width: selected ? 2 : 1),
              ),
              child: ClipOval(
                child: SizedBox.expand(child: image != null
                      ? Image.asset(image!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _initial())
                      : _initial(),),
              ),
            ),
            const SizedBox(height: 5),
            Text(name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: selected ? Colors.white : fg.withValues(alpha: 0.75),
                    fontSize: 10,
                    height: 1.25,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _initial() => Center(
        child: Text(name.replaceFirst('القمص ', '').characters.first,
            style: TextStyle(color: selected ? cyan : Colors.white70, fontSize: 28, fontWeight: FontWeight.w700)),
      );
}
