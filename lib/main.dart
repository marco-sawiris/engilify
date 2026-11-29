import 'dart:convert';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

const gold = Color(0xFFD8A94E);
const deepNavy = Color(0xFF081120);

class Bg {
  final String id, name;
  final String? asset;
  final Color? color;
  final String credit;
  const Bg(this.id, this.name, {this.asset, this.color, required this.credit});
}

const bgs = <Bg>[
  Bg('night', 'سماء الليل', asset: 'assets/bg/bg-night.jpg', credit: 'خلفية مولّدة'),
  Bg('dawn', 'الفجر', asset: 'assets/bg/bg-dawn.jpg', credit: 'خلفية مولّدة'),
  Bg('sea', 'البحر', asset: 'assets/bg/bg-sea.jpg', credit: 'خلفية مولّدة'),
  Bg('forest', 'الغابة', asset: 'assets/bg/bg-forest.jpg', credit: 'خلفية مولّدة'),
  Bg('mountains', 'الجبال', asset: 'assets/bg/bg-mountains.jpg', credit: 'خلفية مولّدة'),
  Bg('desert', 'البرية', asset: 'assets/bg/bg-desert.jpg', credit: 'خلفية مولّدة'),
  Bg('clouds', 'السحاب', asset: 'assets/bg/bg-clouds.jpg', credit: 'خلفية مولّدة'),
  Bg('fog', 'ضباب الغابة', asset: 'assets/bg/photo-forest-fog.jpg', credit: 'US Forest Service (ملك عام)'),
  Bg('mist', 'ضباب الجبال', asset: 'assets/bg/photo-mist-mountains.jpg', credit: 'pixellaphoto (CC0)'),
  Bg('sunset', 'غروب البحر', asset: 'assets/bg/photo-sea-sunset.jpg', credit: 'bowo.nugroho (ملك عام)'),
  Bg('c-navy', 'كحلي سادة', color: Color(0xFF0A1628), credit: 'لون سادة'),
  Bg('c-black', 'أسود سادة', color: Color(0xFF050505), credit: 'لون سادة'),
  Bg('c-green', 'أخضر سادة', color: Color(0xFF0E241A), credit: 'لون سادة'),
  Bg('c-purple', 'بنفسجي سادة', color: Color(0xFF1D1430), credit: 'لون سادة'),
  Bg('c-brown', 'بني سادة', color: Color(0xFF241A12), credit: 'لون سادة'),
];

Bg bgById(String id) => bgs.firstWhere((b) => b.id == id, orElse: () => bgs.first);

/// Global, simple app state.
class AppState {
  static final bgId = ValueNotifier<String>('night');
  static final ambientId = ValueNotifier<String>('none');
  static final ambientVolume = ValueNotifier<double>(0.5);
  static AudioPlayer? _ambientPlayer;
  static Map<String, List<String>> verses = {};

  static Future<void> loadVerses() async {
    final raw = await rootBundle.loadString('assets/vd_text.json');
    final map = json.decode(raw) as Map<String, dynamic>;
    verses = map.map((k, v) => MapEntry(k, (v as List).cast<String>()));
  }

  static Future<void> applyAmbient() async {
    final id = ambientId.value;
    if (id == 'none') {
      await _ambientPlayer?.stop();
      return;
    }
    _ambientPlayer ??= AudioPlayer()..setReleaseMode(ReleaseMode.loop);
    final p = _ambientPlayer!;
    await p.setVolume(ambientVolume.value);
    await p.play(AssetSource('audio/$id.ogg'));
  }
}

class Track {
  final String title, subtitle, audio;
  final String? image, textKey;
  final String? placeholder;
  const Track({required this.title, required this.subtitle, required this.audio, this.image, this.textKey, this.placeholder});
}

const tracks = <Track>[
  Track(
    title: 'إنجيل مرقس - الإصحاح الأول',
    subtitle: 'القمص برسوم إسحاق',
    audio: 'audio/barsoum-mark1.ogg',
    image: 'assets/img/barsoum.jpg',
    textKey: 'mark1',
  ),
  Track(
    title: 'إنجيل مرقس - الإصحاح الأول',
    subtitle: 'د. عادل ناشي',
    audio: 'audio/nasshi-mark1.ogg',
    image: 'assets/img/nasshi.jpg',
    textKey: 'mark1',
  ),
  Track(
    title: 'مزمور باكر (مزمور ١)',
    subtitle: 'صلاة باكر - الأجبية',
    audio: 'audio/agpeya-bakr-psalm1.ogg',
    textKey: 'psalm1',
  ),
  Track(
    title: 'من صلاة باكر',
    subtitle: 'الأجبية',
    audio: 'audio/agpeya-bakr-part1.ogg',
    placeholder: 'النص الكامل للأجبية يُضاف بعد اعتماد مصدر حرّ وواضح الحقوق.',
  ),
];

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EngilifyApp());
}

