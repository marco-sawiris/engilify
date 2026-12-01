import '../remote_video.dart';
import 'package:flutter/material.dart';

import '../app_state.dart';
import '../audio.dart';
import '../bible.dart';
import '../tracks.dart';
import '../widgets.dart';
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

  List<BgTheme> _bgChoices() => AppState.backgrounds
      .where((b) => !RemoteVideo.isRemote(b.video) || RemoteVideo.has(RemoteVideo.nameOf(b.video!)))
      .toList();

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
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                  children: [
                    _sectionHeading(fg, '١', 'اختر الخلفية'),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 132,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _bgChoices().length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final b = _bgChoices()[i];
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
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  width: 78,
                                  height: 104,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: b.id == _bg ? accentNow() : Colors.white24, width: b.id == _bg ? 2.4 : 1),
                                    boxShadow: b.id == _bg
                                        ? [BoxShadow(color: accentNow().withValues(alpha: 0.22), blurRadius: 12, spreadRadius: 1)]
                                        : null,
                                    image: b.asset != null
                                        ? DecorationImage(image: AssetImage(b.asset!), fit: BoxFit.cover)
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
                                              color: accentNow(),
                                              shape: BoxShape.circle,
                                              boxShadow: [BoxShadow(color: accentNow().withValues(alpha: 0.35), blurRadius: 8)],
                                            ),
                                            child: const Icon(Icons.check_rounded, size: 15, color: Color(0xFF06111F)),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: 78,
                                  child: Text(b.label,
                                      style: TextStyle(color: fg, fontSize: 10),
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis),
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
                        ...AppState.ambients.map((a) => _chip(a.id, a.label, fg)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (widget.track.bookName != null)
                      GlassCard(
                        child: Row(
                          children: [
                            Icon(Icons.menu_book, color: accentNow(), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'هيقرأ: ${widget.track.bookName} ${widget.track.chapter} — النص كامل مع تظليل الكلمات أثناء القراءة.',
                                style: TextStyle(color: fg, fontSize: 12.5, height: 1.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accentNow(),
                      foregroundColor: const Color(0xFF0B1220),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () {
                      final i = widget.track.bookName == null ? -1 : Bible.indexOfBook(widget.track.bookName!);
                      if (i < 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('النص لهذا التسجيل لسه مش مضاف')),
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
                    child: const Text('ابدأ القراءة الآن',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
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
    child: Row(children: [
      Container(width: 27, height: 27, decoration: BoxDecoration(color: accentNow().withValues(alpha: 0.14), borderRadius: BorderRadius.circular(9), border: Border.all(color: accentNow().withValues(alpha: 0.3))), child: Center(child: Text(number, style: TextStyle(color: accentNow(), fontWeight: FontWeight.w800, fontSize: 12))),
      ),
      const SizedBox(width: 9),
      Text(label, style: TextStyle(color: fg, fontSize: 15.5, fontWeight: FontWeight.w800)),
    ]),
  );

  Widget _chip(String id, String label, Color fg) {
    final on = id == _ambient;
    return GestureDetector(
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: on ? accentNow().withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? accentNow() : Colors.white24),
        ),
        child: Text(label, style: TextStyle(fontSize: 12.5, color: on ? accentNow() : fg)),
      ),
    );
  }
}
