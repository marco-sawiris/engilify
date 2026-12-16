import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../content/registry.dart';
import '../feasts.dart';
import '../hosted_audio.dart';
import '../screens/agpeya_screen.dart';
import '../screens/mangalia_screen.dart';
import '../screens/psalmody_screen.dart';
import '../screens/reader_screen.dart';
import '../liquid_glass.dart';
import '../tracks.dart';
import 'about.dart';
import 'bible_books.dart';
import 'progress_screen.dart';
import 'reader_card.dart';
import 'scroll_icon.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'statistics.dart';
import 'tokens.dart';
import 'widgets.dart';

/// الرئيسية (اعتماد ماركو، ١٣ ديسمبر): صف أقسام فوق، وتحته كروت القرّاء،
/// وتحتها العهدان، وتحتها صفوف المتابعة.
///
/// كل الأرقام في الشاشة محسوبة من داتا التطبيق نفسها (`tracks` و`kAgpeyaFiles`
/// و`Bible.books`)، مش مكتوبة بالإيد. والنقطة معناها واحد في كل الكروت:
/// «الصوت متاح» — والتحديد «هنا» بيفرّق آخر حاجة اتفتحت عن المتاح.
///
/// الأقسام ٠ و١ (الكتاب المقدس والأجبية) بتتفتح جوه الشاشة؛ ٢ و٣ و٤ (المنجلية
/// والتسبيحات وعن التطبيق) بيفتحوا شاشاتهم الموجودة زي ما هي.
class NxHubScreen extends StatefulWidget {
  /// 0 = الكتاب المقدس، 1 = الأجبية.
  final int section;

  const NxHubScreen({super.key, this.section = 0});

  @override
  State<NxHubScreen> createState() => _NxHubScreenState();
}

class _BibleReader {
  final String name;
  final String image;
  final int books;
  final int chapters;
  final String? last;

  /// متاح أوفلاين (بيتحمّل) ولا ستريم بس.
  final bool offline;
  const _BibleReader(
    this.name,
    this.image,
    this.books,
    this.chapters,
    this.last, {
    this.offline = true,
  });

  bool get hasAudio => chapters > 0;
}

class _NxHubScreenState extends State<NxHubScreen> {
  late int _sel = widget.section;

  static const _sections = <(IconData, String)>[
    (Icons.menu_book_rounded, 'الكتاب المقدس'),
    (Icons.schedule_rounded, 'الأجبية'),
    (Icons.calendar_month_rounded, 'المنجلية'),
    (Icons.music_note_rounded, 'التسبيحات'),
    (Icons.info_rounded, 'عن التطبيق'),
  ];

  static const _readerImages = <String, String>{
    kReaderBarsoumName: 'assets/img/reader_barsoum.jpg',
    kReaderNosshyName: 'assets/img/nasshi.jpg',
    kReaderDramaName: 'assets/img/reader_drama.png',
    kReaderOnav: 'assets/img/reader_onav.jpg',
    'بولس ملاك': 'assets/img/reader_boles.jpg',
    'عادل ماهر': 'assets/img/reader_adel.jpg',
    'فريق الشهيد العظيم أبو فام': 'assets/img/reader_abofam.jpg',
    'جرجس فلتاؤس': 'assets/img/reader_gergis.jpg',
    'ساتر ميخائيل': 'assets/img/reader_sater.jpg',
  };

  /// (عنوان الصلاة، entryId، الساعة)
  static const _hours = <(String, String, String)>[
    ('باكر', 'agpeya-prime', '6 ص'),
    ('الساعة الثالثة', 'agpeya-terce', '9 ص'),
    ('الساعة السادسة', 'agpeya-sext', '12 م'),
    ('الساعة التاسعة', 'agpeya-none', '3 م'),
    ('الغروب', 'agpeya-vespers', '6 م'),
    ('النوم', 'agpeya-compline', '9 م'),
    ('نصف الليل', 'agpeya-night1', '12 ص'),
  ];

  /// «آخر موضع» من حالة التطبيق نفسها (AppState.lastBook / lastChapter).
  String? get _lastRead {
    if (AppState.lastBook.isEmpty) return null;
    return '${AppState.lastBook} ${AppState.lastChapter}';
  }

  late final List<_BibleReader> _bibleReaders = _computeBibleReaders();
  late final List<(String, String, int)> _agpeyaReaders = _computeAgpeyaReaders();
  int _agpeyaReader = 0;

