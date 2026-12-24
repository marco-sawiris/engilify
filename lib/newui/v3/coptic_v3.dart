import 'package:flutter/material.dart';

import 'v3.dart';

/// السنكسار: سير القديسين في اليوم القبطي، بتذكارات اليوم الحقيقية.
class V3Synaxarium extends StatelessWidget {
  final String datePill;
  final List<String> memorials;
  final List<(String, String)> entries; // (العنوان، النص)
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Synaxarium({
    super.key,
    this.datePill = '',
    this.memorials = const [],
    this.entries = const [],
    this.navActive = 4,
    this.onNav,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    Icon(Icons.chevron_left_rounded, size: 26, color: V3.cyan),
                    const Spacer(),
                    V3PillHead(
                      title: 'السنكسار',
                      sub: datePill.isEmpty ? null : western(datePill),
                    ),
                    const Spacer(),
                    Icon(Icons.search_rounded, size: 21, color: V3.cyan),
                  ]),
                  const SizedBox(height: 14),
                  if (memorials.isNotEmpty)
                    V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3.card(strong: true),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Icon(Icons.auto_stories_rounded, size: 16, color: V3.cyan),
                          const SizedBox(width: 6),
                          Text('تذكارات النهاردة', style: V3.ui(12.5, FontWeight.w700, V3.ink)),
                          const Spacer(),
                          V3ClaudeChip(arCount(
                              memorials.length, 'تذكار واحد', 'تذكاران', 'تذكارات', 'تذكارًا')),
                        ]),
                        const SizedBox(height: 8),
                        for (final m in memorials) ...[
                          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 4, left: 8),
                              child: Icon(Icons.circle, size: 5, color: V3.cyan),
                            ),
                            Expanded(
                              child: Text(western(m),
                                  style: V3.ui(11.5, FontWeight.w600, V3.ink, h: 1.7)),
                            ),
                          ]),
                          const SizedBox(height: 4),
                        ],
                      ]),
                    ),
                  const SizedBox(height: 12),
                  for (final e in entries) ...[
                    V3ListRow(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      pressed: false,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(
                            child: Text(western(e.$1),
                                style: V3.ui(13, FontWeight.w700, V3.ink)),
                          ),
                          Icon(Icons.chevron_right_rounded, size: 18, color: V3.ink3),
                        ]),
                        const SizedBox(height: 8),
                        Text(western(e.$2),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: V3.ui(11, FontWeight.w500, V3.ink2, h: 1.85)),
                      ]),
                    ),
                    const SizedBox(height: 8),
                  ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// التفاسير: شروح الآباء لإصحاح واحد.
class V3Commentary extends StatelessWidget {
  final String ref;
  final String author;
  /// (رقم الآية، النص)
  final List<(int, String)> segments;
  // التفسير بيتفتح من القارئ، فبياخد تاب «الكتاب» مش «المزيد».
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Commentary({
    super.key,
    this.ref = '',
    this.author = '',
    this.segments = const [],
    this.navActive = 1,
    this.onNav,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    Icon(Icons.chevron_left_rounded, size: 26, color: V3.cyan),
                    const Spacer(),
                    V3PillHead(title: 'التفسير', sub: western(ref)),
                    const Spacer(),
                    const SizedBox(width: 26),
                  ]),
                  const SizedBox(height: 14),
                  if (author.isNotEmpty)
                    V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      decoration: V3.card(strong: true),
                      child: Row(children: [
                        V3BareIcon(
                          box: 34,
                          child: Icon(Icons.menu_book_rounded, size: V3.h(24), color: V3.cyan),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(western(author),
                              style: V3.ui(12, FontWeight.w700, V3.ink, h: 1.5)),
                        ),
                        V3PlainTag(
                            arCount(segments.length, 'آية', 'آيتان', 'آيات', 'آية')),
                      ]),
                    ),
                  const SizedBox(height: 12),
                  for (final s in segments) ...[
                    V3ListRow(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      pressed: false,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: V3.cyan.withValues(alpha: 0.12),
                              border: Border.all(color: V3.cyan.withValues(alpha: 0.40)),
                            ),
                            child: Text(
                                s.$1 > 0 ? 'آية ${isolateDigits('${s.$1}')}' : 'مقدمة',
                                style: V3.ui(10, FontWeight.w700, V3.cyan)),
                          ),
                          const Spacer(),
                          Icon(Icons.chevron_right_rounded, size: 18, color: V3.ink3),
                        ]),
                        const SizedBox(height: 8),
                        Text(western(s.$2),
                            maxLines: 5,
                            overflow: TextOverflow.ellipsis,
                            style: V3.ui(11.5, FontWeight.w500, V3.ink2, h: 1.9)),
                      ]),
                    ),
                    const SizedBox(height: 8),
                  ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// التقويم القبطي بواجهة v3: تاريخ اليوم بالقبطي + الأعياد والمناسبات الجاية.
