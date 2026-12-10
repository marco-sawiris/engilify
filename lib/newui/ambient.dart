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
          top: -180,
          right: -140,
          child: _blob(620, Nx.cyan.withValues(alpha: 0.22)),
        ),
        Positioned(
          top: 300,
          left: -200,
          child: _blob(560, const Color(0xFF123FCE).withValues(alpha: 0.18)),
        ),
        Positioned(
          bottom: -260,
          left: -120,
          child: _blob(600, Nx.cyan.withValues(alpha: 0.18)),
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
