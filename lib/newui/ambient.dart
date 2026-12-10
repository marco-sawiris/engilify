import 'package:flutter/material.dart';

import 'tokens.dart';

/// إضاءة خلفية هادية ورا الكروت عشان الزجاج يبان على الشاشات السادة.
/// بقع تدرّج كبيرة ومتلاشية: سماوي #20C7E8 بشفافية 6-10% وكحلي ملكي #123FCE بشفافية 5-8%.
/// مفيش Glow قوي ولا بقع واضحة، ومفيش أي لون برّه الأربعة.
class NxAmbient extends StatelessWidget {
  const NxAmbient({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(children: [
        Positioned(
          top: -120,
          right: -100,
          child: _blob(360, Nx.cyan.withValues(alpha: 0.10)),
        ),
        Positioned(
          top: 420,
          left: -120,
          child: _blob(320, const Color(0xFF123FCE).withValues(alpha: 0.08)),
        ),
        Positioned(
          bottom: -140,
          right: 40,
          child: _blob(300, Nx.cyan.withValues(alpha: 0.06)),
        ),
      ]),
    );
  }

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0.0)]),
        ),
      );
}
