import 'package:flutter/material.dart';

import '../app_state.dart';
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
    _Reader('القمص برسوم إسحاق', 'assets/img/reader_barsoum.jpg'),
    _Reader('بولس ملاك', 'assets/img/reader_boles.jpg'),
    _Reader('عادل ماهر', 'assets/img/reader_adel.jpg'),
    _Reader('فريق أبو فام', 'assets/img/reader_abofam.jpg'),
    _Reader('جرجس فلتاؤس'),
    _Reader('ساتر ميخائيل', 'assets/img/reader_sater.jpg'),
  ];
  int _sel = 0;
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final m = ContentRegistry.byId('agpeya');
    final q = _q.text.trim();
    final list = m.entries.where((e) => q.isEmpty || e.title.contains(q) || (e.subtitle ?? '').contains(q)).toList();
    final last = ContentStore.lastEntry('agpeya');
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'الأجبية', color: fg),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(appScreenGutter, 4, appScreenGutter, 28),
                  children: [
                    Text('اختر القارئ', style: TextStyle(color: cyan, fontSize: 12.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 22),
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
                          prefixIcon: Icon(Icons.search, color: cyan, size: 20),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 13),
                        ),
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
                      'نص الأجبية والصوت لسه في مرحلة التوثيق. القايمة والتنقل جاهزين، والنصوص هتتضاف أول ما يبقى لكل نص مصدر موثّق.',
                      style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 11.5, height: 1.7),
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
        width: 96,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: navy,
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
