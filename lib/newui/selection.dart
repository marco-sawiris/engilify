import 'dart:ui';

import 'package:flutter/material.dart';

import 'tokens.dart';
import '../glass_core/glass_core.dart';

/// تولبار التحديد: كبسولة زجاجية عائمة فوق النص المحدد، ٥ أيقونات بمسافات
/// متساوية — نسخ، مشاركة، تظليل، بوكمارك، إلغاء التحديد.
/// (الوظائف الموجودة في التطبيق، من غير زيادة أو نقص.)
class NxSelectionToolbar extends StatelessWidget {
  final VoidCallback? onCopy;
  final VoidCallback? onShare;
  final VoidCallback? onHighlight;
  final VoidCallback? onBookmark;
  final VoidCallback? onClear;
  final bool bookmarked;
  final bool highlighted;

  const NxSelectionToolbar({
    super.key,
    this.onCopy,
    this.onShare,
    this.onHighlight,
    this.onBookmark,
    this.onClear,
    this.bookmarked = false,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(GlassTokens.circularRadius),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF02091A).withValues(alpha: 0.50),
              blurRadius: 24,
              offset: const Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(GlassTokens.circularRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: Nx.glassBlur, sigmaY: Nx.glassBlur),
          child: Material(
            type: MaterialType.transparency,
            child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.13),
                  const Color(0xFF20C7E8).withValues(alpha: 0.05),
                  const Color(0xFF071B3B).withValues(alpha: 0.22),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.34), width: 0.9),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              _item(Icons.copy_rounded, onCopy),
              _item(Icons.ios_share_rounded, onShare),
              _item(Icons.border_color_rounded, onHighlight, active: highlighted),
              _item(bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, onBookmark,
                  active: bookmarked),
              _item(Icons.close_rounded, onClear),
            ]),
          ),
            ),
        ),
      ),
    );
  }

  Widget _item(IconData icon, VoidCallback? onTap, {bool active = false}) => SizedBox(
        width: 48,
        height: 48,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: Icon(icon, size: 21, color: active ? Nx.cyan : Nx.ink),
        ),
      );
}

/// التحديد نفسه: خلفية فاتحة شفافة على النص المحدد، ومقبضين رأسيين
/// على الطرفين برأس دايرة.
class NxSelectionOverlay extends StatelessWidget {
  final Widget child;
  const NxSelectionOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Nx.cyan.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
            ),
            child: child,
          ),
          Positioned(top: -6, bottom: -6, right: 0, child: _handle()),
          Positioned(top: -6, bottom: -6, left: 0, child: _handle()),
        ],
      );

  Widget _handle() => Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _dot(),
        Container(width: 2, color: Nx.cyan),
        _dot(),
      ]);

  Widget _dot() => Container(
        width: 9,
        height: 9,
        decoration: const BoxDecoration(color: Nx.cyan, shape: BoxShape.circle),
      );
}
