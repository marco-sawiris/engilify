import 'package:flutter/material.dart';

import '../newui/glass_button.dart';

/// زر التطبيق: بورت حرفي لزر الزجاج من مرجع ماركو.
/// كل القيم بـ em جوه NxGlassPill؛ الليبل غامق rgba(50,50,50) بظلّه زي المرجع
/// في كل الحالات (مش بيتغيّر مع الخلفية ولا مع الضغط).
class NxPortButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final double em;
  const NxPortButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.em = 16,
  });

  @override
  State<NxPortButton> createState() => _NxPortButtonState();
}

class _NxPortButtonState extends State<NxPortButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapDown: (_) => setState(() => _down = true),
    onTapUp: (_) => setState(() => _down = false),
    onTapCancel: () => setState(() => _down = false),
    onTap: widget.onTap,
    child: NxGlassPill(
      label: widget.label,
      icon: widget.icon,
      em: widget.em,
      pressed: _down,
      labelColor: const Color(0xFF323232),
      labelShadows: [
        Shadow(
          color: const Color(0x1A000000),
          blurRadius: widget.em * 0.05,
          offset: Offset(0, widget.em * 0.25),
        ),
      ],
    ),
  );
}
