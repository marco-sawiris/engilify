import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';

import '../app_state.dart';
import '../glass.dart';
import '../audio.dart';
import '../bible.dart';
import '../tracks.dart';
import '../widgets.dart';
import 'nx_port_button.dart';
import 'reader_screen.dart';
import '../newui/widgets.dart' show NxPressable;
import '../newui/tokens.dart' show Nx;
import '../newui/widgets.dart' show NxGlassCard;

/// إعداد القراءة — صفحة واحدة بالطول (تنسيق ag66): كارت «كل حاجة جاهزة»،
/// صفوف الإعدادات، صف حجم الخط، والزر تحت. الصفوف بتفتح الشيت بتاعها.
class SetupScreen extends StatefulWidget {
  /// اختياري: صفحة الإعداد بتتفتح من صفحة القراءة (بمسار) ومن الإعدادات
  /// (من غير مسار). لو مفيش مسار، صفوف القارئ و«هيقرأ» بتطلع «—».
  final Track? track;
  const SetupScreen({super.key, this.track});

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

  String get _ambientLabel {
    if (_ambient == 'none') return 'بدون صوت';
    for (final a in AppState.ambients) {
      if (a.id == _ambient) return a.label;
    }
    return 'بدون صوت';
  }

  String get _willRead {
    final b = widget.track?.bookName;
    if (b == null) return '—';
    return '$b ${widget.track?.chapter ?? 1}';
  }

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(_bg);
    final fg = textOn(bg);
    final selected = AppState.backgrounds.firstWhere((b) => b.id == _bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'إعداد القراءة', color: fg),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    appScreenGutter,
                    8,
                    appScreenGutter,
                    20,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 2),
                      child: Text(
                        'كل حاجة جاهزة',
                        style: TextStyle(
                          color: fg,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _previewCard(selected),
                    const SizedBox(height: 12),
                    NxGlassCard(
                      radius: Nx.rCard,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          _row(
                            fg,
                            Icons.wallpaper_rounded,
                            'الخلفية',
                            selected.label.replaceAll(' (فيديو)', ''),
                            onTap: _showBgSheet,
                          ),
                          _divider(),
                          _row(
                            fg,
                            Icons.graphic_eq_rounded,
                            'الصوت المحيط',
                            _ambientLabel,
                            onTap: _showAmbientSheet,
                          ),
                          _divider(),
                          _row(
                            fg,
                            Icons.record_voice_over_rounded,
                            'القارئ',
                            widget.track?.subtitle ?? '—',
                          ),
                          _divider(),
                          _row(
                            fg,
                            Icons.menu_book_rounded,
                            'هيقرأ',
                            _willRead,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    NxGlassCard(
                      radius: Nx.rCard,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: _row(
                        fg,
                        Icons.text_fields_rounded,
                        'حجم الخط',
                        '\u2066${(AppState.fontScale.value * 100).round()}٪\u2069',
                        onTap: _showFontSheet,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  appScreenGutter,
                  4,
                  appScreenGutter,
                  appScreenGutter,
                ),
                child: Center(
                  child: NxPortButton(
                    label: 'ابدأ القراءة الآن',
                    icon: Icons.play_arrow_rounded,
                    ink: bg.light ? const Color(0xFF04122A) : Colors.white,
                    onTap: () {
                      final bn = widget.track?.bookName;
                      final i = bn == null ? -1 : Bible.indexOfBook(bn);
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
                            chapter: widget.track?.chapter ?? 1,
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

  // ------------------------------------------------------------- كارت المعاينة

  Widget _previewCard(BgTheme selected) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: SizedBox(
      height: 148,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (selected.asset != null)
            Image.asset(selected.asset!, fit: BoxFit.cover)
          else
            ColoredBox(color: selected.color ?? const Color(0xFF071B3B)),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x18030B1C), Color(0xE8071B3B)],
              ),
            ),
          ),
          PositionedDirectional(
            top: 12,
            end: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xCC071B3B),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: cyan.withValues(alpha: 0.55)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle_rounded, color: cyan, size: 14),
                  SizedBox(width: 4),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        selected.label.replaceAll(' (فيديو)', ''),
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Cairo',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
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

  // ------------------------------------------------------------- صفوف الإعدادات

  Widget _divider() => Container(
    height: 1,
    color: Colors.white.withValues(alpha: 0.06),
  );

  Widget _row(
    Color fg,
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  }) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: cyan, size: 20),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12.5),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return PressScale(onTap: onTap, child: row);
  }

  // ------------------------------------------------------------- الشيتات

  void _showBgSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
    // مفيش سُتْر أسود: الخلفية الحقيقية (فيديو/صورة) لازم تبان حوالين الشيت.
    barrierColor: Colors.transparent,
    elevation: 0,
      isScrollControlled: true,
      builder: (ctx) => GlassFrozen(child: StatefulBuilder(
        builder: (ctx, setSheet) => GlassSheetPanel(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'الخلفية',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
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
                      return NxPressable(
                        onTap: () {
                          setSheet(() => _bg = b.id);
                          setState(() => _bg = b.id);
                          AppState.setBg(b.id);
                          if (b.ambient != 'none' && _ambient == 'none') {
                            setSheet(() => _ambient = b.ambient);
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
                                            color: Color(0xFF04122A),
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
                                textAlign: TextAlign.center,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }

  void _showAmbientSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
    // مفيش سُتْر أسود: الخلفية الحقيقية (فيديو/صورة) لازم تبان حوالين الشيت.
    barrierColor: Colors.transparent,
    elevation: 0,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => GlassSheetPanel(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'الصوت المحيط',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip('none', 'بدون صوت', setSheet),
                    ...AppState.ambients.map(
                      (a) => _chip(a.id, a.label, setSheet),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFontSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
    // مفيش سُتْر أسود: الخلفية الحقيقية (فيديو/صورة) لازم تبان حوالين الشيت.
    barrierColor: Colors.transparent,
    elevation: 0,
      builder: (ctx) => GlassFrozen(child: StatefulBuilder(
        builder: (ctx, setSheet) => GlassSheetPanel(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text(
                      'حجم الخط',
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(AppState.fontScale.value * 100).round()}٪',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: cyan,
                    inactiveTrackColor: Colors.white24,
                    thumbColor: cyan,
                    overlayColor: cyan.withValues(alpha: 0.16),
                    trackHeight: 3,
                    tickMarkShape: SliderTickMarkShape.noTickMark,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 7),
                  ),
                  // glass-exempt: مدخل نطاق (Slider) مش زر؛ وظيفته ما اتغيّرتش.
                  child: Slider(
                    value: AppState.fontScale.value.clamp(0.8, 1.6),
                    min: 0.8,
                    max: 1.6,
                    divisions: 16,
                    onChanged: (v) {
                      AppState.setFontScale(v);
                      setSheet(() {});
                      setState(() {});
                    },
                  ),
                ),
                const Text(
                  'سَبِّحُوا الرَّبَّ يَا كُلَّ الأُمَمِ. جَمِّدُوهُ يَا كُلَّ الشُّعُوبِ.',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontFamily: 'Cairo', height: 1.9),
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }

  Widget _chip(String id, String label, StateSetter setSheet) {
    final on = id == _ambient;
    return PressScale(glass: true, selected: on, borderRadius: BorderRadius.circular(20), 
      onTap: () {
        setSheet(() => _ambient = id);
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: glassStrip(BoxDecoration(
          color: on
              ? cyan.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: on ? cyan : Colors.white24),
        )),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.5,
            color: on ? cyan : Colors.white,
          ),
        ),
      ),
    );
  }
}
