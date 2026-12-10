import 'package:flutter/material.dart';

import '../content/models.dart';
import '../content/store.dart';
import '../screens/module_screen.dart' show EntryScreen, entryHeaderImage;
import 'tokens.dart';
import 'widgets.dart';

/// شاشة الوحدة بالتصميم الجديد: هيدر واضح للوحدة، بحث لو الوحدة بتبحث،
/// شرايط أقسام بتنقلك للقسم، وكروت للعناصر فيها ترتيبها وحالتها.
/// نفس بيانات الشاشة القديمة بالظبط: نفس الأقسام، نفس النصوص، ونفس الوجهة.
class NxModuleScreen extends StatefulWidget {
  final ContentModule module;

  /// الضغط على عنصر: لو مفيش callback بيفتح EntryScreen زي القديمة.
  final ValueChanged<ContentEntry>? onEntry;

  /// حالة جاهزة للعرض والرندر؛ لو null بتتقرأ من ContentStore زي التطبيق.
  final String? lastEntryId;
  final Set<String>? bookmarked;
  final Map<String, double>? progress;
  final bool showBack;

  const NxModuleScreen({
    super.key,
    required this.module,
    this.onEntry,
    this.lastEntryId,
    this.bookmarked,
    this.progress,
    this.showBack = true,
  });

  @override
  State<NxModuleScreen> createState() => _NxModuleScreenState();
}

class _NxModuleScreenState extends State<NxModuleScreen> {
  final _q = TextEditingController();
  final _scroll = ScrollController();
  final _catKeys = <String, GlobalKey>{};

  @override
  void dispose() {
    _q.dispose();
    _scroll.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String id) => _catKeys.putIfAbsent(id, () => GlobalKey());

  Future<void> _jumpTo(String id) async {
    final ctx = _catKeys[id]?.currentContext;
    if (ctx == null) return;
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    final q = _q.text.trim();
    final visible = m.entries
        .where(
          (e) =>
              q.isEmpty ||
              e.title.contains(q) ||
              (e.subtitle?.contains(q) ?? false),
        )
        .toList();
    final last = widget.lastEntryId ?? ContentStore.lastEntry(m.id);
    final marks = widget.bookmarked ?? ContentStore.bookmarks();
    final hasImages = m.entries.any((e) => entryHeaderImage(e) != null);
    var no = 0;

    return NxScaffold(
      title: m.title,
      showBack: widget.showBack,
      child: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 28),
        children: [
          _Hero(module: m),
          if (m.searchable) ...[
            const SizedBox(height: 14),
            _SearchField(controller: _q, onChanged: (_) => setState(() {})),
          ],
          if (m.categories.length > 1 && visible.isNotEmpty) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.zero,
                children: [
                  for (final c in m.categories)
                    if (visible.any((e) => e.category == c.id))
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: _CategoryChip(
                          label: c.title,
                          onTap: () => _jumpTo(c.id),
                        ),
                      ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (m.entries.isEmpty) ...[
            for (final c in m.categories)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: NxGlassCard(
                  padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.title,
                          style: Nx.h2.copyWith(fontSize: 15),
                        ),
                      ),
                      Text(
                        'قيد التوثيق',
                        style: Nx.uiSmall.copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            _StateNote(module: m),
          ] else
            for (final category in m.categories)
              if (visible.any((e) => e.category == category.id)) ...[
                _CategoryHeading(
                  key: _keyFor(category.id),
                  title: category.title,
                  count: visible.where((e) => e.category == category.id).length,
                ),
                const SizedBox(height: 10),
                for (final e in visible.where(
                  (entry) => entry.category == category.id,
                )) ...[
                  _EntryCard(
                    no: ++no,
                    entry: e,
                    thumb: hasImages,
                    last: e.id == last,
                    marked: marks.contains(e.id),
                    progress:
                        (widget.progress?[e.id]) ?? ContentStore.progress(e.id),
                    onTap: () => (widget.onEntry ?? _openEntry)(e),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
              ],
          if (m.entries.isNotEmpty && visible.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 30,
                    color: Nx.ink.withValues(alpha: 0.35),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'مفيش نتائج في القسم ده',
                    style: Nx.uiSmall.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _openEntry(ContentEntry e) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EntryScreen(entry: e)),
    );
  }
}

/// هيدر الوحدة: أيقونتها واسمها ووصفها وعدد الأقسام والعناصر.
class _Hero extends StatelessWidget {
  final ContentModule module;
  const _Hero({required this.module});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      radius: Nx.rCardBig,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Nx.cyan.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Nx.cyan.withValues(alpha: 0.24),
                width: 0.9,
              ),
            ),
            alignment: Alignment.center,
            child: Icon(module.icon, color: Nx.cyan, size: 27),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  module.subtitle,
                  style: Nx.ui.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _Stat(value: '${module.categories.length}', label: 'أقسام'),
                    _Stat(value: '${module.entries.length}', label: 'عناصر'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.12),
        width: 0.8,
      ),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Nx.digits(
          value,
          style: Nx.uiSmall.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Nx.cyan,
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: Nx.uiSmall.copyWith(fontSize: 10.5)),
      ],
    ),
  );
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      radius: Nx.rBtn,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 19, color: Nx.cyan),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: Nx.ui.copyWith(fontSize: 13.5),
              cursorColor: Nx.cyan,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'بحث',
                hintStyle: Nx.uiSmall.copyWith(fontSize: 13),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _CategoryChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(11),
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: Nx.cyan.withValues(alpha: 0.22), width: 0.8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.none,
          color: Nx.ink70,
        ),
      ),
    ),
  );
}

