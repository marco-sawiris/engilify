import 'package:flutter/material.dart';

import '../app_state.dart';
import '../tracks.dart';
import '../widgets.dart';

/// شاشة "عن التطبيق" مختصرة. التفاصيل الكاملة للمصادر والتراخيص في CREDITS.md بالمستودع.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bg = AppState.bgById(AppState.bgId.value);
    final fg = textOn(bg);
    return Scaffold(
      body: BgBackdrop(
        bg: bg,
        glow: true,
        child: SafeArea(
          child: Column(
            children: [
              TopBar(title: 'عن التطبيق', color: fg),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Engilify', style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 6),
                          Text('بدل ما تسمع سبوتفاي اسمع الانجيل',
                              style: TextStyle(color: fg.withValues(alpha: 0.75), fontSize: 13.5)),
                          const SizedBox(height: 16),
                          Text('الإصدار 0.2', style: TextStyle(color: fg.withValues(alpha: 0.55), fontSize: 12.5)),
                          const SizedBox(height: 16),
                          Text('النصوص والتسجيلات ملك أصحابها.',
                              style: TextStyle(color: fg.withValues(alpha: 0.85), fontSize: 13.5, height: 1.7)),
                          const SizedBox(height: 12),
                          Text(kOnavAttribution,
                              style: TextStyle(color: fg.withValues(alpha: 0.7), fontSize: 12, height: 1.7)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
