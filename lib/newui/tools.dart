import 'dart:ui';

import 'package:flutter/material.dart';

import 'sheets.dart';
import 'tokens.dart';

/// كبسولة أدوات القراءة العايمة فوق النص.
/// 4 أيقونات سريعة + «...» تفتح شيت بكل الأدوات (3 أعمدة).
/// نفس مادة الزجاج: بلور حقيقي + حافة فاتحة من فوق + ظل خفيف.
class NxToolsCapsule extends StatelessWidget {
  final bool bookmarked;
  final VoidCallback? onSearch;
  final VoidCallback? onBookmark;
  final VoidCallback? onFont;
  final VoidCallback? onSettings;
  final VoidCallback? onMore;

  const NxToolsCapsule({
    super.key,
    this.bookmarked = false,
    this.onSearch,
    this.onBookmark,
    this.onFont,
    this.onSettings,
    this.onMore,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(Nx.rCard),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: Nx.glassBlur, sigmaY: Nx.glassBlur),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.13),
                  const Color(0xFF20C7E8).withValues(alpha: 0.05),
                  const Color(0xFF071B3B).withValues(alpha: 0.20),
                ],
                stops: const [0.0, 0.42, 1.0],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.34), width: 0.8),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFF02091A).withValues(alpha: 0.24),
                    blurRadius: 24,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                _item(Icons.search_rounded, 'بحث', onSearch),
                _item(bookmarked ? Icons.bookmark : Icons.bookmark_border, 'علامة مرجعية',
                    onBookmark,
                    active: bookmarked),
                _item(Icons.text_fields, 'حجم الخط', onFont),
                _item(Icons.tune, 'إعدادات القراءة', onSettings),
                Container(
                    width: 0.8,
                    height: 24,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    color: Colors.white.withValues(alpha: 0.14)),
                _item(Icons.more_horiz_rounded, 'كل الأدوات', onMore),
              ]),
            ),
          ),
        ),
      );

  Widget _item(IconData icon, String label, VoidCallback? onTap, {bool active = false}) => InkResponse(
        onTap: onTap,
        radius: 24,
        child: Tooltip(
          message: label,
          child: Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            child: Icon(icon, size: 21, color: active ? Nx.cyan : Nx.ink),
          ),
        ),
      );
}

/// شيت أدوات القراءة: كل الأدوات اللي كانت موجودة، 3 أعمدة، ترتيب بس.
class NxToolsSheet extends StatelessWidget {
  final VoidCallback? onClose;
  const NxToolsSheet({super.key, this.onClose});

  static const _tools = <(IconData, String, bool)>[
    (Icons.search_rounded, 'بحث', true),
    (Icons.menu_book_outlined, 'التفسير', true),
    (Icons.bookmark_add_outlined, 'حفظ القراءة', true),
    (Icons.copy_all_rounded, 'نسخ الأصحاح', true),
    (Icons.format_color_fill_rounded, 'الآيات الملونة', true),
    (Icons.translate, 'إنجليزي', false),
    (Icons.info_outline, 'مقدمة السفر', false),
  ];

  @override
  Widget build(BuildContext context) => NxGlassSheet(
        title: 'أدوات القراءة',
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 0, Nx.gutter, Nx.gutter),
          child: LayoutBuilder(builder: (ctx, c) {
            const gap = 10.0;
            final w = (c.maxWidth - gap * 2) / 3;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [for (final t in _tools) SizedBox(width: w, child: _tile(t))],
            );
          }),
        ),
      );

  Widget _tile((IconData, String, bool) t) {
    final (icon, label, ready) = t;
    return Container(
      height: 92,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Nx.rBtn),
        color: Colors.white.withValues(alpha: ready ? 0.06 : 0.03),
        border: Border.all(
            color: ready ? Colors.white.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.06),
            width: 0.8),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ready ? Nx.cyan.withValues(alpha: 0.14) : Colors.white.withValues(alpha: 0.04),
          ),
          child: Icon(icon, size: 18, color: ready ? Nx.cyan : Nx.ink25),
        ),
        const SizedBox(height: 7),
        Text(label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                height: 1.0,
                fontWeight: FontWeight.w600,
                color: ready ? Nx.ink : Nx.ink45)),
        if (!ready) ...[
          const SizedBox(height: 3),
          Text('قيد التوثيق',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 9, height: 1.0, color: Nx.ink25)),
        ],
      ]),
    );
  }
}