/// عنوان قسم: شريط سماوي، اسم القسم، وعدد عناصره.
class _CategoryHeading extends StatelessWidget {
  final String title;
  final int count;
  const _CategoryHeading({super.key, required this.title, required this.count});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 3,
        height: 17,
        decoration: BoxDecoration(
          color: Nx.cyan,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      const SizedBox(width: 9),
      Expanded(
        child: Text(
          title,
          style: Nx.ui.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Nx.ink70,
          ),
        ),
      ),
      Nx.digits(
        '$count',
        style: Nx.uiSmall.copyWith(fontSize: 11, color: Nx.ink45),
      ),
    ],
  );
}

/// كارت العنصر: رقمه في الوحدة، صورته لو ليه، اسمه ووصفه، وحالته.
class _EntryCard extends StatelessWidget {
  final int no;
  final ContentEntry entry;

  /// الوحدة اللي فيها صور: الكارت بياخد صورة العنصر؛ اللي مفيهاش صور
  /// بيمشي بالرقم والاسم من غير مربّع رمادي متكرر.
  final bool thumb;
  final bool last;
  final bool marked;
  final double progress;
  final VoidCallback onTap;
  const _EntryCard({
    required this.no,
    required this.entry,
    required this.thumb,
    required this.last,
    required this.marked,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final img = entryHeaderImage(entry);
    return NxGlassCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Nx.digits(
              '$no'.padLeft(2, '0'),
              style: Nx.uiSmall.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: Nx.cyan.withValues(alpha: 0.75),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (img != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(img, width: 52, height: 52, fit: BoxFit.cover),
            ),
            const SizedBox(width: 12),
          ] else if (thumb) ...[
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.10),
                  width: 0.8,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.article_rounded, size: 22, color: Nx.ink45),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 7,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      entry.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Nx.ui.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    if (last) _Chip('آخر ما فتحت', filled: true),
                    if (!entry.hasText) _Chip('قيد التوثيق'),
                  ],
                ),
                if ((entry.subtitle ?? '').isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    entry.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Nx.uiSmall,
                  ),
                ],
                if (progress > 0) ...[
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 3,
                      backgroundColor: Colors.white.withValues(alpha: 0.10),
                      valueColor: const AlwaysStoppedAnimation<Color>(Nx.cyan),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (marked)
            Padding(
              padding: const EdgeInsets.only(right: 8, left: 2),
              child: Icon(
                Icons.bookmark_rounded,
                size: 16,
                color: Nx.cyan.withValues(alpha: 0.85),
              ),
            ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool filled;
  const _Chip(this.text, {this.filled = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: filled ? Nx.cyan.withValues(alpha: 0.18) : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      border: Border.all(
        color: Nx.cyan.withValues(alpha: filled ? 0.30 : 0.22),
        width: 0.8,
      ),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 9.5,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: filled ? Nx.cyan : Nx.ink45,
      ),
    ),
  );
}

/// نص الحالة لما الوحدة لسه من غير محتوى — نفس نص الشاشة القديمة.
class _StateNote extends StatelessWidget {
  final ContentModule module;
  const _StateNote({required this.module});

  @override
  Widget build(BuildContext context) {
    final text =
        'الهيكل والأقسام جاهزة. المحتوى: غير متوفر حاليًا، لأن كل نص لازم يتضاف بعد التوثيق.\n'
        'البحث: ${module.searchable ? 'هيشتغل أول ما تتضاف النصوص' : 'مش مطلوب في هذا القسم'}.\n'
        'الصوت: لسه مفيش تسجيلات مضافة لهذا القسم.';
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 2, 14, 2),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: Nx.cyan.withValues(alpha: 0.8), width: 2.5),
        ),
      ),
      child: Text(
        text,
        style: Nx.uiSmall.copyWith(fontSize: 12, height: 1.8, color: Nx.ink70),
      ),
    );
  }
}
