import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import 'tokens.dart';
import 'widgets.dart';

/// الكتاب المقدس باللغة الجديدة: كارت كبير، العهدين، تقدّمك، الخطة،
/// البحث، والعلامات/إحصائيات/عن التطبيق. نفس عناصر الشاشة القديمة.
class BibleNxScreen extends StatelessWidget {
  const BibleNxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return NxScaffold(
      title: 'الكتاب المقدس',
      subtitle: 'العهد القديم والجديد',
      showBack: true,
      actions: const [NxIconButton(icon: Icons.search_rounded)],
      bottomBar: const NxNavBar(active: 1),
      child: FutureBuilder<void>(
        future: Bible.load(),
        builder: (context, snap) {
          final ready = snap.connectionState == ConnectionState.done;
          var ot = 0;
          var nt = 0;
          if (ready) {
            for (final b in Bible.books) {
              if (b.deutero) continue;
              b.ot ? ot++ : nt++;
            }
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
            children: [
              _Hero(total: ot + nt),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _Testament(title: 'العهد القديم', count: ot, onTap: () {})),
                const SizedBox(width: 12),
                Expanded(child: _Testament(title: 'العهد الجديد', count: nt, onTap: () {})),
              ]),
              const SizedBox(height: 22),
              const NxSectionLabel('متابعة'),
              const SizedBox(height: 12),
              _Row(
                icon: Icons.play_arrow_rounded,
                title: AppState.lastBook.isEmpty ? 'ابدأ القراءة' : 'كمّل من حيث وقفت',
                subtitle: AppState.lastBook.isEmpty
                    ? 'اختار سفر وإصحاح'
                    : '${AppState.lastBook} · الإصحاح ${Nx.ar(AppState.lastChapter)}',
                onTap: () {},
              ),
              const SizedBox(height: 10),
              _Row(icon: Icons.event_note_rounded, title: 'خطة القراءة', subtitle: 'اقرأ بترتيب', onTap: () {}),
              const SizedBox(height: 10),
              _Row(icon: Icons.search_rounded, title: 'البحث', subtitle: 'دوّر على كلمة أو آية', onTap: () {}),
              const SizedBox(height: 22),
              Row(children: [
                Expanded(child: _Mini(icon: Icons.bookmark_outline_rounded, title: 'العلامات', onTap: () {})),
                const SizedBox(width: 12),
                Expanded(child: _Mini(icon: Icons.insights_rounded, title: 'إحصائيات', onTap: () {})),
                const SizedBox(width: 12),
                Expanded(child: _Mini(icon: Icons.info_outline_rounded, title: 'عن التطبيق', onTap: () {})),
              ]),
            ],
          );
        },
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final int total;
  const _Hero({required this.total});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      radius: Nx.rCardBig,
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.menu_book_rounded, size: 30, color: Nx.cyan),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              NxNumber(value: Nx.ar(total), size: 40, color: Nx.cyan),
              const SizedBox(width: 8),
              Text('سفر', style: Nx.h2.copyWith(fontSize: 16)),
            ],
          ),
          const SizedBox(height: 4),
          Text('العهد القديم والجديد', style: Nx.uiSmall.copyWith(fontSize: 12.5)),
          const SizedBox(height: 18),
          NxPrimaryButton(label: 'ابدأ القراءة', icon: Icons.play_arrow_rounded, onTap: () {}),
        ],
      ),
    );
  }
}

class _Testament extends StatelessWidget {
  final String title;
  final int count;
  final VoidCallback onTap;
  const _Testament({required this.title, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Nx.h2.copyWith(fontSize: 15)),
          const SizedBox(height: 6),
          Row(children: [
            Nx.digits(Nx.ar(count), style: Nx.uiSmall.copyWith(color: Nx.cyan, fontSize: 12, fontWeight: FontWeight.w800)),
            const SizedBox(width: 4),
            Text('سفر', style: Nx.uiSmall.copyWith(fontSize: 10.5)),
          ]),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _Row({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(children: [
        Icon(icon, size: 22, color: Nx.cyan),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Nx.h2.copyWith(fontSize: 15)),
            const SizedBox(height: 2),
            Text(subtitle, style: Nx.uiSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
        const Icon(Icons.chevron_left_rounded, size: 20, color: Nx.ink45),
      ]),
    );
  }
}

class _Mini extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _Mini({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NxGlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(children: [
        Icon(icon, size: 21, color: Nx.ink70),
        const SizedBox(height: 7),
        Text(title, style: Nx.uiSmall.copyWith(fontSize: 11, color: Nx.ink70), textAlign: TextAlign.center),
      ]),
    );
  }
}
