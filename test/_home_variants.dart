import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:engilify/app_state.dart';
import 'package:engilify/bible.dart';
import 'package:engilify/newui/tokens.dart';
import 'package:engilify/newui/widgets.dart';
import 'final_test.dart' show loadCairo, host;

// ===================== عناصر مشتركة بين البدائل الثلاثة =====================

Widget _header() => Padding(
      padding: const EdgeInsets.fromLTRB(Nx.gutter, 10, Nx.gutter, 6),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: const LinearGradient(colors: [Nx.cyan, Color(0xFF1D7BC8)]),
            ),
            child: const Icon(Icons.auto_stories_rounded, size: 19, color: Colors.white),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Engilify', style: Nx.h2),
                Text('الكتاب المقدس والأجبية', style: Nx.uiSmall),
              ],
            ),
          ),
          NxIconButton(icon: Icons.search_rounded),
        ],
      ),
    );

Widget _miniPlayer() => SizedBox(
      height: 62,
      child: NxGlassCard(
        radius: Nx.rCard,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: const LinearGradient(colors: [Nx.cyan, Color(0xFF1D7BC8)]),
              ),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('رومية ٨ · بصوت القمص داود لمعي',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: Nx.ui.copyWith(fontSize: 12.5)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: const LinearProgressIndicator(
                        value: 0.42, minHeight: 3, backgroundColor: Nx.hair, color: Nx.cyan),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.skip_next_rounded, color: Nx.ink70, size: 22),
          ],
        ),
      ),
    );

Widget _shell({required List<Widget> children}) => Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Nx.navyDeep,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _header(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(Nx.gutter, 4, Nx.gutter, 16),
                  children: children,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: Nx.gutter),
                child: SizedBox(height: 6),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Nx.gutter),
                child: _miniPlayer(),
              ),
              const SizedBox(height: 6),
              const NxNavBar(active: 0),
            ],
          ),
        ),
      ),
    );

Widget _sec(double h, Widget child) => SizedBox(height: h, child: child);

Widget _cardBox({
  required Widget child,
  EdgeInsets pad = const EdgeInsets.fromLTRB(14, 10, 14, 10),
  double radius = Nx.rCard,
  Gradient? grad,
}) =>
    Container(
      padding: pad,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        color: grad == null ? const Color(0xFF0B2247) : null,
        gradient: grad,
        border: Border.all(color: Nx.hair),
      ),
      child: child,
    );

// ---- الكتاب المقدس Hero
Widget _bibleHero({bool compact = false}) => _cardBox(
      grad: const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [Color(0xFF123A6B), Color(0xFF0B2247)],
      ),
      pad: EdgeInsets.fromLTRB(16, compact ? 12 : 16, 16, compact ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_rounded, color: Nx.cyan, size: 18),
              const SizedBox(width: 8),
              const Text('الكتاب المقدس', style: Nx.label),
              const Spacer(),
              Text('66 سفر', style: Nx.uiSmall),
            ],
          ),
          Text('اقرأ من حيث تحب',
              style: Nx.h1.copyWith(fontSize: compact ? 18 : 21)),
          Row(
            children: [
              _chip('العهد القديم'),
              const SizedBox(width: 8),
              _chip('العهد الجديد', active: true),
            ],
          ),
        ],
      ),
    );

Widget _chip(String t, {bool active = false}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: active ? Nx.cyan.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.04),
        border: Border.all(color: active ? Nx.cyan : Nx.hair, width: active ? 1.2 : 1),
      ),
      child: Text(t,
          style: Nx.uiSmall.copyWith(
              fontSize: 11.5, color: active ? Nx.cyan : Nx.ink70, fontWeight: FontWeight.w700)),
    );