class EngilifyApp extends StatelessWidget {
  const EngilifyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'انجيلفاي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: deepNavy,
        colorScheme: const ColorScheme.dark(primary: gold),
        textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Amiri'),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox(),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    AppState.loadVerses();
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/bg/bg-night.jpg', fit: BoxFit.cover),
          Container(color: Colors.black.withOpacity(0.45)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84, height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: gold, width: 1.6),
                    color: Colors.white.withOpacity(0.05),
                  ),
                  child: const Icon(Icons.menu_book_rounded, color: gold, size: 40),
                ),
                const SizedBox(height: 20),
                const Text('انجيلفاي', style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 10),
                Text('بدل ما تسمع سبوتيفاي اسمع الانجيل',
                    style: TextStyle(fontSize: 17, color: Colors.white.withOpacity(0.75))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _card(BuildContext context, {required Track track, String? tag}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PlayerScreen(track: track))),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: gold.withOpacity(0.15),
                    backgroundImage: track.image != null ? AssetImage(track.image!) : null,
                    child: track.image == null ? const Icon(Icons.music_note, color: gold) : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(track.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(track.subtitle, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.65))),
                      ],
                    ),
                  ),
                  const Icon(Icons.play_circle_fill, color: gold, size: 34),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
        child: Text(t, style: const TextStyle(fontSize: 18, color: gold, fontWeight: FontWeight.bold)),
      );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppState.bgId,
      builder: (context, id, _) {
        final bg = bgById(id);
        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (bg.asset != null)
                Image.asset(bg.asset!, fit: BoxFit.cover)
              else
                Container(color: bg.color),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.35), Colors.black.withOpacity(0.72)],
                  ),
                ),
              ),
              SafeArea(
                child: ListView(
                  children: [
                    const SizedBox(height: 18),
                    const Center(child: Text('انجيلفاي', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold))),
                    Center(
                      child: Text('بدل ما تسمع سبوتيفاي اسمع الانجيل',
                          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
                    ),
                    _section('الإنجيل المقدس'),
                    _card(context, track: tracks[0]),
                    _card(context, track: tracks[1]),
                    _section('الأجبية'),
                    _card(context, track: tracks[2]),
                    _card(context, track: tracks[3]),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
                        icon: const Icon(Icons.info_outline, color: gold),
                        label: const Text('عن التطبيق والمصادر', style: TextStyle(color: gold, fontSize: 16)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class PlayerScreen extends StatefulWidget {
  final Track track;
  const PlayerScreen({super.key, required this.track});
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final player = AudioPlayer();
  Duration dur = Duration.zero;
  Duration pos = Duration.zero;
  bool playing = false;

  @override
  void initState() {
    super.initState();
    player.onDurationChanged.listen((d) => setState(() => dur = d));
    player.onPositionChanged.listen((p) => setState(() => pos = p));
    player.onPlayerStateChanged.listen((s) => setState(() => playing = s == PlayerState.playing));
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (playing) {
      await player.pause();
    } else {
      await player.play(AssetSource(widget.track.audio));
    }
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _openThemes() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF101C30),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الخلفية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              SizedBox(
                height: 170,
                child: GridView.count(
                  crossAxisCount: 5,
                  mainAxisSpacing: 8, crossAxisSpacing: 8,
                  children: bgs.map((b) {
                    return GestureDetector(
                      onTap: () {
                        AppState.bgId.value = b.id;
                        Navigator.pop(context);
                      },
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppState.bgId.value == b.id ? gold : Colors.white24,
                                  width: AppState.bgId.value == b.id ? 2 : 1,
                                ),
                                image: b.asset != null
                                    ? DecorationImage(image: AssetImage(b.asset!), fit: BoxFit.cover)
                                    : null,
                                color: b.color,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(b.name, style: const TextStyle(fontSize: 9), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ambientRow() {
    const items = [
      ('wind', 'رياح', Icons.air),
      ('rain', 'مطر', Icons.water_drop),
      ('waves', 'أمواج', Icons.waves),
      ('crickets', 'صوت الليل', Icons.nightlight_round),
    ];
    return ValueListenableBuilder<String>(
      valueListenable: AppState.ambientId,
      builder: (context, sel, _) {
        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (id, name, icon) in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      avatar: Icon(icon, size: 16, color: sel == id ? Colors.black : gold),
                      label: Text(name, style: TextStyle(fontSize: 12, color: sel == id ? Colors.black : Colors.white)),
                      selected: sel == id,
                      selectedColor: gold,
                      backgroundColor: Colors.white.withOpacity(0.08),
                      onSelected: (on) {
                        AppState.ambientId.value = on ? id : 'none';
                        AppState.applyAmbient();
                      },
                    ),
                  ),
              ],
            ),
            if (sel != 'none')
              SizedBox(
                width: 220,
                child: ValueListenableBuilder<double>(
                  valueListenable: AppState.ambientVolume,
                  builder: (context, v, _) => Slider(
                    value: v, min: 0, max: 1, activeColor: gold,
                    onChanged: (nv) {
                      AppState.ambientVolume.value = nv;
                      AppState.applyAmbient();
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.track;
    final lines = t.textKey != null ? (AppState.verses[t.textKey] ?? const <String>[]) : null;
    return ValueListenableBuilder<String>(
      valueListenable: AppState.bgId,
      builder: (context, id, _) {
        final bg = bgById(id);
        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (bg.asset != null)
                Image.asset(bg.asset!, fit: BoxFit.cover)
              else
                Container(color: bg.color),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(0.3), Colors.black.withOpacity(0.75)],
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(icon: const Icon(Icons.arrow_back_ios_new), onPressed: () => Navigator.pop(context)),
                        const Spacer(),
                        IconButton(icon: const Icon(Icons.photo_library_outlined, color: gold), onPressed: _openThemes),
                      ],
                    ),
                    if (t.image != null)
                      CircleAvatar(radius: 42, backgroundImage: AssetImage(t.image!)),
                    const SizedBox(height: 8),
                    Text(t.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(t.subtitle, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7))),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: Colors.white.withOpacity(0.12)),
                              ),
                              child: SingleChildScrollView(
                                child: lines != null
                                    ? Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          for (var i = 0; i < lines.length; i++)
                                            Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 5),
                                              child: Text.rich(
                                                TextSpan(children: [
                                                  TextSpan(
                                                    text: '${i + 1} ',
                                                    style: const TextStyle(color: gold, fontSize: 13),
                                                  ),
                                                  TextSpan(
                                                    text: lines[i],
                                                    style: const TextStyle(fontSize: 18, height: 1.9, color: Colors.white),
                                                  ),
                                                ]),
                                              ),
                                            ),
                                        ],
                                      )
                                    : Center(
                                        child: Text(
                                          t.placeholder ?? '',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.65), height: 1.8),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Text(_fmt(pos), style: const TextStyle(fontSize: 11)),
                          Expanded(
                            child: Slider(
                              value: pos.inSeconds.toDouble().clamp(0, dur.inSeconds.toDouble() + 1),
                              max: (dur.inSeconds + 1).toDouble(),
                              activeColor: gold,
                              onChanged: (v) => player.seek(Duration(seconds: v.toInt())),
                            ),
                          ),
                          Text(_fmt(dur), style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: _toggle,
                      child: Container(
                        width: 66, height: 66,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle, color: gold,
                          boxShadow: [BoxShadow(color: gold.withOpacity(0.35), blurRadius: 18)],
                        ),
                        child: Icon(playing ? Icons.pause : Icons.play_arrow, color: Colors.black, size: 36),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _ambientRow(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Widget _item(String title, String body) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: gold, fontSize: 15, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(body, style: TextStyle(fontSize: 14, height: 1.7, color: Colors.white.withOpacity(0.85))),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: deepNavy,
        title: const Text('عن التطبيق'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 10),
          _item('انجيلفاي', 'بدل ما تسمع سبوتيفاي اسمع الانجيل.\nنسخة اختبار خاصة - غير منشورة.'),
          _item('الأصوات',
              'القمص برسوم إسحاق: تسجيلات من قناته على ساوندكلاود (soundcloud.com/barsoum_elkomos_eshak).\n'
              'د. عادل ناشي: تسجيل دار الكتاب المقدس.\n'
              'الأجبية: تسجيلات صلاة باكر بصوت القمص برسوم إسحاق من ساوندكلاود.\n'
              'الحقوق: التسجيلات مضمنة للاختبار الخاص فقط، وسيُطلب الإذن الرسمي من أصحابها قبل أي نشر.'),
          _item('النص',
              'نص الكتاب المقدس: ترجمة فان دايك (١٨٦٥) - ملك عام (Public Domain)، '
              'المصدر: ebible.org عبر مستودع bible-data (مصدر موثّق).'),
          _item('الخلفيات',
              'سماء الليل، الفجر، البحر، الغابة، الجبال، البرية، السحاب: خلفيات مولّدة خصيصاً للتطبيق.\n'
              'ضباب الغابة: US Forest Service - ملك عام.\n'
              'ضباب الجبال: pixellaphoto - CC0.\n'
              'غروب البحر: bowo.nugroho - ملك عام.\n'
              'الألوان السادة: بدون حقوق.'),
          _item('الأصوات المحيطة', 'الرياح والمطر والأمواج وصوت الليل: مولّدة خصيصاً للتطبيق، بلا حقوق.'),
          _item('الخط', 'خط أميري (Amiri) - رخصة الخطوط المفتوحة OFL - مشروع Amiri (aliftype).'),
          _item('الحالة', 'نسخة أولى للعرض على القمص برسوم إسحاق لطلب الإذن والمباركة قبل أي إصدار عام.'),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
