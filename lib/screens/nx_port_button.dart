import 'package:flutter/material.dart';

import '../newui/glass_button.dart';

/// زر التطبيق: غلاف رفيع حوالين NxButton الوحيد (من غير أي ستايل محلي).
class NxPortButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final Color ink;
  final double em;
  const NxPortButton({
    super.key,
    required this.label,
    this.icon,
    this.onTap,
    this.ink = Colors.white,
    this.em = 16,
  });

  @override
  State<NxPortButton> createState() => _NxPortButtonState();
}

class _NxPortButtonState extends State<NxPortButton> {
  @override
  Widget build(BuildContext context) => NxButton(
    label: widget.label,
    icon: widget.icon,
    onTap: widget.onTap,
    ink: widget.ink,
    em: widget.em,
  );
}
