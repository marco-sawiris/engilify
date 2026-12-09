import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import 'tokens.dart';
import 'widgets.dart';

/// الرئيسية باللغة الجديدة: عنوان، بحث، آية اليوم، كارتي الكتاب المقدس
/// والمنجلية، و«كمّل من حيث وقفت». نفس وظايف الشاشة القديمة.
class HomeNxScreen extends StatelessWidget {
  const HomeNxScreen({super.key});

  static const _verses = [
    ['يوحنا', 3, 16],
    ['المزامير', 23, 1],
    ['متى', 11, 28],
    ['فيلبي', 4, 13],
    ['رومية', 8, 28],
    ['إشعياء', 41, 10],
    ['الأمثال', 3, 5],
    ['يوحنا', 14, 27],
  ];

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: 'Engilify',
      subtitle: 'الكتاب المقدس والأجبية',
      actions: const [NxIconButton(icon: Icons.search_rounded)],
      bottomBar: const _Nav(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
        children: [
          const _SearchEntry(),
          const SizedBox(height: 22),
          _verseOfDay(),
          const SizedBox(height: 22),
          const NxSectionLabel('المكتبة'),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Tile(
                  icon: Icons.menu_book_rounded,
                  title: 'الكتاب المقدس',
                  subtitle: '٦٦ سفر',
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Tile(
                  icon: Icons.auto_stories_rounded,
                  title: 'المنجلية',
                  subtitle: 'تراتيل الكنيسة',
                  onTap: () {},
                ),
              ),
            ],
            ),
          ),
          if (AppState.lastBook.isNotEmpty) ...[
            const SizedBox(height: 22),
            const NxSectionLabel('كمّل من حيث وقفت'),
            const SizedBox(height: 12),
            _Continue(),
          ],
        ],
      ),
    );
  }

  Widget _verseOfDay() {
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year)).inDays;
    final ref = _verses[day % _verses.length];
    return FutureBuilder<void>(
      future: Bible.load(),
      builder: (context, snap) {
        final ready = snap.connectionState == ConnectionState.done;
        final i = ready ? Bible.indexOfBook(ref[0] as String) : -1;
        final text = i < 0 ? '' : Bible.books[i].chapters[(ref[1] as int) - 1][(ref[2] as int) - 1];
        return NxGlassCard(
          radius: Nx.rCardBig,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('آية اليوم', style: Nx.label),
                  const SizedBox(width: 10),
                  Expanded(child: Container(height: 1, color: Nx.hair)),
                  const SizedBox(width: 10),
                  const Icon(Icons.auto_awesome_rounded, size: 17, color: Nx.cyan),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                text.isEmpty ? '…' : text,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: Nx.scripture(size: 19, height: 1.95),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.book_outlined, size: 14, color: Nx.ink45),
                  const SizedBox(width: 6),
                  Nx.digits('${ref[1]}:${ref[2]}',
                      style: Nx.uiSmall.copyWith(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: Nx.ink70)),
                  const SizedBox(width: 6),
                  Text('${ref[0]}', style: Nx.uiSmall.copyWith(color: Nx.ink70)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SearchEntry extends StatelessWidget {
  const _SearchEntry();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Nx.btn,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: Nx.glass(radius: Nx.rBtn, alpha: 0.06),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 20, color: Nx.ink45),
          const SizedBox(width: 10),
          Text('ابحث في الكتاب المقدس', style: Nx.uiSmall.copyWith(fontSize: 13, color: Nx.ink45)),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      onTap: onTap,
      radius: Nx.rCardBig,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 28, color: Nx.cyan),
          const SizedBox(height: 44),
          Text(title, style: Nx.h2.copyWith(fontSize: 17)),
          const SizedBox(height: 4),
          Text(subtitle, style: Nx.uiSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _Continue extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      onTap: () {},
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          const Icon(Icons.play_arrow_rounded, size: 24, color: Nx.cyan),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppState.lastBook, style: Nx.h2.copyWith(fontSize: 16)),
                const SizedBox(height: 3),
                Row(children: [
                  Text('الإصحاح ', style: Nx.uiSmall),
                  Nx.digits(Nx.ar(AppState.lastChapter), style: Nx.uiSmall),
                ]),
              ],
            ),
          ),
          const Icon(Icons.chevron_left_rounded, size: 22, color: Nx.ink45),
        ],
      ),
    );
  }
}

class _Nav extends StatelessWidget {
  const _Nav();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_rounded, 'الرئيسية'),
      (Icons.menu_book_rounded, 'الكتاب'),
      (Icons.schedule_rounded, 'الأجبية'),
      (Icons.grid_view_rounded, 'المزيد'),
    ];
    return NxBottomBar(
      children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: InkResponse(
              onTap: () {},
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(items[i].$1, size: 22, color: i == 0 ? Nx.cyan : Nx.ink45),
                  const SizedBox(height: 3),
                  Text(items[i].$2, style: Nx.uiSmall.copyWith(fontSize: 10, color: i == 0 ? Nx.cyan : Nx.ink45)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
