import 'package:flutter/material.dart';


import '../agpeya_player.dart';
import '../app_state.dart';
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

  Widget _flatRow({required Widget child}) => Container(
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x3D267AFF)))),
        child: child,
      );

  @override
  void dispose() {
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
    final (byEntry, extra, combined) = _filesFor();
    _p.links = byEntry;
    _p.readerName = readers[_sel].name;
    final showExtra = q.isEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFF030711),
      body: SectionBackdrop(
          asset: kAgpeyaSectionBg,
          // الأيقونة واضحة أوي ورا القايمة، فبنخفّفها ببلور خفيف وتغميق أهدى من
          // شاشة الكتاب المقدس — تفضل باينة كخلفية والقوايم هي الواضحة.
          blur: 4,
          veil: const Color(0x1F030711),
          scrim: const [Color(0xC4030711), Color(0x99030711), Color(0xAD030711), Color(0xE6030711)],
          child: SafeArea(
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
                  GlassCard(
                    radius: appControlRadius,
                    strength: 0.55,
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
                                if (combined.contains(e.id) && kAgpeyaCombinedNote[e.id] != null)
                                  Text(kAgpeyaCombinedNote[e.id]!,
                                      style: TextStyle(color: cyan.withValues(alpha: 0.8), fontSize: 11)),
                                if (e.id == last) const Text('آخر ما فتحت', style: TextStyle(color: cyan, fontSize: 11)),
                              ]),
                            ),
                            if (byEntry[e.id] != null) _audioControls(byEntry[e.id]!, fg, e.id, e.title),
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
                            _audioControls(f.$1, fg, '', f.$2),
                            const Spacer(),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_combinedLabel[f.$2] ?? f.$2,
                                      textAlign: TextAlign.right,
                                      style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w600)),
                                  if (_combinedNote[f.$2] != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(_combinedNote[f.$2]!,
                                          textAlign: TextAlign.right,
                                          style: TextStyle(color: fg.withValues(alpha: 0.6), fontSize: 11)),
                                    ),
                                ],
                              ),
                            ),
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
                color: navy,
                border: Border.all(color: selected ? cyan : Colors.white24, width: selected ? 2.5 : 1.2),
                boxShadow: selected ? [BoxShadow(color: cyan.withValues(alpha: 0.35), blurRadius: 16)] : null,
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
