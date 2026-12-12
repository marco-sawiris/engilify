import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import '../screens/agpeya_screen.dart';
import '../screens/mangalia_screen.dart';
import '../screens/search_screen.dart';
import 'bible_books.dart';
import 'settings_screen.dart';
import 'tokens.dart';
import 'widgets.dart';
import '../book_abbr.dart';
import 'scroll_icon.dart';
import '../feasts.dart';
import '../screens/daily_readings_screen.dart';
import '../screens/coptic_screens.dart';

/// الرئيسية — تصميم جديد (١٠ ديسمبر)، على خلفية فسيفساء الشفاعة اللي اعتمدها
/// ماركو، وبنفس نظام الزجاج المعتمد في باقي الشاشات.
///
/// ترتيب الأقسام حسب الأهمية: «كمّل من حيث وقفت» الأول (هو اللي المستخدم
/// بيفتح التطبيق عشانه)، بعده الاختصارات، وبعدهم آية اليوم.
class NxHomeScreen extends StatelessWidget {
  const NxHomeScreen({
    super.key,
    this.bgAsset = 'assets/bg/ph-deesis.jpg',
    this.bgScrim = true,
  });

  /// صورة الخلفية. الافتراضي فسيفساء الشفاعة؛ الخلفيتين المتفق عليهما
  /// (الهيكل والبني) بيتبعتوا من هنا.
  final String bgAsset;

  /// تغميق تحت الكروت. بيتقفل لو الصورة نفسها غامقة أصلاً.
  final bool bgScrim;

  /// عنوان كارت الكتاب المقدس. فاضي دلوقتي: ماركو شال «اقرأ من حيث تحب»،
  /// وأول ما يختار جملة بتتحط هنا وبتظهر لوحدها.
  static const String _bibleTitle = '';

  /// اسم صاحب التطبيق في التحية.
  static const String _userName = 'ماركو';

