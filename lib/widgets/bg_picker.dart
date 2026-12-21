import 'package:flutter/material.dart';
import '../glass_core/glass_core.dart';
import 'package:video_player/video_player.dart';

import '../app_state.dart';
import '../soft_grad.dart';
import '../widgets.dart';
import '../newui/widgets.dart' show NxPressable;

/// متوسط سطوع بوستر خلفيات الفيديو (٠–٢٥٥) — مقاس بالكود من ملفات
/// assets/bg نفسها، مش تقدير.
const Map<String, double> _videoThumbLum = <String, double>{
  'rv-clouds': 151.7,
  'v-blue': 28.4,
  'v-appglow': 11.9,
  'rv-earth': 10.1,
  'rv-nightrain2': 44.8,
  'rv-night': 29.4,
  'v-icon': 53.1,
  'rv-bible': 63.6,
};

class BgPicker extends StatefulWidget {
  final VoidCallback onPick;

  /// لو متحدد: يعرض صور بس (false) أو فيديو بس (true) من غير تبويب داخلي.
  final bool? videos;

  /// شريط مربعات أفقي من غير أسماء (تحت اللوحة)، والقراءة فوقه لايف بالعرض الكامل.
  final bool strip;
  const BgPicker({
    super.key,
    required this.onPick,
    this.videos,
    this.strip = false,
  });
  @override
  State<BgPicker> createState() => BgPickerState();
}

class BgPickerState extends State<BgPicker> {
  late bool _videos =
      widget.videos ?? AppState.bgById(AppState.bgId.value).video != null;

