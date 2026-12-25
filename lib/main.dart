import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemChrome, SystemUiMode, SystemUiOverlayStyle, Brightness;

import 'app_state.dart';
import 'widgets.dart' show BgBackdrop;
import 'highlights.dart';
import 'bible.dart';
import 'package:audioplayers/audioplayers.dart';

import 'newui/v3/live_pages.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // من أول الشاشة لآخرها (ماركو ٢٠/١٢): التطبيق بيرسم ورا شريط الحالة وشريط
  // التنقل، والشريطين شفافين.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Color(0x00000000),
    systemNavigationBarColor: Color(0x00000000),
    systemNavigationBarDividerColor: Color(0x00000000),
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.light,
    // أندرويد ١٠+ بيرسم سكام غامق لوحده ورا شريط التنقل/الحالة لما اللون
    // شفاف — ده اللي كان بيبان شريط أسود تحت وفوق (ماركو ٢٥/١٢).
    systemStatusBarContrastEnforced: false,
    systemNavigationBarContrastEnforced: false,
  ));
  runApp(const EngilifyApp());
}

class EngilifyApp extends StatelessWidget {
  const EngilifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Engilify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Cairo')
          .copyWith(
        // مفيش أي تلوين عند اللمس (ماركو ١٧/١٢): لا ink splash ولا highlight.
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        primaryTextTheme: ThemeData.dark().primaryTextTheme.apply(fontFamily: 'Cairo'),
        scaffoldBackgroundColor: deepNavy,
        colorScheme: const ColorScheme.dark(
          primary: cyan,
          secondary: cyan,
          surface: navy,
          onSurface: lbni,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, appButtonHeight),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(appControlRadius)),
            textStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, appButtonHeight),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            foregroundColor: lbni,
            side: BorderSide(color: glassBorderHi),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(appControlRadius)),
            textStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, appButtonHeight),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            foregroundColor: cyan,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(appControlRadius)),
            textStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: cyan,
            minimumSize: const Size(appButtonHeight, appButtonHeight),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          hintStyle: TextStyle(color: lbni.withValues(alpha: 0.48)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(appControlRadius),
            borderSide: BorderSide(color: glassBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(appControlRadius),
            borderSide: const BorderSide(color: cyan, width: 1.4),
          ),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: QuietTransition(), TargetPlatform.iOS: QuietTransition(), TargetPlatform.windows: QuietTransition(), TargetPlatform.macOS: QuietTransition(), TargetPlatform.linux: QuietTransition()}),
        splashFactory: NoSplash.splashFactory,
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        // الخلفية المختارة من الإعدادات بترسم ورا كل الشاشات (مش القارئ بس).
        child: ValueListenableBuilder<String>(
          valueListenable: AppState.bgId,
          builder: (context, id, __) {
            final bg = AppState.bgById(id);
            final body = child ?? const SizedBox();
            // الخلفية بترسم دايمًا — الزجاج محتاج صورة وراه (ماركو ١٩/١٢).
            // الخلفية full-bleed ورا الأشرطة. الـSafeArea بتبقى جوه كل شاشة
            // (المحتوى بس هو اللي بيدخل جوه الأشرطة)، عشان صورة الرئيسية
            // تفضل من أول بكسل لآخر بكسل (ماركو ٢٠/١٢).
            return Stack(fit: StackFit.expand, children: [
              // لون غامق تحت كل حاجة: أي بكسل ماوصلتلوش الصورة يبقى كحلي
              // التطبيق مش أسود (ماركو ٢٠/١٢: «من أول بكسل لآخر بكسل»).
              const Positioned.fill(child: ColoredBox(color: deepNavy)),
              Positioned.fill(
                  child: BgBackdrop(bg: bg, child: const SizedBox.expand())),
              body,
            ]);
          },
        ),
      ),
      home: const _Boot(),
    );
  }
}

class QuietTransition extends PageTransitionsBuilder {
  const QuietTransition();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(opacity: curved, child: SlideTransition(position: Tween<Offset>(begin: const Offset(.025, 0), end: Offset.zero).animate(curved), child: child));
  }
}

class _Boot extends StatefulWidget {
  const _Boot();

  @override
  State<_Boot> createState() => _BootState();
}

class _BootState extends State<_Boot> {
  late Future<void> _ready;
  final _progress = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    // سقف زمني للإقلاع: لو أي خطوة علّقت (تحميل/فيديو/قراءة ملف)، الشاشة
    // بتكمل للرئيسية بدل ما تفضل على التحميل للأبد (ماركو ٢٠/١٢).
    _ready = _init().timeout(const Duration(seconds: 20), onTimeout: () {
      _progress.value = 1.0;
    });
  }

  // مدة السبلاش = طول المقطع الحقيقي + ثانية (بتتحدّث أول ما المدة تتعرف؛ القيمة الابتدائية للمقطع الحالي).
  int _splashMs = 11200;
  int _clipMs = 10200;

  Future<void> _init() async {
    final started = DateTime.now();
    final tone = _playTone();
    // العداد بيمشي مع الزمن عشان يوصل ١٠٠٪ مع نهاية المقطع + ثانية.
    final ticker = Timer.periodic(const Duration(milliseconds: 60), (_) {
      final t = DateTime.now().difference(started).inMilliseconds / _splashMs;
      _progress.value = t.clamp(0.0, 1.0); // خطي بالكامل، ومن غير حبس عند ٩٩٪
    });
    try {
      await AppState.init();
      Highlights.load();
      await Bible.load();
      await tone.timeout(Duration(milliseconds: _clipMs + 2000), onTimeout: () {});
      await Future<void>.delayed(const Duration(seconds: 1));
    } catch (e) {
      // فشل الإقلاع مايقفلش التطبيق: بنكمل للرئيسية بأي حالة اتجهزت.
      debugPrint('boot failed: $e');
    } finally {
      ticker.cancel();
    }
    _progress.value = 1.0;
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  /// بيكمّل لما المقطع يخلص (أو فورا لو الصوت فشل).
  Future<void> _playTone() async {
    try {
      final p = AudioPlayer();
      final done = Completer<void>();
      p.onPlayerComplete.listen((_) {
        if (!done.isCompleted) done.complete();
        p.dispose();
      });
      await p.setSource(AssetSource(splashSoundAsset));
      final d = await p.getDuration();
      if (d != null && d.inMilliseconds > 0) {
        _clipMs = d.inMilliseconds;
        _splashMs = _clipMs + 1000;
      }
      await p.setVolume(0.8);
      await p.resume();
      return done.future;
    } catch (_) {
      // الصوت اختياري: لو فشل بنكمّل من غيره.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (_, v, __) => SplashScreen(progress: v),
          );
        }
        return const V3HomePage();
      },
    );
  }
}
