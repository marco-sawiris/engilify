import 'package:flutter/material.dart';

import 'app_state.dart';
import 'bible.dart';
import 'screens/home_screen.dart';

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
        colorScheme: const ColorScheme.dark(primary: gold),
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
        if (snap.hasError) {
          return Scaffold(
            backgroundColor: deepNavy,
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off, color: cyan, size: 48),
                      const SizedBox(height: 18),
                      const Text(
                        'ملفات المحتوى المحلي غير مكتملة',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'لم يتم تحميل الكتاب المقدس كاملًا. راجع تعليمات تجهيز ملفات النسخة المحلية، وتأكد من وجود ملفي bible.json وdeutero.json الصحيحين. لم يتم استخدام عينة بديلة.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, height: 1.8),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${snap.error}',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: cyan, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: deepNavy,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.auto_stories, color: gold, size: 56),
                  const SizedBox(height: 18),
                  const Text('Engilify',
                      style: TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('بدل ما تسمع سبوتفاي اسمع الانجيل',
                      style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7))),
                  const SizedBox(height: 26),
                  const SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(color: gold, strokeWidth: 2),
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