class V3Calendar extends StatelessWidget {
  final String copticDate;
  final String gregorianLine;
  final List<(String, String, String)> feasts; // (الاسم، التاريخ القبطي، اليوم)
  final VoidCallback? onBack;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Calendar({
    super.key,
    this.copticDate = '',
    this.gregorianLine = '',
    this.feasts = const [],
    this.onBack,
    this.navActive = 4,
    this.onNav,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    V3PillHead(title: 'التقويم القبطي', sub: 'تاريخ اليوم والمناسبات'),
                    const Spacer(),
                    const SizedBox(width: 34),
                  ]),
                  const SizedBox(height: 14),
                  V3GlassBox(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                    decoration: V3.card(strong: true),
                    child: Column(children: [
                      Text(copticDate, style: V3.ui(26, FontWeight.w800, V3.ink)),
                      const SizedBox(height: 6),
                      Text(gregorianLine, style: V3.ui(12, FontWeight.w500, V3.ink2)),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Text('الأعياد والمناسبات الجاية',
                      style: V3.ui(13, FontWeight.w700, V3.ink)),
                  const SizedBox(height: 8),
                  // صفوف الأعياد كلها بأنيميشن واحد: كان كل صف ليه V3Enter
                  // لوحده، وأول صف كان بيتصوّر وهو نص شفاف فبان لونه باهت
                  // (ماركو ٢١/١٢). دلوقتي بتظهر مع بعض.
                  V3Enter(
                    index: 3,
                    child: Column(children: [
                  for (final f in feasts) ...[
                    V3ListRow(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      pressed: false,
                      child: Row(children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                              color: V3.cyan, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        // اسم العيد والتاريخ على سطر واحد بمسافة بينهم، عشان
                        // ارتفاع البوكس يقل (ماركو ٢١/١٢ — نفس المزامير).
                        Expanded(
                          child: Row(children: [
                            Flexible(
                              child: Text(f.$1,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: V3.ui(13, FontWeight.w700, V3.ink)),
                            ),
                            const SizedBox(width: 8),
                            Text('${f.$2}  ·  ${f.$3}',
                                maxLines: 1,
                                style: V3.ui(11, FontWeight.w500, V3.ink2)),
                          ]),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 8),
                  ],
                    ]),
                  ),
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}

/// القطمارس بواجهة v3: قراءات اليوم مقسّمة على الخدمات + تذكارات السنكسار.
class V3Katameros extends StatelessWidget {
  /// (اسم الخدمة، [(نوع القراءة، المرجع، النص أو '')])
  final List<(String, List<(String, String, String)>)> services;
  final List<String> memorials;
  final String sub;
  final void Function(String ref)? onReading;
  final VoidCallback? onBack;
  final int navActive;
  final ValueChanged<int>? onNav;
  const V3Katameros({
    super.key,
    this.services = const [],
    this.memorials = const [],
    this.sub = '',
    this.onReading,
    this.onBack,
    this.navActive = 3,
    this.onNav,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: V3.pageBg,
        body: SafeArea(
          bottom: false,
          child: Column(children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(V3.h(18), V3.h(4), V3.h(18), V3.h(120)),
                children: v3Stagger([
                  Row(children: [
                    V3IconBtn(Icons.chevron_left_rounded, onTap: onBack),
                    const Spacer(),
                    V3PillHead(title: 'قراءات اليوم', sub: sub.isEmpty ? null : western(sub)),
                    const Spacer(),
                    const SizedBox(width: 34),
                  ]),
                  const SizedBox(height: 14),
                  if (services.isEmpty)
                    V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
                      decoration: V3.card(strong: true),
                      child: Text('قراءات اليوم مش متخزنة على الجهاز.',
                          style: V3.ui(12.5, FontWeight.w500, V3.ink2)),
                    ),
                  for (final sv in services) ...[
                    Text(sv.$1, style: V3.ui(13, FontWeight.w700, V3.ink)),
                    const SizedBox(height: 8),
                    V3GlassBox(
                      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                      decoration: V3.card(strong: true),
                      child: Column(children: [
                        for (final r in sv.$2)
                          V3Pressable(
                            glass: false,
                            onTap: onReading == null ? null : () => onReading!(r.$2),
                            builder: (p) => Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                              // صفوف القراءات مسطّحة بخط فاصل، مش شرائح زجاج
                              // (ماركو ٢١/١٢).
                              decoration: V3Claude.row(radius: 8, pressed: p),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                            color: V3.cyan, shape: BoxShape.circle)),
                                    const SizedBox(width: 7),
                                    Text(r.$1,
                                        style: V3.ui(11, FontWeight.w700, V3.cyan)),
                                    const Spacer(),
                                    Text(formatRef(r.$2),
                                        style: V3.ui(11, FontWeight.w600, V3.ink2)),
                                  ]),
                                  if (r.$3.isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(r.$3,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        textDirection: TextDirection.rtl,
                                        style: V3.ui(11.5, FontWeight.w500, V3.ink, h: 1.85)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (memorials.isNotEmpty) ...[
                    Text('السنكسار', style: V3.ui(13, FontWeight.w700, V3.ink)),
                    const SizedBox(height: 8),
                    V3ListRow(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      pressed: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final m in memorials)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(western(m),
                                  style: V3.ui(11, FontWeight.w500, V3.ink2, h: 1.8)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ]),
              ),
            ),
            V3Nav(active: navActive, onPick: onNav),
          ]),
        ),
      ),
    );
  }
}
