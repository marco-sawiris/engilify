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
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF)))),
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
    final bg = AppState.baseBg();
    final fg = textOn(bg);
    final m = ContentRegistry.byId('agpeya');
    final q = _q.text.trim();
    final list = m.entries.where((e) => q.isEmpty || e.title.contains(q) || (e.subtitle ?? '').contains(q)).toList();
    final last = ContentStore.lastEntry('agpeya');
    final (byEntry, extra) = _filesFor();
    final showExtra = q.isEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFF030711),
      body: SafeArea(
        child: Column(
          children: [
            TopBar(title: 'الأجبية', color: fg),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < readers.length; i++)
                        Expanded(
                          child: ReaderCircle(
                            name: readers[i].name,
                            image: readers[i].image,
                            selected: i == _sel,
                            onTap: () => setState(() => _sel = i),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _q,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(color: fg, fontSize: 14),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'ابحث في الصلوات',
                      hintStyle: TextStyle(color: fg.withValues(alpha: 0.5)),
                      prefixIcon: Icon(Icons.search, color: fg.withValues(alpha: 0.6), size: 20),
                      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0x3D267AFF))),
                      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: cyan)),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('الصلوات بصوت ${readers[_sel].name}',
                      style: const TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  for (final e in list)
                    _flatRow(
                      child: InkWell(
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e)));
                          if (mounted) setState(() {});
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(children: [
                            const Icon(Icons.chevron_left, color: cyan, size: 22),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(e.title, style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700)),
                                if (e.subtitle != null) Text(e.subtitle!, style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12)),
                                if (e.id == last) const Text('آخر ما فتحت', style: TextStyle(color: cyan, fontSize: 11)),
                              ]),
                            ),
                            if (byEntry[e.id] != null) _audioControls(byEntry[e.id]!, fg),
                          ]),
                        ),
                      ),
                    ),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Text('مفيش نتيجة', style: TextStyle(color: fg.withValues(alpha: 0.6))),
                    ),
                  if (showExtra && extra.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    const Text('تسجيلات أخرى', style: TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
                    for (final f in extra)
                      _flatRow(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(children: [
                            _audioControls(f.$1, fg),
                            const Spacer(),
                            Text(f.$2, style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w600)),
                          ]),
                        ),
                      ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'نص الأجبية والصوت لسه في مرحلة التوثيق. القايمة والتنقل جاهزين، والنصوص هتتضاف أول ما يتوثق كل نص.',
                    style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 11.5, height: 1.7),
                  ),
                ],
              ),
            ),
          ],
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
    final fg = textOn(AppState.baseBg());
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
                border: Border.all(color: selected ? cyan : const Color(0x3D267AFF), width: selected ? 2 : 1),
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
                maxLines: 3,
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
