import 'package:flutter/material.dart';

import '../../agpeya_player.dart';
import 'agpeya_read_v3.dart';
import 'home_glass.dart';
// hide: HomeGlass هنا من home_glass.dart، وv3.dart فيه نسخة تانية.
import 'v3.dart' hide HomeGlass;

/// المشغل الصغير الثابت: شريط رفيع فوق شريط التنقل، بيبان على أي شاشة
/// والصوت شغال، وبيرجّعك للمكان اللي بيتشغّل فيه.
///
/// مسطّح مش زجاج (ماركو ٢١/١٢: «متخليش كل حاجة ازاز»): خط فاصل رفيع فوقه،
/// من غير حافة بيضا ولا ظل.
///
/// الشريط نفسه شفاف تمامًا — مفيش تعبئة غامقة ولا سكريم تحته، فالخلفية
/// (صورة/فيديو/لون) بتبان منه زي ما هي على كل الشاشات (ماركو ٢١/١٢:
/// «عايزهم الاتنين شفافين زي بعض»).
class V3MiniPlayer extends StatelessWidget {
  const V3MiniPlayer({super.key, this.home = false});

  /// الرئيسية: سطح زجاجي، نص كامل من غير قص، ومساحة لمس ٤٤.
  final bool home;

  @override
  Widget build(BuildContext context) {
    final p = AgpeyaPlayer.instance;
    return ValueListenableBuilder<String?>(
      valueListenable: p.url,
      builder: (context, url, _) {
        if (url == null) return const SizedBox.shrink();
        return ValueListenableBuilder<bool>(
          valueListenable: p.playing,
          builder: (context, playing, __) => ValueListenableBuilder<String>(
            valueListenable: p.title,
            builder: (context, title, ___) => ValueListenableBuilder<String>(
              valueListenable: p.entryId,
              builder: (context, entry, ____) => _bar(
                context,
                entry: entry,
                title: title,
                playing: playing,
                onToggle: () => playing ? p.audio.pause() : p.audio.play(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _bar(BuildContext context,
      {required String entry,
      required String title,
      required bool playing,
      required VoidCallback onToggle}) {
    final reader = AgpeyaPlayer.instance.readerName;
    final sub = reader.isEmpty ? 'الأجبية' : 'الأجبية · $reader';
    final row = Container(
      margin: home ? null : const EdgeInsets.fromLTRB(12, 0, 12, 6),
      decoration: home ? null : BoxDecoration(
        color: Colors.transparent,
        border: Border(
          top: BorderSide(
              color: Colors.white.withValues(alpha: 0.09), width: 0.8),
          bottom: BorderSide(
              color: Colors.white.withValues(alpha: 0.09), width: 0.8),
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        // الضغط على الشريط نفسه بيرجّعك للمكان اللي بيتشغّل فيه.
        Expanded(
          child: InkWell(
            onTap: () {
              if (entry.isEmpty) return;
              Navigator.of(context).push(v3Route(
                  V3AgpeyaReadPage(entryId: entry, title: title)));
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(children: [
                const Icon(Icons.graphic_eq_rounded,
                    size: 15, color: V3.cyan),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          maxLines: home ? null : 1,
                          overflow: home ? null : TextOverflow.ellipsis,
                          style: V3.ui(12, FontWeight.w700, V3.ink)),
                      Text(sub,
                          maxLines: home ? null : 1,
                          overflow: home ? null : TextOverflow.ellipsis,
                          style: V3.ui(10, FontWeight.w500, V3.ink3)),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ),
        Semantics(
          button: true,
          label: playing ? 'إيقاف مؤقت' : 'تشغيل',
          child: V3Pressable(
          // أيقونة مسطحة جوه الشريط: مفيش شكل زرار على الكارت
          // (ماركو ٢٣/١٢: «مفيش زرار فوق كارت»).
          glass: false,
          onTap: onToggle,
          builder: (pressed) => Padding(
            // ٢٢ أيقونة + ١١ من كل ناحية = ٤٤.
            padding: home
                ? const EdgeInsets.all(11)
                : const EdgeInsets.fromLTRB(6, 8, 12, 8),
            child: Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 22,
                color: pressed ? V3.ink : V3.cyan),
          ),
        ),
        ),
      ]),
    );
    if (!home) return row;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: HomeGlass(radius: HomeTokens.rButton, child: row),
    );
  }
}
