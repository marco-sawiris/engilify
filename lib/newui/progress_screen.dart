import 'package:flutter/material.dart';

import '../app_state.dart';
import '../bible.dart';
import 'tokens.dart';
import 'widgets.dart';

/// تقدّمي باللغة الجديدة: نفس حساب AppState.readChapters.
class ProgressNxScreen extends StatelessWidget {
  const ProgressNxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: Bible.load(),
      builder: (context, snap) {
        final ready = snap.connectionState == ConnectionState.done;
        final total = ready ? Bible.books.fold<int>(0, (s, b) => s + b.chapterCount) : 0;
        final read = AppState.readChapters.length;
        final v = total == 0 ? 0.0 : read / total;
        final rows = <(String, int, int)>[];
        if (ready) {
          for (var i = 0; i < Bible.books.length; i++) {
            final r = AppState.readCountInBook(i);
            if (r > 0) rows.add((Bible.books[i].name, r, Bible.books[i].chapterCount));
          }
          rows.sort((a, b) => (b.$2 / b.$3).compareTo(a.$2 / a.$3));
        }
        return NxScaffold(
          title: 'تقدّمي',
          subtitle: 'القراءة حسب السفر',
          showBack: true,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
            children: [
              NxGlassCard(
                radius: Nx.rCardBig,
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    NxNumber(value: Nx.ar((v * 100).round()), unit: '٪', size: 40, color: Nx.cyan),
                    const Spacer(),
                    const Icon(Icons.insights_rounded, size: 26, color: Nx.ink45),
                  ]),
                  const SizedBox(height: 6),
                  Text('من الكتاب المقدس', style: Nx.uiSmall.copyWith(fontSize: 12)),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 6,
                      backgroundColor: Nx.ink25,
                      valueColor: const AlwaysStoppedAnimation(Nx.cyan),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Nx.digits(Nx.ar(read), style: Nx.uiSmall.copyWith(color: Nx.ink70, fontWeight: FontWeight.w800)),
                    Text(' إصحاح من ', style: Nx.uiSmall),
                    Nx.digits(Nx.ar(total), style: Nx.uiSmall.copyWith(color: Nx.ink70, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 6),
                  Text('بنحسب الإصحاح اللي فتحته وقرأته.', style: Nx.uiSmall.copyWith(fontSize: 10)),
                ]),
              ),
              const SizedBox(height: 22),
              if (rows.isEmpty)
                NxGlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Text('لسه ما فتحتش ولا إصحاح. ابدأ من الكتاب المقدس.',
                      style: Nx.ui.copyWith(fontSize: 13, color: Nx.ink70, height: 1.7)),
                )
              else ...[
                const NxSectionLabel('تفصيل حسب السفر'),
                const SizedBox(height: 12),
                for (final r in rows.take(8)) ...[
                  NxGlassCard(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(children: [
                      Expanded(child: Text(r.$1, style: Nx.h2.copyWith(fontSize: 14))),
                      Nx.digits('${Nx.ar(r.$2)}/${Nx.ar(r.$3)}', style: Nx.uiSmall.copyWith(color: Nx.ink45)),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 64,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: r.$3 == 0 ? 0 : r.$2 / r.$3,
                            minHeight: 4,
                            backgroundColor: Nx.ink25,
                            valueColor: const AlwaysStoppedAnimation(Nx.cyan),
                          ),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
