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

  Widget _audioSection(Color fg) {
    final slug = kAgpeyaReaderSlug[readers[_sel].name];
    final files = slug == null ? const <(String, String)>[] : kAgpeyaFiles[slug]!;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('الاستماع بصوت ${readers[_sel].name}',
          style: TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
      for (final f in files)
        Builder(builder: (_) {
          final url = _url(slug!, f.$1);
          final on = _playingUrl == url && _isPlaying;
          OfflineStore.existing(url).then((x) {
            if (x != null && !_have.contains(url) && mounted) setState(() => _have.add(url));
          });
          return ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: IconButton(
              icon: Icon(on ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, color: cyan, size: 32),
              onPressed: () => _togglePlay(url),
            ),
            title: Text(f.$2, style: TextStyle(color: fg, fontSize: 14, fontWeight: FontWeight.w600)),
            trailing: ValueListenableBuilder<double?>(
              valueListenable: OfflineStore.progressOf(url),
              builder: (_, p, __) => p != null
                  ? Text('${(p * 100).round()}%', style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12))
                  : _have.contains(url)
                      ? IconButton(
                          icon: Icon(Icons.download_done_rounded, color: fg.withValues(alpha: 0.7)),
                          onPressed: () async {
                            await OfflineStore.delete(url);
                            if (mounted) setState(() => _have.remove(url));
                          })
                      : IconButton(
                          icon: Icon(Icons.download_rounded, color: fg.withValues(alpha: 0.7)),
                          onPressed: () => _download(url)),
            ),
          );
        }),
      const SizedBox(height: 10),
    ]);
  }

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
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: PickerGradient(child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'الأجبية', color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 14,
                      children: [
                        for (var i = 0; i < readers.length; i++)
                          ReaderCircle(
                            name: readers[i].name,
                            image: readers[i].image,
                            selected: i == _sel,
                            onTap: () => setState(() => _sel = i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _audioSection(fg),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _q,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(color: fg, fontSize: 14),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'ابحث في الصلوات',
                        hintStyle: TextStyle(color: fg.withValues(alpha: 0.5)),
                        prefixIcon: Icon(Icons.search, color: fg.withValues(alpha: 0.6), size: 20),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: fg.withValues(alpha: 0.2))),
                        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: cyan)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('الصلوات بصوت ${readers[_sel].name}',
                        style: TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    for (final e in list)
                      AnimatedSwitcher(duration: const Duration(milliseconds: 220), child: EntryRow(
                        key: ValueKey(e.id),
                        entry: e,
                        last: e.id == last,
                        onTap: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: e)));
                          if (mounted) setState(() {});
                        },
                      )),
                    if (list.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Text('مفيش نتيجة', style: TextStyle(color: fg.withValues(alpha: 0.6))),
                      ),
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
        )),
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
        width: 96,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF0B1B3A),
                border: Border.all(color: selected ? cyan : Colors.white24, width: selected ? 2.5 : 1.2),
                boxShadow: selected ? [BoxShadow(color: cyan.withValues(alpha: 0.35), blurRadius: 16)] : null,
              ),
              child: ClipOval(
                child: AnimatedScale(
                  scale: selected ? 1.035 : 1.0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: image != null
                      ? Image.asset(image!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _initial())
                      : _initial(),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(name,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: TextStyle(
                    color: selected ? Colors.white : fg.withValues(alpha: 0.75),
                    fontSize: 12,
                    height: 1.35,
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
