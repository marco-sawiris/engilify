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
  static const _categoryOrder = ['hours', 'night', 'other'];
  int _sel = 0;
  final _q = TextEditingController();
  @override
  void dispose() { _q.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    final module = ContentRegistry.byId('agpeya');
    final query = _q.text.trim();
    final entries = module.entries.where((e) => query.isEmpty || e.title.contains(query) || (e.subtitle ?? '').contains(query)).toList();
    final last = ContentStore.lastEntry('agpeya');
    return Scaffold(
      body: BgBackdrop(bg: bg, child: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 4), child: TopBar(title: 'الأجبية', color: fg)),
        Expanded(child: ListView(padding: EdgeInsets.fromLTRB(appScreenGutter, 8, appScreenGutter, 30), children: [
          GlassCard(radius: 24, strength: 0.62, padding: const EdgeInsets.fromLTRB(18, 18, 18, 17), child: Row(children: [
            Container(width: 54, height: 62, decoration: BoxDecoration(color: cyan.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(17), border: Border.all(color: cyan.withValues(alpha: 0.24))), child: const Icon(Icons.menu_book_rounded, color: cyan, size: 27)),
            const SizedBox(width: 15),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('صلوات السواعي', style: TextStyle(color: fg, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 5),
              Text('صلوات الكنيسة اليومية من باكر حتى صلاة النوم', style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 11.5, height: 1.55)),
              const SizedBox(height: 9),
              Row(children: [const Icon(Icons.schedule_rounded, color: cyan, size: 14), const SizedBox(width: 5), Text('${entries.length} صلاة في القائمة', style: const TextStyle(color: cyan, fontSize: 10.5, fontWeight: FontWeight.w700))]),
            ])),
          ])),
          const SizedBox(height: 22),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('اختار الراوي', style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text('استمع للصلوات بصوتك المفضل', style: TextStyle(color: fg.withValues(alpha: 0.52), fontSize: 11))])), Text('${readers.length} قرّاء', style: TextStyle(color: fg.withValues(alpha: 0.48), fontSize: 10.5))]),
          const SizedBox(height: 12),
          SizedBox(height: 126, child: ListView.separated(scrollDirection: Axis.horizontal, padding: const EdgeInsetsDirectional.only(end: 2, bottom: 4), itemCount: readers.length, separatorBuilder: (_, __) => const SizedBox(width: 10), itemBuilder: (context, i) => ReaderCircle(name: readers[i].name, image: readers[i].image, selected: i == _sel, onTap: () => setState(() => _sel = i)))),
          const SizedBox(height: 20),
          GlassCard(radius: 17, strength: 0.48, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1), child: TextField(controller: _q, onChanged: (_) => setState(() {}), textInputAction: TextInputAction.search, style: TextStyle(color: fg, fontSize: 13.5), decoration: InputDecoration(isDense: true, hintText: 'ابحث في صلوات الأجبية', hintStyle: TextStyle(color: fg.withValues(alpha: 0.43), fontSize: 12.5), prefixIcon: const Icon(Icons.search_rounded, color: cyan, size: 20), suffixIcon: _q.text.isEmpty ? null : IconButton(tooltip: 'مسح البحث', onPressed: () { _q.clear(); setState(() {}); }, icon: Icon(Icons.close_rounded, color: fg.withValues(alpha: 0.6), size: 18)), border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 14)))),
          const SizedBox(height: 22),
          Row(children: [Expanded(child: Text('صلوات الأجبية', style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w800))), Text('${entries.length} صلاة', style: const TextStyle(color: cyan, fontSize: 11.5, fontWeight: FontWeight.w700))]),
          const SizedBox(height: 5),
          Text('الصلوات بصوت ${readers[_sel].name}', style: TextStyle(color: fg.withValues(alpha: 0.56), fontSize: 12)),
          const SizedBox(height: 15),
          for (final categoryId in _categoryOrder) if (entries.any((e) => e.category == categoryId)) ...[
            Padding(padding: const EdgeInsetsDirectional.only(start: 2, end: 2, top: 3), child: Row(children: [Container(width: 3, height: 17, decoration: BoxDecoration(color: cyan, borderRadius: BorderRadius.circular(4))), const SizedBox(width: 9), Expanded(child: Text(module.categories.firstWhere((c) => c.id == categoryId).title, style: TextStyle(color: fg.withValues(alpha: 0.88), fontSize: 13, fontWeight: FontWeight.w800))), Text('${entries.where((e) => e.category == categoryId).length}', style: TextStyle(color: fg.withValues(alpha: 0.42), fontSize: 11))])),
            const SizedBox(height: 10),
            for (final entry in entries.where((e) => e.category == categoryId)) AnimatedSwitcher(duration: const Duration(milliseconds: 200), child: EntryRow(key: ValueKey(entry.id), entry: entry, last: entry.id == last, onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => EntryScreen(entry: entry))); if (mounted) setState(() {}); })),
            const SizedBox(height: 10),
          ],
          if (entries.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 34), child: Column(children: [Icon(Icons.search_off_rounded, color: fg.withValues(alpha: 0.35), size: 34), const SizedBox(height: 10), Text('مفيش نتيجة للبحث ده', style: TextStyle(color: fg.withValues(alpha: 0.65), fontSize: 13))])),
          const SizedBox(height: 8),
          GlassCard(radius: 16, strength: 0.35, padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.info_outline_rounded, color: cyan, size: 19), const SizedBox(width: 10), Expanded(child: Text('نصوص الأجبية والتسجيلات الصوتية قيد التوثيق. هتُضاف لما يتأكد مصدر كل نص وحق استخدامه.', style: TextStyle(color: fg.withValues(alpha: 0.62), fontSize: 11.5, height: 1.7)))])),
        ])),
      ]))),
    );
  }
}

class ReaderCircle extends StatelessWidget {
  final String name;
  final String? image;
  final bool selected;
  final VoidCallback onTap;
  const ReaderCircle({super.key, required this.name, this.image, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final fg = textOn(AppState.bgById(AppState.bgId.value));
    return GestureDetector(onTap: onTap, behavior: HitTestBehavior.opaque, child: SizedBox(width: 88, child: Column(children: [
      AnimatedContainer(duration: const Duration(milliseconds: 200), curve: Curves.easeOutCubic, padding: const EdgeInsets.all(3), decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? cyan.withValues(alpha: 0.12) : Colors.transparent, border: Border.all(color: selected ? cyan.withValues(alpha: 0.95) : glassBorder, width: selected ? 1.7 : 1), boxShadow: selected ? [BoxShadow(color: cyan.withValues(alpha: 0.16), blurRadius: 13, spreadRadius: 1)] : null), child: ClipOval(child: SizedBox(width: 65, height: 65, child: image != null ? Image.asset(image!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _initial()) : _initial()))),
      const SizedBox(height: 8),
      Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: selected ? fg : fg.withValues(alpha: 0.68), fontSize: 10.5, height: 1.35, fontWeight: selected ? FontWeight.w800 : FontWeight.w500)),
      const SizedBox(height: 3),
      AnimatedContainer(duration: const Duration(milliseconds: 180), width: selected ? 15 : 4, height: 3, decoration: BoxDecoration(color: selected ? cyan : Colors.transparent, borderRadius: BorderRadius.circular(4))),
    ])));
  }
  Widget _initial() => ColoredBox(color: glassFill2, child: Center(child: Text(name.replaceFirst('القمص ', '').characters.first, style: TextStyle(color: selected ? cyan : Colors.white70, fontSize: 25, fontWeight: FontWeight.w700))));
}
