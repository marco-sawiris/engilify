import 'package:flutter/material.dart';

import 'glass_button.dart' show NxGlassMode, NxPressSurface;
import 'tokens.dart';

/// زر قارئ زجاجي موحّد في التطبيق (ماركو، ١٥ ديسمبر): القرّاء أزرار مش كروت
/// صورة، والزر بياخد نفس مادة زر كلود الزجاجي (NxPressSurface: جسم شفاف،
/// حافة conic، ولمعة على الحرف) مع صورة القارئ الصغيرة جواه.
class NxReaderCard extends StatelessWidget {
  final String name;
  final String image;
  final int recordings;

  /// المختار: الاسم سماوي + حد سماوي على الزر.
  final bool selected;
  final VoidCallback onTap;

  /// وحدة العدد: «الإصحاحات» في الكتاب، «التسجيلات» في الأجبية.
  final String unit;

  /// ستريم بس: سحابة صغيرة على طرف الزر — الصوت متاح لكن مفيش تحميل.
  final bool onlineOnly;

  /// مقاس صورة القارئ جوه الزر (٣:٢ زي الأصل ٤٧٤×٢٧٦، من غير قص للوش).
  static const double photoW = 60;
  static const double photoH = 36;

  /// ارتفاع الزر الثابت، واستدارته زي كروت الأسفار (Nx.rCard) — مستطيل عريض
  /// مش كبسولة مدوّرة من الطرفين (ماركو، ١٥ ديسمبر).
  static const double h = 54;
  static const double _radius = Nx.rCard;

  const NxReaderCard({
    super.key,
    required this.name,
    required this.image,
    required this.recordings,
    required this.onTap,
    this.selected = false,
    this.unit = 'التسجيلات',
    this.onlineOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final nameColor = selected ? Nx.cyan : Colors.white;
    return Stack(
      children: [
        NxPressSurface(
          label: name,
          em: 13,
          // جسم زجاجي باين زي بانلات الأسفار، مش إطار رفيع (ماركو، ١٥ ديسمبر).
          mode: NxGlassMode.full,
          radius: _radius,
          onTap: onTap,
          selected: selected,
          child: SizedBox(
            height: h,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: photoW,
                      height: photoH,
                      child: Image.asset(
                        image,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const ColoredBox(color: Color(0xFF0F345E)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Nx.ui.copyWith(
                            fontSize: 13,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: nameColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$unit: $recordings',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.rtl,
                          style: Nx.uiSmall.copyWith(
                            fontSize: 10,
                            height: 1.15,
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onlineOnly) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.cloud_queue_rounded,
                      size: 14,
                      color: Nx.cyan.withValues(alpha: 0.85),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (selected)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_radius),
                  border: Border.all(
                    color: Nx.cyan.withValues(alpha: 0.85),
                    width: 1.4,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