// ---- كمّل قراءة
Widget _continueReading() => _cardBox(
      pad: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('كمّل قراءة', style: Nx.uiSmall.copyWith(color: Nx.ink45, fontSize: 10.5)),
                const SizedBox(height: 4),
                Text('إنجيل يوحنا ٣', style: Nx.ui.copyWith(fontSize: 14.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('آخر آية ١٦ · ٣ دقايق قراءة', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          const Icon(Icons.arrow_back_ios_new_rounded, color: Nx.cyan, size: 15),
        ],
      ),
    );

// ---- كمّل استماعك
Widget _continueAudio({bool hero = false}) {
  if (!hero) {
    // نسخة شريط رفيع: زرار تشغيل + العنوان + شريط التقدم في صف واحد.
    return _cardBox(
      pad: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: Nx.cyan),
            child: Icon(Icons.play_arrow_rounded, color: Nx.navyDeep, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.headphones_rounded, color: Nx.cyan, size: 13),
                    const SizedBox(width: 5),
                    const Text('كمّل استماعك', style: Nx.label),
                    const Spacer(),
                    Nx.digits('12:04 / 28:30', style: Nx.uiSmall.copyWith(fontSize: 9.5)),
                  ],
                ),
                const SizedBox(height: 5),
                Text('رومية ٨ — القمص داود لمعي',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Nx.ui.copyWith(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: const LinearProgressIndicator(
                      value: 0.42, minHeight: 3, backgroundColor: Nx.hair, color: Nx.cyan),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  return _cardBox(
    pad: const EdgeInsets.fromLTRB(14, 14, 14, 14),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.headphones_rounded, color: Nx.cyan, size: 16),
            const SizedBox(width: 7),
            const Text('كمّل استماعك', style: Nx.label),
            const Spacer(),
            Nx.digits('42%', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
          ],
        ),
        const SizedBox(height: 10),
        Text('رومية ٨ — القمص داود لمعي',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Nx.ui.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: const LinearProgressIndicator(
              value: 0.42, minHeight: 4, backgroundColor: Nx.hair, color: Nx.cyan),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Nx.cyan),
              child: Icon(Icons.play_arrow_rounded, color: Nx.navyDeep, size: 26),
            ),
            const SizedBox(width: 12),
            Nx.digits('12:04 / 28:30', style: Nx.uiSmall.copyWith(fontSize: 11.5)),
          ],
        ),
      ],
    ),
  );
}

// ---- قراءات اليوم
Widget _dailyReadings({int rows = 3}) => _cardBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.today_rounded, color: Nx.cyan, size: 16),
              const SizedBox(width: 7),
              const Text('قراءات اليوم', style: Nx.label),
              const Spacer(),
              Text('٣ كيهك', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < rows; i++) ...[
            Row(
              children: [
                Container(width: 3, height: 12, color: Nx.cyan.withValues(alpha: 0.7)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ['مزمور باكر · مز ٦٣', 'إنجيل باكر · مر ١', 'البولس · روم ٨'][i],
                    style: Nx.ui.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.chevron_left, color: Nx.ink45, size: 16),
              ],
            ),
            if (i != rows - 1) const SizedBox(height: 6),
          ],
        ],
      ),
    );

// ---- كارتين جنب بعض
Widget _twoCards({String a = 'الأجبية', String b = 'المنجلية', String sa = 'صلاة الساعة', String sb = 'تراتيل'}) => Row(
      children: [
        Expanded(
          child: _cardBox(
            pad: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.schedule_rounded, color: Nx.cyan, size: 18),
                const SizedBox(height: 8),
                Text(a, style: Nx.ui.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(sa, style: Nx.uiSmall.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _cardBox(
            pad: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.auto_stories_rounded, color: Nx.cyan, size: 18),
                const SizedBox(height: 8),
                Text(b, style: Nx.ui.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(sb, style: Nx.uiSmall.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
        ),
      ],
    );

// ---- آية اليوم
Widget _verseOfDay({bool small = false}) => _cardBox(
      pad: EdgeInsets.fromLTRB(16, small ? 10 : 14, 16, small ? 10 : 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('آية اليوم', style: Nx.label),
              const SizedBox(width: 10),
              Expanded(child: Container(height: 1, color: Nx.hair)),
            ],
          ),
          SizedBox(height: small ? 6 : 10),
          Text(
            'تَعَالَوْا إِلَيَّ يَا جَمِيعَ الْمُتْعَبِينَ وَالثَّقِيلِي الأَحْمَالِ وَأَنَا أُرِيحُكُمْ.',
            maxLines: small ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: Nx.scripture(size: small ? 13 : 15, height: 1.8),
          ),
        ],
      ),
    );

Widget _greeting({required String title, required String sub}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: Nx.h2),
        const SizedBox(height: 4),
        Text(sub, style: Nx.uiSmall),
      ],
    );

