import 'package:flutter/material.dart';


import 'tokens.dart';
import 'widgets.dart';

/// الخولاجي باللغة الجديدة: أجزاء الخولاجي واللقانات، نفس مراجع
/// الشاشة القديمة في mangalia_screen.dart.
class KhulagyNxScreen extends StatelessWidget {
  const KhulagyNxScreen({super.key});

  static const _items = [
    ('رفع بخور عشية وباكر', 'الخولاجي'),
    ('مردات خدمة الشماس', 'الخولاجي'),
    ('لقان عيد الرسل', 'اللقانات الثلاثة'),
    ('لقان خميس العهد', 'اللقانات الثلاثة'),
    ('لقان عيد الغطاس', 'اللقانات الثلاثة'),
    ('صلاة القنديل', 'الخولاجي'),
  ];

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: 'الخولاجي',
      subtitle: 'رفع البخور · المردات · اللقانات · القنديل',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
        children: [
          Row(children: [
            const Text('الأجزاء', style: Nx.label),
            const SizedBox(width: 10),
            Expanded(child: Container(height: 1, color: Nx.hair)),
            const SizedBox(width: 10),
            Nx.digits(Nx.ar(_items.length), style: Nx.uiSmall.copyWith(color: Nx.ink45, fontSize: 11)),
          ]),
          const SizedBox(height: 12),
          for (var i = 0; i < _items.length; i++) ...[
            NxGlassCard(
              onTap: () {},
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(children: [
                Icon(i == 2 || i == 3 || i == 4 ? Icons.dark_mode_rounded : Icons.menu_book_rounded,
                    size: 21, color: Nx.cyan),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_items[i].$1, style: Nx.h2.copyWith(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(_items[i].$2, style: Nx.uiSmall),
                  ]),
                ),
                const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
              ]),
            ),
            if (i != _items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