  List<_BibleReader> _computeBibleReaders() {
    final out = <_BibleReader>[];
    for (final name in [
      kReaderOnav,
      kReaderNosshyName,
      kReaderBarsoumName,
      kReaderDramaName,
    ]) {
      final mine = tracks.where((t) => t.subtitle == name).toList();
      final books = <int>{};
      for (final t in mine) {
        if (t.bookIndex != null) books.add(t.bookIndex!);
      }
      out.add(_BibleReader(
        name,
        _readerImages[name] ?? 'assets/img/reader_barsoum.jpg',
        books.length,
        mine.length,
        name == kReaderBarsoumName ? _lastRead : null,
        // الترجمة العربية الجديدة بتتبث من ebible.org ومش بتتحمّل.
        offline: name != kReaderOnav,
      ));
    }
    return out;
  }

  List<(String, String, int)> _computeAgpeyaReaders() {
    final out = <(String, String, int)>[];
    for (final reader in kAgpeyaReaderSlug.keys) {
      final n = (kAgpeyaFiles[kAgpeyaReaderSlug[reader]] ?? const []).length;
      out.add((reader, _readerImages[reader] ?? 'assets/img/reader_barsoum.jpg', n));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navy,
      body: NxGlowBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              NxTopBar(
                title: 'Engilify',
                subtitle: _sel == 1 ? 'الأجبية' : 'الكتاب المقدس',
                actions: [
                  NxIconButton(
                    icon: Icons.search_rounded,
                    onTap: () => _open(const SearchNxScreen()),
                  ),
                  const SizedBox(width: 4),
                  NxIconButton(
                    icon: Icons.settings_rounded,
                    onTap: () => _open(const SettingsNxScreen()),
                  ),
                ],
              ),
              // شريط الأقسام مثبّت فوق المحتوى (ماركو، ١٥ ديسمبر): الكروت
              // بتعدي وراه وتتبلور جوه الزجاج، فالشريط بيبان زجاج حقيقي.
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _body(),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Nx.gutter,
                          Nx.space8,
                          Nx.gutter,
                          0,
                        ),
                        child: _sectionRow(),
                      ),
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