Widget _narratorRow() => _cardBox(
      pad: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('اختار الراوي', style: Nx.label),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final n in ['داود لمعي', 'بولس جورج', 'إبراهيم عياد'])
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white.withValues(alpha: 0.04),
                      border: Border.all(color: n == 'داود لمعي' ? Nx.cyan : Nx.hair),
                    ),
                    child: Center(
                      child: Text(n,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Nx.uiSmall.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: n == 'داود لمعي' ? Nx.cyan : Nx.ink70)),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

Widget _agpeyaPrayer() => _cardBox(
      child: Row(
        children: [
          const Icon(Icons.schedule_rounded, color: Nx.cyan, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('الأجبية · صلاة الساعة', style: Nx.ui.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('صلاة السادسة · ٢:٤٠ م', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          const Icon(Icons.chevron_left, color: Nx.ink45, size: 18),
        ],
      ),
    );

Widget _libraryRow() => _cardBox(
      child: Row(
        children: [
          const Icon(Icons.library_books_rounded, color: Nx.cyan, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('مكتبة المحتوى · المنجلية', style: Nx.ui.copyWith(fontSize: 13.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('الدلل · الخولاجي · السنكسار', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
              ],
            ),
          ),
          const Icon(Icons.chevron_left, color: Nx.ink45, size: 18),
        ],
      ),
    );

Widget _progress() => _cardBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تقدمك الروحي', style: Nx.label),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _bar('قراءة', 0.62)),
              const SizedBox(width: 12),
              Expanded(child: _bar('استماع', 0.38)),
            ],
          ),
        ],
      ),
    );

Widget _bar(String t, double v) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t, style: Nx.uiSmall.copyWith(fontSize: 10.5)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(value: v, minHeight: 4, backgroundColor: Nx.hair, color: Nx.cyan),
        ),
      ],
    );

Widget _churchDay() => _cardBox(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.church_rounded, color: Nx.cyan, size: 16),
              const SizedBox(width: 7),
              const Text('يومك في الكنيسة', style: Nx.label),
            ],
          ),
          const SizedBox(height: 8),
          Text('قراءات ٣ كيهك · السنكسار: القديسة مريم', style: Nx.ui.copyWith(fontSize: 12)),
          const SizedBox(height: 4),
          Text('صلاة الساعة السادسة ٢:٤٠ م', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
        ],
      ),
    );

Widget _audioMini() => _cardBox(
      pad: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.headphones_rounded, color: Nx.cyan, size: 15),
              const SizedBox(width: 6),
              const Flexible(child: Text('كمّل استماعك', style: Nx.label, maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 6),
          Text('رومية ٨',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Nx.ui.copyWith(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: const LinearProgressIndicator(
                value: 0.42, minHeight: 3, backgroundColor: Nx.hair, color: Nx.cyan),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Nx.cyan),
                child: Icon(Icons.play_arrow_rounded, color: Nx.navyDeep, size: 16),
              ),
              const SizedBox(width: 8),
              Flexible(child: Nx.digits('12:04', style: Nx.uiSmall.copyWith(fontSize: 9.5))),
            ],
          ),
        ],
      ),
    );

Widget _prayListen() => Row(
      children: [
        Expanded(child: _agpeyaPrayer()),
        const SizedBox(width: 10),
        Expanded(child: _audioMini()),
      ],
    );