  static const _gregMonths = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  static const _verses = [
    ['يوحنا', 3, 16],
    ['المزامير', 23, 1],
    ['متى', 11, 28],
    ['فيلبي', 4, 13],
    ['رومية', 8, 28],
    ['إشعياء', 41, 10],
    ['الأمثال', 3, 5],
    ['يوحنا', 14, 27],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navyDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _backdrop(context),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _topBar(context),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      Nx.gutter,
                      4,
                      Nx.gutter,
                      16,
                    ),
                    children: [
                      // لوحة يومية: تحية وتاريخ، الكتاب، صلّي واستمع، يومك في
                      // الكنيسة، مكتبة المحتوى، تقدمك، وآية اليوم.
                      SizedBox(height: 65, child: _greeting()),
                      const SizedBox(height: 10),
                      SizedBox(height: 215, child: _bibleWide(context)),
                      const SizedBox(height: 10),
                      SizedBox(height: 150, child: _prayAndListen(context)),
                      const SizedBox(height: 10),
                      SizedBox(height: 135, child: _churchDay(context)),
                      const SizedBox(height: 10),
                      SizedBox(height: 105, child: _library(context)),
                      const SizedBox(height: 10),
                      SizedBox(height: 80, child: _progress()),
                      const SizedBox(height: 10),
                      SizedBox(height: 50, child: _verseOfDay(compact: true)),
                    ],
                  ),
                ),
                NxNavBar(active: 0, onTap: (i) => _nav(context, i)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- الخلفية

  /// فسيفساء الشفاعة (Christ Pantocrator، آيا صوفيا) مقصوصة على نسبة الشاشة،
  /// وتحت الكروت بتغمق عشان الكتابة والزجاج يبانوا.
  Widget _backdrop(BuildContext context) {
    // الخلفية كحلي صافي: صورة الفسيفساء بقت جوه كارت الكتاب المقدس بس،
    // عشان التحية والتاريخ يبقوا مقروئين (ماركو، ١٢ ديسمبر).
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF071B3B), Color(0xFF030A18)],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ التنقّل

  /// شريط التنقّل تحت: ٠ الرئيسية (إحنا فيها)، ١ الكتاب المقدس، ٢ الأجبية،
  /// ٣ المزيد (الإعدادات).
  void _nav(BuildContext context, int i) {
    switch (i) {
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NxBibleBooksScreen()),
        );
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AgpeyaScreen()),
        );
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsNxScreen()),
        );
    }
  }

  void _openBible(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const NxBibleBooksScreen()),
  );

  void _openAgpeya(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const AgpeyaScreen()),
  );

  void _openMangalia(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const MangaliaScreen()),
  );


  void _openSettings(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SettingsNxScreen()),
  );

  void _openSearch(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const SearchScreen()),
  );

  // -------------------------------------------------------------- الشريط

  Widget _topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Nx.gutter, 10, Nx.gutter, 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                image: const DecorationImage(
                  image: AssetImage('assets/icon/app_icon.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Engilify',
            style: Nx.h2.copyWith(fontSize: 18, letterSpacing: 0.4),
          ),
          const Spacer(),
          NxGlassCard(
            radius: 20,
            padding: const EdgeInsets.all(9),
            onTap: () => _openSearch(context),
            child: const Icon(Icons.search_rounded, size: 20, color: Nx.ink),
          ),
          const SizedBox(width: 8),
          NxGlassCard(
            radius: 20,
            padding: const EdgeInsets.all(9),
            onTap: () => _openSettings(context),
            child: const Icon(Icons.settings_rounded, size: 20, color: Nx.ink),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ الأقسام

  /// تحية حسب وقت اليوم + التاريخ القبطي والميلادي الحقيقيين.
  Widget _greeting() {
    final now = DateTime.now();
    final h = now.hour;
    final hi = h >= 5 && h < 12
        ? 'صباح الخير'
        : (h >= 12 && h < 17 ? 'نهارك مبارك' : 'مساء الخير');
    final c = gregToCoptic(now);
    final coptic =
        '${Nx.ar(c.$1)} ${FeastDay.copticMonths[c.$2 - 1]} ${Nx.ar(c.$3)}';
    final greg =
        '${FeastDay.weekdays[now.weekday % 7]} ${Nx.ar(now.day)} ${_gregMonths[now.month - 1]}';
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$hi يا $_userName',
          style: Nx.h2.copyWith(
            fontSize: 19,
            shadows: const [
              Shadow(color: Color(0xCC030A18), blurRadius: 8, offset: Offset(0, 1)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$greg · $coptic',
          style: Nx.uiSmall.copyWith(
            fontSize: 11.5,
            color: Nx.ink70,
            shadows: const [
              Shadow(color: Color(0xCC030A18), blurRadius: 6, offset: Offset(0, 1)),
            ],
          ),
        ),
      ],
    );
  }

  /// كارت الكتاب المقدس العريض. العنوان متغيّر من [_bibleTitle]، وفاضي دلوقتي
  /// لأن ماركو شال الجملة.
  Widget _bibleWide(BuildContext context) {
    final px = (MediaQuery.sizeOf(context).width *
            MediaQuery.devicePixelRatioOf(context))
        .round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(Nx.rCard),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // صورة الفسيفساء جوه حدود الكارت.
          Image(
            image: ResizeImage(AssetImage(bgAsset), width: px),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
          // تغميق من ناحية الكتابة + من تحت، عشان الكلام والشرائح يبانوا.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                colors: [Color(0xF5030A18), Color(0x8C030A18), Color(0x33030A18)],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Color(0xF0030A18),
                  Color(0xB3030A18),
                  Color(0x00030A18),
                ],
                stops: [0.0, 0.40, 0.72],
              ),
            ),
          ),
          // وتغميق خفيف من فوق عشان سطر العنوان وعدد الأسفار يبانوا.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xCC030A18), Color(0x00030A18)],
                stops: [0.0, 0.32],
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openBible(context),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.menu_book_rounded,
                            size: 17, color: Nx.cyan),
                        const SizedBox(width: 8),
                        const Text('الكتاب المقدس', style: Nx.label),
                        const Spacer(),
                        Text('73 سفر',
                            style: Nx.uiSmall.copyWith(fontSize: 10.5)),
                      ],
                    ),
                    const Spacer(),
                    if (_bibleTitle.isNotEmpty) ...[
                      Text(_bibleTitle, style: Nx.h1.copyWith(fontSize: 20)),
                      const SizedBox(height: 8),
                    ],
                    const Spacer(),
                    // كارت ٢ (ماركو، ١٢ ديسمبر): عهدان جنب بعض من غير تعبئة،
                    // المختار بحد سماوي، وتحتهما سطر «استعرض الأسفار».
                    _testamentEntries(context),
                    const SizedBox(height: 10),
                    _browseLine(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// عددا أسفار العهدين من بيانات الكتاب نفسها (٤٦ و٢٧ = ٧٣).
  Widget _testamentEntries(BuildContext context) {
    final books = Bible.books;
    final ot = books.isEmpty ? 46 : books.where((b) => b.ot).length;
    final nt = books.isEmpty ? 27 : books.where((b) => !b.ot).length;
    return _TestamentEntries(
      otCount: ot,
      ntCount: nt,
      onPick: (isOt) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NxBibleBooksScreen(ot: isOt)),
      ),
    );
  }

  /// سطر «استعرض الأسفار» تحت العهدين.
  Widget _browseLine() => Row(
    children: [
      Text(
        'استعرض الأسفار',
        style: Nx.uiSmall.copyWith(fontSize: 11.5, color: Nx.ink70),
      ),
    ],
  );

  /// صلّي واستمع: صلاة الساعة الحالية من الأجبية + كمّل استماعك.
  Widget _prayAndListen(BuildContext context) {
    final (hourName, hourTime) = agpeyaHourNow();
    return Row(
      children: [
        Expanded(
          child: NxGlassCard(
            radius: Nx.rCard,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            onTap: () => _openAgpeya(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.schedule_rounded, size: 18, color: Nx.cyan),
                const SizedBox(height: 8),
                const Text('الأجبية', style: Nx.label),
                const SizedBox(height: 3),
                Text(
                  hourName.isEmpty ? 'صلاة الساعة' : hourName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Nx.ui.copyWith(
                      fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Nx.digits(hourTime, style: Nx.uiSmall.copyWith(fontSize: 10)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: NxGlassCard(
            radius: Nx.rCard,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            onTap: () => _openBible(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.headphones_rounded, size: 18, color: Nx.cyan),
                const SizedBox(height: 8),
                const Text('كمّل استماعك', style: Nx.label),
                const SizedBox(height: 3),
                Text(
                  'اسمع الكتاب المقدس',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Nx.ui.copyWith(
                      fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 26,
                  width: 26,
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Nx.cyan),
                  child: Icon(Icons.play_arrow_rounded,
                      size: 17, color: Nx.navyDeep),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// يومك في الكنيسة: قراءات اليوم والسنكسار.
  Widget _churchDay(BuildContext context) {
    Widget row(IconData icon, String title, String sub, VoidCallback onTap) =>
        Expanded(
          child: NxGlassCard(
            radius: Nx.rCard,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 15, color: Nx.cyan),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Nx.label),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(sub,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Nx.uiSmall.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
        );
    return Row(
      children: [
        row(
          Icons.today_rounded,
          'قراءات اليوم',
          'القطمارس اليومي',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DailyReadingsScreen()),
          ),
        ),
        const SizedBox(width: 10),
        row(
          Icons.church_rounded,
          'السنكسار',
          'سير القديسين',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SynaxariumScreen()),
          ),
        ),
      ],
    );
  }

  /// مكتبة المحتوى: المنجلية.
  Widget _library(BuildContext context) => NxGlassCard(
        radius: Nx.rCard,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        onTap: () => _openMangalia(context),
        child: Row(
          children: [
            const Icon(Icons.library_books_rounded, size: 20, color: Nx.cyan),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('مكتبة المحتوى · المنجلية',
                      style: Nx.ui.copyWith(
                          fontSize: 13.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text('الدلل · الخولاجي · السنكسار',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Nx.uiSmall.copyWith(fontSize: 10.5)),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, size: 18, color: Nx.ink45),
          ],
        ),
      );

  /// تقدمك الروحي: أرقام حقيقية من محفوظات المستخدم.
  Widget _progress() {
    final read = AppState.readChapters.length;
    final marks = AppState.bookmarks.length;
    return NxGlassCard(
      radius: Nx.rCard,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تقدمك الروحي', style: Nx.label),
          const SizedBox(height: 8),
          Row(
            children: [
              _stat('إصحاح اتقرأ', Nx.ar(read)),
              const SizedBox(width: 18),
              _stat('علامة محفوظة', Nx.ar(marks)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Row(
        children: [
          Text(value,
              style: Nx.ui.copyWith(
                  fontSize: 15, fontWeight: FontWeight.w800, color: Nx.cyan)),
          const SizedBox(width: 6),
          Text(label, style: Nx.uiSmall.copyWith(fontSize: 10.5)),
        ],
      );

  // ------------------------------------------------------------ آية اليوم

  Widget _verseOfDay({bool compact = false}) {
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year)).inDays;
    final ref = _verses[day % _verses.length];
    return FutureBuilder<void>(
      future: Bible.load(),
      builder: (context, snap) {
        final ready = snap.connectionState == ConnectionState.done;
        final i = ready ? Bible.indexOfBook(ref[0] as String) : -1;
        final text = i < 0
            ? ''
            : Bible.books[i].chapters[(ref[1] as int) - 1][(ref[2] as int) - 1];
        if (compact) {
          return NxGlassCard(
            radius: Nx.rCard,
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: Row(
              children: [
                const Text('آية اليوم', style: Nx.label),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text.isEmpty ? '…' : text,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Nx.scripture(size: 12.5, height: 1.6),
                  ),
                ),
                const SizedBox(width: 8),
                Nx.digits('${ref[1]}:${ref[2]}',
                    style: Nx.uiSmall.copyWith(fontSize: 10)),
              ],
            ),
          );
        }
        return NxGlassCard(
          radius: Nx.rCardBig,
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text.isEmpty ? '…' : text,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: Nx.scripture(size: 17, height: 1.85),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    size: 13,
                    color: Nx.ink45,
                  ),
                  const SizedBox(width: 6),
                  Nx.digits(
                    '${ref[1]}:${ref[2]}',
                    style: Nx.uiSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Nx.ink70,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    bookLabel(ref[0] as String),
                    style: Nx.uiSmall.copyWith(color: Nx.ink70),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// عهدا الكتاب على الرئيسية: مدخلين جنب بعض من غير تعبئة، المختار بحد سماوي،
/// والضغط على أي واحد بيفتح الأسفار على العهد بتاعه.
class _TestamentEntries extends StatefulWidget {
  const _TestamentEntries({
    required this.otCount,
    required this.ntCount,
    required this.onPick,
  });

  final int otCount;
  final int ntCount;
  final void Function(bool isOt) onPick;

  @override
  State<_TestamentEntries> createState() => _TestamentEntriesState();
}

class _TestamentEntriesState extends State<_TestamentEntries> {
  /// المختار = عهد آخر سفر مقروء. مفيش قراءة قبل كده = العهد القديم.
  late bool _ot = _otOfLastBook();

  bool _otOfLastBook() {
    final name = AppState.lastBook;
    if (name.isEmpty) return true;
    for (final b in Bible.books) {
      if (b.name == name) return b.ot;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 74,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _entry('العهد القديم', widget.otCount, true, _ot)),
        const SizedBox(width: 10),
        Expanded(child: _entry('العهد الجديد', widget.ntCount, false, !_ot)),
      ],
    ),
  );

  Widget _entry(String name, int count, bool isOt, bool on) => Material(
    color: Colors.transparent,
    child: InkWell(
      borderRadius: BorderRadius.circular(Nx.rBtn),
      onTap: () {
        setState(() => _ot = isOt);
        widget.onPick(isOt);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Nx.rBtn),
          border: Border.all(
            color: on ? Nx.cyan : Nx.hair,
            width: on ? 1.2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NxBibleChipIcon(
              oldTestament: isOt,
              color: on ? Nx.cyan : Nx.ink70,
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Nx.ui.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: on ? Nx.cyan : Nx.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$count سفر',
              style: Nx.uiSmall.copyWith(
                fontSize: 10.5,
                color: on ? Nx.cyan.withValues(alpha: 0.85) : Nx.ink70,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