  Widget _seg(String label, IconData icon, bool on, VoidCallback tap) {
    return Expanded(
      child: NxPressable(glass: true, selected: on, borderRadius: BorderRadius.circular(12), 
        onTap: tap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 44,
          decoration: glassStrip(BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: on
                ? accentNow().withValues(alpha: 0.22)
                : Colors.transparent,
            border: Border.all(
              color: on ? accentNow() : Colors.white24,
              width: on ? 1.5 : 1,
            ),
          )),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: on ? accentNow() : Colors.white70,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: on ? Colors.white : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fixed = widget.videos != null;
    final vids = widget.videos ?? _videos;
    final items = AppState.backgrounds
        .where((b) => vids ? b.video != null : b.video == null)
        .toList();
    final solids = items
        .where((b) => b.asset == null && b.video == null)
        .toList();
    final pics = items
        .where((b) => b.asset != null || b.video != null)
        .toList();
    if (widget.strip) return _stripView(pics);
    return Column(
      children: [
        if (!fixed) ...[
          Row(
            children: [
              _seg(
                'صور',
                Icons.image_outlined,
                !_videos,
                () => setState(() => _videos = false),
              ),
              const SizedBox(width: 10),
              _seg(
                'المشاهد المرئية',
                Icons.play_circle_outline,
                _videos,
                () => setState(() => _videos = true),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        ValueListenableBuilder<String>(
          valueListenable: AppState.bgId,
          builder: (context, sel, _) => Column(
            children: [
              if (solids.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    height: 62,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: solids.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) =>
                          _solidChip(solids[i], solids[i].id == sel),
                    ),
                  ),
                ),
              for (final g in const [
                ['scene-nature', 'الطبيعة والمناظر'],
                ['scene-night', 'الليل والإضاءة'],
                ['scene-church', 'أجواء كنسية'],
                ['storm-rain', 'المطر والعواصف'],
                ['fire-warm', 'النار والدفء'],
                ['sea-lake', 'البحر والبحيرات'],
                ['forest-nature', 'الغابات وأصوات الطبيعة'],
                ['sky-space', 'السماء والفضاء'],
                ['night-stars', 'الليل والنجوم'],
                ['glow-light', 'الوهج والخلفيات الضوئية'],
                ['travel', 'الحركة والسفر'],
              ])
                ..._bgSection(g[0], g[1], pics, sel),
            ],
          ),
        ),
      ],
    );
  }

  /// شريط أفقي من مربعات صغيرة متجاورة، مرتبة بالمجموعات (من غير فواصل ولا عناوين) ومن غير أسماء.
  Widget _stripView(List<BgTheme> pics) {
    const t = 78.0;
    const order = [
      'scene-nature',
      'scene-night',
      'scene-church',
      'storm-rain',
      'fire-warm',
      'sea-lake',
      'forest-nature',
      'sky-space',
      'night-stars',
      'glow-light',
      'travel',
      '',
    ];
    return ValueListenableBuilder<String>(
      valueListenable: AppState.bgId,
      builder: (context, sel, _) {
        final kids = <Widget>[];
        for (final g in order) {
          final list = pics.where((b) => b.group == g).toList();
          if (list.isEmpty) continue;
          for (final b in list) {
            kids.add(
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SizedBox(width: t, height: t, child: _bgCard(b, sel)),
              ),
            );
          }
        }
        return SizedBox(
          height: t + 4,
          child: ListView(scrollDirection: Axis.horizontal, children: kids),
        );
      },
    );
  }

  /// قسم واحد في شبكة الخلفيات: عنوان المجموعة ثم شبكتها.
  List<Widget> _bgSection(
    String key,
    String label,
    List<BgTheme> pics,
    String sel,
  ) {
    final list = pics
        .where((b) => (b.group.isEmpty ? '' : b.group) == key)
        .toList();
    if (list.isEmpty) return const [];
    return [
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1,
        ),
        itemCount: list.length,
        itemBuilder: (context, i) => _bgCard(list[i], sel),
      ),
      const SizedBox(height: 6),
    ];
  }

  /// كارت الخلفية: مربع بالظبط (١:١) والاسم فوق الصورة في شريط متدرّج،
  /// عشان الصورة تقرا كمربّع مش مستطيل طويل (طلب ماركو، ٤ ديسمبر).
  Widget _bgCard(BgTheme b, String sel) {
    final on = b.id == sel;
    final isVideo = b.video != null;

    // الصورة/الفيديو في طبقة لوحدها: الفيديو الغامق بيتفتح شوية في الكارت بس
    // عشان المستخدم يشوف هو بيختار إيه (المعاينة الحقيقية بتفضل زي ما هي).
    Widget media = Stack(
      fit: StackFit.expand,
      children: [
        if (b.asset != null)
          Image.asset(b.asset!, fit: BoxFit.cover)
        else
          ColoredBox(color: b.color ?? const Color(0xFF0B1220)),
        if (b.preview != null) _PreviewLoop(asset: b.preview!),
      ],
    );
    // متوسط سطوع بوستر كل خلفية فيديو، مقاس من الملفات نفسها (٠–٢٥٥).
    // اللي تحت ٧٠ بيتفتح في كارت الاختيار بس عشان المستخدم يشوف هو بيختار
    // إيه؛ الفيديوهات الفاتحة بتتساب زي ما هي (ماركو: الصور واضحة).
    if (isVideo && (_videoThumbLum[b.id] ?? 100) < 70) {
      media = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          1.5, 0, 0, 0, 20, //
          0, 1.5, 0, 0, 20, //
          0, 0, 1.5, 0, 20, //
          0, 0, 0, 1, 0, //
        ]),
        child: media,
      );
    }

    return NxPressable(glass: true, selected: on, borderRadius: BorderRadius.circular(14), 
      onTap: () {
        AppState.setBg(b.id);
        widget.onPick();
      },
      child: Container(
        decoration: glassStrip(BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: on ? accentNow() : Colors.white24,
            width: on ? 2 : 1,
          ),
          color: b.color,
        )),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            children: [
              Positioned.fill(child: media),
              if (isVideo)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.45),
                      border: Border.all(color: Colors.white54),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                ),
              if (on)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accentNow(),
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.black,
                    ),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(4, 10, 4, 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.62),
                      ],
                    ),
                  ),
                  child: Text(
                    b.label.replaceAll(' (فيديو)', ''),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// لون سادة: شريحة صغيرة في صف واحد بدل كارت كبير.
  Widget _solidChip(BgTheme b, bool on) {
    return NxPressable(
      onTap: () {
        AppState.setBg(b.id);
        widget.onPick();
      },
      child: Column(
        children: [
          Container(
            width: 56,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: b.color2 == null ? b.color : null,
              gradient: b.color2 == null
                  ? null
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [b.color ?? const Color(0xFF0A1628), b.color2!],
                    ),
              border: Border.all(
                color: on ? accentNow() : Colors.white24,
                width: on ? 2 : 1,
              ),
            ),
            child: b.soft
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(fit: StackFit.expand, children: [
                      const SoftGradBackground(),
                      if (on)
                        Center(
                            child: Icon(Icons.check,
                                size: 16, color: accentNow())),
                    ]),
                  )
                : on
                    ? Icon(Icons.check, size: 16, color: accentNow())
                    : null,
          ),
          const SizedBox(height: 3),
          Text(
            b.label,
            style: TextStyle(fontSize: 10, color: sheetInkSoft()),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// لون النص الثاني جوه اللوحات الزجاجية، حسب خلفية القراءة (فاتحة ولا غامقة).
Color sheetInkSoft() => AppState.bgById(AppState.bgId.value).light
    ? const Color(0xFF3A464E)
    : Colors.white.withValues(alpha: 0.72);

/// معاينة فيديو صغيرة: لوب صامت قصير جوه مربع الاختيار (من غير صوت).
class _PreviewLoop extends StatefulWidget {
  final String asset;
  const _PreviewLoop({required this.asset});
  @override
  State<_PreviewLoop> createState() => _PreviewLoopState();
}

class _PreviewLoopState extends State<_PreviewLoop> {
  VideoPlayerController? _c;
  @override
  void initState() {
    super.initState();
    final c = VideoPlayerController.asset(
      widget.asset,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _c = c;
    c
        .initialize()
        .then((_) async {
          await c.setLooping(true);
          await c.setVolume(0);
          await c.play();
          if (mounted) setState(() {});
        })
        .catchError((_) {});
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null || !c.value.isInitialized) return const SizedBox.expand();
    // نفس قاعدة الخلفية: الارتفاع قد المربع، والعرض بيتقص من الجنبين، مفيش تمديد.
    return VideoFill(
      width: c.value.size.width,
      height: c.value.size.height,
      child: VideoPlayer(c),
    );
  }
}