  // ── التنقّل ───────────────────────────────────────────────────────────────
  void _open(Widget screen) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );

  /// الأقسام ٠ و١ بيتفتحوا جوه الشاشة، والباقي بيفتح شاشته.
  void _section(int i) {
    if (i <= 1) {
      setState(() => _sel = i);
      return;
    }
    switch (i) {
      case 2:
        _open(const MangaliaScreen());
      case 3:
        _open(PsalmodyScreen(module: ContentRegistry.byId('psalmody')));
      case 4:
        _open(const NxAboutScreen());
    }
  }

  void _openBooks({bool? ot}) => _open(NxBibleBooksScreen(ot: ot ?? true));

  void _openLastRead() {
    final i = Bible.indexOfBook(AppState.lastBook);
    if (AppState.lastBook.isEmpty || i < 0) {
      _openBooks();
      return;
    }
    _open(ReaderScreen(bookIndex: i, chapter: AppState.lastChapter));
  }

  /// ارتفاع الشريط المثبّت + المسافة تحته: المحتوى بيبدأ بعدهم، ولما
  /// يتزحلق بيعدي ورا الشريط (مش تحته في الـColumn).
  static const double _navH = 76;
  /// مسافة تحت الشريط المثبّت: العنوان لازم يبدأ تحت الشريط كامل، مش على حرفه
  /// (ماركو، ١٥ ديسمبر: «عنوان القراء اتقص من فوق»).
  static const double _navGap = Nx.space24;

  Widget _body() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Nx.gutter,
        _navH + _navGap,
        Nx.gutter,
        Nx.space24,
      ),
      children: [
        if (_sel == 1) ..._agpeyaBody() else ..._bibleBody(),
      ],
    );
  }

  // ── صف الأقسام: شريط بكبسولة متحركة (حركة البن) ──────────────────────────
  // من البن: كبسولة بتزحف لموضع التاب المختار + عرضها بيتغيّر معاه، تحتها وهج
  // شعاعي، الكبسولة بتاخد استدارة الطرف لو التاب على أول الشريط أو آخره،
  // والإيزينج فيه أوفرشوت خفيف (cubic-bezier(.41,-.09,.55,1.09)) والزمن 300ms.
  // سبت بره: الميل 3D بالماوس (مفيش ماوس على الموبايل).
  static const _curve = Cubic(0.41, -0.09, 0.55, 1.09);
  static const _dur = Duration(milliseconds: 300);

  Widget _sectionRow() {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: 76,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final itemW = w / _sections.length;
        final i = _sel;
        final left = rtl ? w - (i + 1) * itemW : i * itemW;
        return Stack(
          children: [
            // جسم الشريط الزجاجي
            Positioned.fill(
              child: _Panel(
                key: const ValueKey('hubbar'),
                radius: 38,
                padding: EdgeInsets.zero,
                child: const SizedBox.expand(),
              ),
            ),
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(38),
                child: Stack(
                  children: [
                    // الوهج الشعاعي تحت التاب المختار
                    AnimatedPositioned(
                      duration: _dur,
                      curve: _curve,
                      left: left,
                      width: itemW,
                      top: 0,
                      bottom: 0,
                      child: IgnorePointer(
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey('glow-$i'),
                          tween: Tween(begin: 0, end: 1),
                          duration: _dur,
                          curve: const Interval(0.27, 1, curve: Curves.easeOut),
                          builder: (context, t, child) => Opacity(
                            opacity: t,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                // الوهج لازم يخلص شفاف جوه الصندوق بتاعه، وإلا
                                // حرف الصندوق بيبان كخط رأسي جنب التاب المختار
                                // (ماركو، ١٥ ديسمبر: «شيل الخط ده في الكل»).
                                gradient: RadialGradient(
                                  center: Alignment.bottomCenter,
                                  radius: 0.62,
                                  stops: const [0.0, 0.82],
                                  colors: [
                                    Nx.cyan.withValues(alpha: 0.30),
                                    Nx.cyan.withValues(alpha: 0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // الكبسولة المتحركة
                    AnimatedPositioned(
                      duration: _dur,
                      curve: _curve,
                      left: left,
                      width: itemW,
                      top: 0,
                      bottom: 0,
                      child: Padding(
                        key: const ValueKey('hubpill'),
                        padding: const EdgeInsets.all(5),
                        child: DecoratedBox(
                          // ماركو ١٦ ديسمبر: الزرار الزجاج مش تعبئة سادة —
                          // نفس مادة RefGlass بتاعة كل زرار في التطبيق.
                          decoration: BoxDecoration(
                            gradient: RefGlass.fillGradient(),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Nx.cyan.withValues(alpha: 0.55),
                              width: RefGlass.rimWidth,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Nx.cyan.withValues(alpha: 0.18),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // التابات نفسها
            Row(
              children: [
                for (var k = 0; k < _sections.length; k++)
                  Expanded(child: _sectionTile(k)),
              ],
            ),
          ],
        );
      }),
    );
  }

  Widget _sectionTile(int i) {
    final on = i == _sel;
    final (icon, label) = _sections[i];
    return GestureDetector(
      onTap: () => _section(i),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // الأيقونة بتتلوّن بتدرّج من فوق لتحت (لمعة فوق وظل تحت) عشان
          // تبان مجسّمة مش فلات، ومعاها ظل خفيف على الشريط.
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (r) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: on
                  ? [Nx.cyan, const Color(0xFF4EA8FF)]
                  : [Colors.white, const Color(0xB3E3ECF7)],
            ).createShader(r),
            child: Icon(
              icon,
              size: 23,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: on
                      ? const Color(0x33001A33)
                      : const Color(0x99000000),
                  blurRadius: on ? 4 : 7,
                  offset: const Offset(0, 2.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: Nx.uiSmall.copyWith(
                fontSize: 9,
                height: 1.12,
                color: on ? Nx.cyan : Nx.ink70,
                fontWeight: on ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── الكتاب المقدس: قرّاء ← عهدان ← متابعة ────────────────────────────────
  List<Widget> _bibleBody() {
    final ot = Bible.books.where((b) => b.ot).length;
    final nt = Bible.books.where((b) => !b.ot).length;
    final today = FeastDay(DateTime.now(), '');
    // feasts.dart مكتوب فيها «الاحد» من غير همزة — بنصلّحها هنا للعرض بس.
    final dayName = today.weekday.replaceFirst('الاحد', 'الأحد');
    final feast = feastsOfYear(today.g.year).where((f) =>
        f.g.year == today.g.year &&
        f.g.month == today.g.month &&
        f.g.day == today.g.day);
    return [
      _Head(title: 'القرّاء', count: _bibleReaders.length),
      const SizedBox(height: Nx.space12),
      // القرّاء أزرار زجاج بعرض الشاشة، واحد تحت التاني (ماركو، ١٥ ديسمبر).
      for (var r = 0; r < _bibleReaders.length; r++) ...[
        if (r > 0) const SizedBox(height: Nx.space8),
        _readerMiniBible(r),
      ],
      const SizedBox(height: Nx.space16),
      _Head(title: 'الأسفار', count: ot + nt),
      const SizedBox(height: Nx.space12),
      Row(
        children: [
          Expanded(
            child: _Testament(
              icon: const NxBibleChipIcon(oldTestament: false, color: Nx.cyan, size: 20),
              title: 'العهد الجديد',
              count: nt,
              onTap: () => _openBooks(ot: false),
            ),
          ),
          const SizedBox(width: Nx.space8),
          Expanded(
            child: _Testament(
              icon: const NxBibleChipIcon(oldTestament: true, color: Nx.cyan, size: 20),
              title: 'العهد القديم',
              count: ot,
              onTap: () => _openBooks(ot: true),
            ),
          ),
        ],
      ),
      const SizedBox(height: Nx.space16),
      _Entry(
        icon: Icons.play_circle_fill_rounded,
        title: 'تابع آخر قراءة',
        sub: AppState.lastBook.isEmpty
            ? 'لسه ما بدأتش'
            : '${AppState.lastBook} ${AppState.lastChapter}',
        accent: true,
        onTap: _openLastRead,
      ),
      const SizedBox(height: Nx.space8),
      _Entry(
        icon: Icons.trending_up_rounded,
        title: 'تقدمك الروحي',
        sub: 'القراءة اليومية والسلسلة',
        onTap: () => _open(const ProgressNxScreen()),
      ),
      const SizedBox(height: Nx.space8),
      _Entry(
        icon: Icons.insights_rounded,
        title: 'الإحصائيات',
        sub: 'أيام القراءة والوقت',
        onTap: () => _open(const NxStatisticsScreen()),
      ),
      const SizedBox(height: Nx.space8),
      _Entry(
        icon: Icons.today_rounded,
        title: 'ايه اليوم',
        sub: feast.isEmpty
            ? '$dayName · ${today.coptic}'
            : '$dayName · ${today.coptic} · ${feast.first.name}',
        onTap: () => _open(const MangaliaScreen()),
      ),
    ];
  }

  Widget _readerMiniBible(int i) {
    final r = _bibleReaders[i];
    return NxReaderCard(
      name: r.name,
      image: r.image,
      recordings: r.chapters,
      // كارت القارئ هنا اختصار بيفتح قائمة الأسفار، مش اختيار قارئ — فمفيش
      // حالة «مختار» على أي دايرة في تبويب الكتاب.
      selected: false,
      onTap: _openBooks,
      unit: 'الإصحاحات',
      // السحابة (الصوت ستريم) على كل كروت القراء — ماركو، ١٥ ديسمبر.
      onlineOnly: true,
    );
  }

  // ── الأجبية: قرّاء ثم صلوات ───────────────────────────────────────────────
  List<Widget> _agpeyaBody() {
    final reader = _agpeyaReaders[_agpeyaReader].$1;
    return [
      _Head(title: 'القرّاء', count: _agpeyaReaders.length),
      const SizedBox(height: Nx.space12),
      for (var r = 0; r < _agpeyaReaders.length; r++) ...[
        if (r > 0) const SizedBox(height: Nx.space8),
        NxReaderCard(
          name: _agpeyaReaders[r].$1,
          image: _agpeyaReaders[r].$2,
          recordings: _agpeyaReaders[r].$3,
          selected: r == _agpeyaReader,
          onlineOnly: true,
          onTap: () => setState(() => _agpeyaReader = r),
        ),
      ],
      const SizedBox(height: Nx.space16),
      _Head(title: 'الصلوات', count: _hours.length),
      const SizedBox(height: Nx.space12),
      for (var i = 0; i < _hours.length; i++) ...[
        if (i > 0) const SizedBox(height: Nx.space8),
        _SlimRow(
          title: _hours[i].$1,
          trailing: _hours[i].$3,
          here: i == 0,
          available: agpeyaUrlFor(reader, _hours[i].$2) != null,
          onTap: () => _open(const AgpeyaScreen()),
        ),
      ],
    ];
  }
}

// ── عنوان القسم: العنوان + رقم من الداتا ───────────────────────────────────
class _Head extends StatelessWidget {
  final String title;
  final int count;
  const _Head({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title, style: Nx.h2),
        const SizedBox(width: Nx.space8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0x1A20C7E8),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$count',
            textDirection: TextDirection.ltr,
            style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final bool selected;
  final Color? tint;
  const _Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Nx.cardPad),
    this.radius = Nx.rCard,
    this.selected = false,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    Widget w = NxGlassCard(
      radius: radius,
      padding: padding,
      strength: 1.0,
      child: child,
    );
    if (tint != null) {
      w = DecoratedBox(
        decoration: BoxDecoration(color: tint, borderRadius: br),
        child: w,
      );
    }
    if (selected) {
      w = Stack(
        children: [
          w,
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: br,
                  border: Border.all(color: Nx.cyan.withValues(alpha: 0.6)),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return w;
  }
}

// ── كارت عهد (بيفتح قائمة الأسفار) ─────────────────────────────────────────
class _Testament extends StatelessWidget {
  final Widget icon;
  final String title;
  final int count;
  final VoidCallback onTap;
  const _Testament({
    required this.icon,
    required this.title,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _Panel(
        padding: const EdgeInsets.all(Nx.space12),
        child: SizedBox(
          height: 60,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              icon,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: Nx.ui.copyWith(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'الأسفار: $count',
                    textDirection: TextDirection.rtl,
                    style: Nx.uiSmall.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── سطر متابعة (أيقونة + عنوان + تفصيل) ────────────────────────────────────
class _Entry extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final bool accent;
  final VoidCallback onTap;
  const _Entry({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _Panel(
        radius: 14,
        selected: accent,
        tint: accent ? const Color(0x1A20C7E8) : null,
        padding: const EdgeInsets.symmetric(horizontal: Nx.space12, vertical: Nx.space8),
        child: SizedBox(
          height: 36,
          child: Row(
            children: [
              Icon(icon, size: 19, color: Nx.cyan),
              const SizedBox(width: Nx.space8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Nx.ui.copyWith(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: Nx.space8),
              Flexible(
                child: Text(
                  sub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                  style: Nx.uiSmall.copyWith(fontSize: 11),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_left_rounded, size: 18, color: Nx.ink25),
            ],
          ),
        ),
      ),
    );
  }
}

// ── سطر رفيع ────────────────────────────────────────────────────────────────
class _SlimRow extends StatelessWidget {
  final String title;
  final String trailing;
  final bool here;
  final bool? available;
  final VoidCallback onTap;

  const _SlimRow({
    required this.title,
    required this.trailing,
    required this.here,
    required this.onTap,
    this.available,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: _Panel(
        radius: 14,
        selected: here,
        padding: const EdgeInsets.symmetric(horizontal: Nx.space12, vertical: 2),
        child: SizedBox(
          height: 32,
          child: Row(
            children: [
              if (available != null) ...[
                _Dot(on: available!, size: 8),
                const SizedBox(width: Nx.space8),
              ],
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Nx.ui.copyWith(
                    fontSize: 13,
                    fontWeight: here ? FontWeight.w800 : FontWeight.w600,
                    color: here ? Nx.cyan : Nx.ink,
                  ),
                ),
              ),
              // ساعة الصلاة بتتكتب زي باقي التطبيق: الرقم على اليمين و«ص/م»
              // على الشمال (جوه اتجاه الشاشة العربي).
              Text(
                trailing,
                style: Nx.uiSmall.copyWith(fontSize: 11),
              ),
              if (here) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0x1A20C7E8),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'هنا',
                    style: Nx.uiSmall.copyWith(fontSize: 9.5, color: Nx.cyan),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── نقطة «الصوت متاح»: نفس المعنى في كل الكروت ─────────────────────────────
class _Dot extends StatelessWidget {
  final bool on;
  final double size;

  const _Dot({required this.on, this.size = 9});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? Nx.cyan : Colors.transparent,
        border: Border.all(color: on ? Nx.cyan : Nx.ink25, width: 1.5),
      ),
    );
  }
}
