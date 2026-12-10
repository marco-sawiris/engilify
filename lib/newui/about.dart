import 'package:flutter/material.dart';

import 'about_content.dart';
import 'ambient.dart';
import 'tokens.dart';
import 'widgets.dart';

/// شاشة «عن التطبيق» بالشكل الجديد. كل النصوص جاية من `about_content.dart`
/// وهي منقولة حرفيًا من الشاشة القديمة — مفيش نص جديد ومفيش نص اتغير.
class NxAboutScreen extends StatelessWidget {
  const NxAboutScreen({super.key, this.showBack = true, this.ambient = true, this.background});

  final bool showBack;
  /// إضاءة خلفية هادية ورا الكروت عشان الزجاج يبان على الكحلي السادة.
  final bool ambient;
  /// خلفية بديلة (إطار من فيديو الخلفية) للعرض والمراجعة.
  final Widget? background;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navy,
      body: Stack(children: [
        if (background != null)
          Positioned.fill(child: background!)
        else if (ambient)
          const Positioned.fill(child: NxAmbient()),
        SafeArea(
        bottom: false,
        child: Column(children: [
          NxTopBar(title: 'عن التطبيق', showBack: showBack),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Nx.gutter, 14, Nx.gutter, 28),
              children: [
                _identity(),
                const SizedBox(height: 12),
                for (final s in kNxAboutSections) ...[
                  _section(s.$1, s.$2),
                  const SizedBox(height: 12),
                ],
                _rights(),
              ],
            ),
          ),
        ]),
        ),
      ]),
    );
  }

  Widget _identity() => NxGlassCard(
        frosted: true,
        radius: Nx.rCardBig,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 52,
                height: 56,
                decoration: BoxDecoration(
                  color: Nx.cyan.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Nx.cyan.withValues(alpha: 0.25), width: 0.9),
                ),
                child: const Icon(Icons.auto_stories_rounded, color: Nx.cyan, size: 27),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Engilify',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                          color: Nx.ink,
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.none)),
                  const SizedBox(height: 3),
                  Text(kNxAboutTagline,
                      style: TextStyle(
                          color: Nx.ink.withValues(alpha: 0.70),
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          decoration: TextDecoration.none)),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: Nx.cyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Nx.cyan.withValues(alpha: 0.22), width: 0.9),
                ),
                child: const Text(kNxAboutVersion,
                    style: TextStyle(
                        color: Nx.cyan,
                        fontFamily: 'Cairo',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        decoration: TextDecoration.none)),
              ),
            ]),
            const SizedBox(height: 15),
            Container(height: 1, color: Nx.cyan.withValues(alpha: 0.16)),
            const SizedBox(height: 13),
            Text(kNxAboutIntro,
                style: TextStyle(
                    color: Nx.ink.withValues(alpha: 0.88),
                    fontFamily: 'Cairo',
                    fontSize: 13.5,
                    height: 1.8,
                    decoration: TextDecoration.none)),
          ]),
        ),
      );

  Widget _section(String title, List<String> lines) => NxGlassCard(
        frosted: true,
        radius: Nx.rCardBig,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                  width: 3,
                  height: 17,
                  decoration: BoxDecoration(
                      color: Nx.cyan, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 9),
              Text(title,
                  style: const TextStyle(
                      color: Nx.ink,
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.none)),
            ]),
            const SizedBox(height: 11),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 8),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: Nx.cyan.withValues(alpha: 0.75)),
                    ),
                  ),
                  Expanded(
                    child: Text(line,
                        style: TextStyle(
                            color: Nx.ink.withValues(alpha: 0.86),
                            fontFamily: 'Cairo',
                            fontSize: 13,
                            height: 1.85,
                            decoration: TextDecoration.none)),
                  ),
                ]),
              ),
          ]),
        ),
      );

  Widget _rights() => NxGlassCard(
        frosted: true,
        radius: Nx.rCardBig,
        padding: const EdgeInsets.all(20),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text(kNxAboutOwner,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                    color: Nx.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.none)),
            const SizedBox(height: 10),
            for (final p in kNxAboutRights)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(p,
                    style: TextStyle(
                        color: Nx.ink.withValues(alpha: 0.86),
                        fontFamily: 'Cairo',
                        fontSize: 13.5,
                        height: 1.8,
                        decoration: TextDecoration.none)),
              ),
          ]),
        ),
      );
}

/// مقارنة قبل/بعد لشاشة «عن التطبيق» في لقطة واحدة جنب بعض.
class NxAboutCompare extends StatelessWidget {
  const NxAboutCompare({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Nx.navyDeep,
      body: Row(children: [
        Expanded(child: _panel(false)),
        Container(width: 2, color: Colors.white24),
        Expanded(child: _panel(true)),
      ]),
    );
  }

  Widget _panel(bool ambient) => Stack(children: [
        Positioned.fill(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 1080,
              height: 2340,
              child: NxAboutScreen(showBack: false, ambient: ambient),
            ),
          ),
        ),
        Positioned(
          bottom: 8,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: Nx.navy.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(8)),
              child: Text(ambient ? 'بعد' : 'قبل',
                  style: const TextStyle(
                      color: Nx.ink,
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.none)),
            ),
          ),
        ),
      ]);
}
