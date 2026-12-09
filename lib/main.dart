import 'package:flutter/material.dart';

import 'app_state.dart';
import 'bible.dart';
import 'screens/home_screen.dart';
import 'widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EngilifyApp());
}

class EngilifyApp extends StatelessWidget {
  const EngilifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Engilify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.dark, fontFamily: 'Cairo').copyWith(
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
            foregroundColor: lbni,
            backgroundColor: navy.withValues(alpha: 0.72),
            side: BorderSide(color: glassBorderHi),
            shadowColor: cyan.withValues(alpha: 0.12),
            elevation: 1,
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
            backgroundColor: navy.withValues(alpha: 0.28),
            shadowColor: cyan.withValues(alpha: 0.10),
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(appControlRadius)),
            textStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, appButtonHeight),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            foregroundColor: cyan,
            backgroundColor: navy.withValues(alpha: 0.20),
            side: BorderSide(color: glassBorder.withValues(alpha: 0.65)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(appControlRadius)),
            textStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        iconButtonTheme: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: lbni,
            backgroundColor: navy.withValues(alpha: 0.52),
            side: BorderSide(color: glassBorderHi.withValues(alpha: 0.78)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            shadowColor: cyan.withValues(alpha: 0.10),
            elevation: 1,
            minimumSize: const Size(42, 42),
            maximumSize: const Size(48, 48),
            padding: const EdgeInsets.all(10),
            tapTargetSize: MaterialTapTargetSize.padded,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        splashFactory: InkSparkle.splashFactory,
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Cairo'),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox(),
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

  @override
  void initState() {
    super.initState();
    _ready = _init();
  }

  Future<void> _init() async {
    await AppState.init();
    await Bible.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: deepNavy,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SplashLoader(size: 78),
                  const SizedBox(height: 18),
                  const Text('Engilify',
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('بدل ما تسمع سبوتفاي اسمع الانجيل',
                      style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7))),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: 92,
                    height: 2,
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.white.withValues(alpha: 0.10),
                      color: cyan,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return const HomeScreen();
      },
    );
  }
}