// ============================ البديل ١ ============================
Widget variant1() => _shell(children: [
      _sec(265, _bibleHero()),
      const SizedBox(height: 10),
      _sec(72, _continueReading()),
      const SizedBox(height: 10),
      _sec(88, _continueAudio()),
      const SizedBox(height: 10),
      _sec(108, _dailyReadings()),
      const SizedBox(height: 10),
      _sec(118, _twoCards()),
      const SizedBox(height: 10),
      _sec(80, _verseOfDay()),
    ]);

// ============================ البديل ٢ ============================
Widget variant2() => _shell(children: [
      _sec(55, _greeting(title: 'مساء الخير يا ماركو', sub: '٣ كيهك · السبت ١٢ ديسمبر')),
      const SizedBox(height: 10),
      _sec(225, _continueAudio(hero: true)),
      const SizedBox(height: 10),
      _sec(200, _bibleHero(compact: true)),
      const SizedBox(height: 10),
      _sec(80, _narratorRow()),
      const SizedBox(height: 10),
      _sec(95, _agpeyaPrayer()),
      const SizedBox(height: 10),
      _sec(105, _dailyReadings(rows: 2)),
      const SizedBox(height: 10),
      _sec(40, _verseOfDay(small: true)),
    ]);

// ============================ البديل ٣ ============================
Widget variant3() => _shell(children: [
      _sec(65, _greeting(title: 'نهارك مبارك يا ماركو', sub: 'السبت ١٢ ديسمبر · ٣ كيهك ١٧٤٣')),
      const SizedBox(height: 10),
      _sec(215, _bibleHero()),
      const SizedBox(height: 10),
      _sec(150, _prayListen()),
      const SizedBox(height: 10),
      _sec(135, _churchDay()),
      const SizedBox(height: 10),
      _sec(105, _libraryRow()),
      const SizedBox(height: 10),
      _sec(80, _progress()),
      const SizedBox(height: 10),
      _sec(50, _verseOfDay(small: true)),
    ]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('xyz.luan/audioplayers');
  setUpAll(() async {
    final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    m.setMockMethodCallHandler(audio, (c) async => null);
    SharedPreferences.setMockInitialValues({
      'lastBook': 'يوحنا',
      'lastChapter': 3,
      'recentReads': ['43|3|100'],
    });
    await loadCairo();
    for (final e in {
      'Amiri': ['Amiri-Regular.ttf', 'Amiri-Bold.ttf'],
      'Almarai': ['Almarai-Regular.ttf', 'Almarai-Bold.ttf'],
      'Alexandria': ['Alexandria-300.ttf', 'Alexandria-400.ttf'],
      'ReadexPro': ['ReadexPro-200.ttf', 'ReadexPro-400.ttf'],
    }.entries) {
      final loader = FontLoader(e.key);
      for (final f in e.value) {
        loader.addFont(rootBundle.load('assets/fonts/$f'));
      }
      await loader.load();
    }
    await AppState.init();
    await Bible.load();
  });

  testWidgets('home variants', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final prevOnError = FlutterError.onError;
    FlutterError.onError = (d) {
      final x = d.exceptionAsString().split('\n').first;
      if (x.contains('MissingPluginException') || x.contains('UnimplementedError') || x.contains('Unable to load asset') || x.contains('Timer is still pending')) return;
      debugPrint('FLERR var: $x');
    };
    addTearDown(() => FlutterError.onError = prevOnError);

    Future<void> shot(Widget w, String n) async {
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(() async {
        await tester.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: Nx.navyDeep,
            colorScheme: const ColorScheme.dark(primary: Nx.cyan, secondary: Nx.cyan, surface: Nx.navy, onSurface: Nx.ink),
            textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
          ),
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c).copyWith(textScaler: const TextScaler.linear(0.92)),
            child: Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox())),
          home: w,
        ));
        await Future<void>.delayed(const Duration(milliseconds: 600));
      });
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('full/home-$n.png'));
    }

    await shot(variant1(), 'v1');
    await shot(variant2(), 'v2');
    await shot(variant3(), 'v3');
  });
}
