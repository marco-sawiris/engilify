import 'package:flutter/material.dart';

import '../app_state.dart';
import '../glass.dart';
import '../audio.dart';
import '../bible.dart';
import '../tracks.dart';
import '../widgets.dart';
import 'nx_port_button.dart';
import 'reader_screen.dart';

class SetupScreen extends StatefulWidget {
  final Track track;
  const SetupScreen({super.key, required this.track});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late String _bg;
  late String _ambient;

  @override
  void initState() {
    super.initState();
    _bg = AppState.bgId.value;
    _ambient = AppState.ambientId.value;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(_bg);
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: widget.track.title, color: fg),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    appScreenGutter,
                    12,
                    appScreenGutter,
                    24,
                  ),
                  children: [
                    _sectionHeading(fg, '١', 'اختر الخلفية'),
                    const SizedBox(height: 12),
                    Builder(
                      builder: (context) {
                        final selected = AppState.backgrounds.firstWhere(
                          (b) => b.id == _bg,
                        );
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: SizedBox(
                            height: 154,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (selected.asset != null)
                                  Image.asset(
                                    selected.asset!,
                                    fit: BoxFit.cover,
                                  )
                                else
                                  ColoredBox(
                                    color:
                                        selected.color ??
                                        const Color(0xFF071B3B),
                                  ),
                                const DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0x18030B1C),
                                        Color(0xE8071B3B),
                                      ],
                                    ),
                                  ),
                                ),
                                PositionedDirectional(
                                  top: 12,
                                  end: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xCC071B3B),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: cyan.withValues(alpha: 0.55),
                                      ),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.check_circle_rounded,
                                          color: cyan,
                                          size: 14,
                                        ),
                                        SizedBox(width: 5),
                                        Text(
                                          'الخلفية المختارة',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontFamily: 'Cairo',
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                PositionedDirectional(
                                  start: 15,
                                  end: 15,
                                  bottom: 13,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              selected.label.replaceAll(
                                                ' (فيديو)',
                                                '',
                                              ),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontFamily: 'Cairo',
                                                fontSize: 17,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              selected.video != null
                                                  ? 'خلفية مرئية متحركة'
                                                  : 'خلفية القراءة الحالية',
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontFamily: 'Cairo',
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (selected.video != null)
                                        const Icon(
                                          Icons.play_circle_outline_rounded,
                                          color: cyan,
                                          size: 28,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 142,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AppState.backgrounds.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final b = AppState.backgrounds[i];
                          return GestureDetector(
                            onTap: () {
                              setState(() => _bg = b.id);
                              AppState.setBg(b.id);
                              if (b.ambient != 'none' && _ambient == 'none') {
                                setState(() => _ambient = b.ambient);
                                AppState.setAmbient(b.ambient);
                                AmbientEngine.instance.play(b.ambient);
                              }
                            },
                            child: Column(
                              children: [
                                GlassImageFrame(
                                  width: 84,
                                  height: 110,
                                  radius: 16,
                                  selected: b.id == _bg,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    curve: Curves.easeOutCubic,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      image: b.asset != null
                                          ? DecorationImage(
                                              image: AssetImage(b.asset!),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                      color: b.color,
                                    ),
                                    child: Stack(
                                      children: [
                                        if (b.id == _bg)
                                          PositionedDirectional(
                                            top: 7,
                                            end: 7,
                                            child: Container(
                                              width: 23,
                                              height: 23,
                                              decoration: BoxDecoration(
                                                color: cyan,
                                                shape: BoxShape.circle,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: cyan.withValues(
                                                      alpha: 0.35,
                                                    ),
                                                    blurRadius: 8,
                                                  ),
                                                ],
                                              ),
                                              child: const Icon(
                                                Icons.check_rounded,
                                                size: 15,
                                                color: Color(0xFF06111F),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: 78,
                                  child: Text(
                                    b.label,
                                    style: TextStyle(color: fg, fontSize: 10),
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    _sectionHeading(fg, '٢', 'اختر الصوت المحيط'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _chip('none', 'بدون صوت', fg),
                        ...AppState.ambients.map(
                          (a) => _chip(a.id, a.label, fg),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (widget.track.bookName != null)
                      GlassCard(
                        child: Row(
                          children: [
                            Icon(Icons.menu_book, color: cyan, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'هيقرأ: ${widget.track.bookName} ${widget.track.chapter} — النص كامل مع تظليل الكلمات أثناء القراءة.',
                                style: TextStyle(
                                  color: fg,
                                  fontSize: 12.5,
                                  height: 1.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  appScreenGutter,
                  6,
                  appScreenGutter,
                  appScreenGutter,
                ),
                child: Center(
                  child: NxPortButton(
                    label: 'ابدأ القراءة الآن',
                    icon: Icons.play_arrow_rounded,
                    ink: bg.light ? const Color(0xFF323232) : Colors.white,
                    onTap: () {
                      final i = widget.track.bookName == null
                          ? -1
                          : Bible.indexOfBook(widget.track.bookName!);
                      if (i < 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('النص لهذا التسجيل لسه مش مضاف'),
                          ),
                        );
                        return;
                      }
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReaderScreen(
                            bookIndex: i,
                            chapter: widget.track.chapter ?? 1,
                            track: widget.track,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeading(Color fg, String number, String label) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 2),
    child: Row(
      children: [
        Container(
          width: 27,
          height: 27,
          decoration: BoxDecoration(
            color: cyan.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: cyan.withValues(alpha: 0.3)),
          ),
          child: Center(
            child: Text(
              number,
              style: TextStyle(
                color: cyan,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  Widget _chip(String id, String label, Color fg) {
    final on = id == _ambient;
    return PressScale(
      onTap: () {
        setState(() => _ambient = id);
        AppState.setAmbient(id);
        if (id == 'none') {
          AmbientEngine.instance.stop();
        } else {
          AmbientEngine.instance.play(id);
        }
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: appButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: on
              ? cyan.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? cyan : Colors.white24),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 12.5, color: on ? cyan : fg),
        ),
      ),
    );
  }
}
