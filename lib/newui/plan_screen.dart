import 'package:flutter/material.dart';

import '../app_state.dart';
import '../reading_plan.dart';
import 'tokens.dart';
import 'widgets.dart';

/// خطة القراءة باللغة الجديدة: نفس Plans.all ونفس حساب التقدّم.
class PlanNxScreen extends StatelessWidget {
  const PlanNxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Plans.build();
    final plans = Plans.all;
    final totalDays = plans.fold<int>(0, (s, p) => s + p.total);
    return NxScaffold(
      title: 'خطة القراءة',
      subtitle: 'رحلتك في القراءة',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 16, Nx.gutter, 24),
        children: [
          NxGlassCard(
            radius: Nx.rCardBig,
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: Row(children: [
              const Icon(Icons.event_available_rounded, size: 26, color: Nx.cyan),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${Nx.ar(plans.length)} خطط متاحة', style: Nx.h2.copyWith(fontSize: 16)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Nx.digits(Nx.ar(totalDays), style: Nx.uiSmall.copyWith(color: Nx.cyan, fontWeight: FontWeight.w800)),
                    Text(' يوم في كل الخطط', style: Nx.uiSmall),
                  ]),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < plans.length; i++) ...[
            _PlanCard(plan: plans[i]),
            if (i != plans.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final ReadingPlan plan;
  const _PlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    var done = 0;
    for (final d in plan.days) {
      if (AppState.isPlanDayDone(plan.id, d.day)) done++;
    }
    final v = plan.total == 0 ? 0.0 : done / plan.total;
    return NxGlassCard(
      onTap: () {},
      radius: Nx.rCardBig,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(plan.title, style: Nx.h2.copyWith(fontSize: 16))),
          NxNumber(value: Nx.ar((v * 100).round()), unit: '٪', size: 20, color: Nx.cyan),
        ]),
        const SizedBox(height: 6),
        Text(plan.subtitle, style: Nx.uiSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: v,
            minHeight: 5,
            backgroundColor: Nx.ink25,
            valueColor: const AlwaysStoppedAnimation(Nx.cyan),
          ),
        ),
        const SizedBox(height: 9),
        Row(children: [
          Text('خلصت ', style: Nx.uiSmall),
          Nx.digits(Nx.ar(done), style: Nx.uiSmall.copyWith(color: Nx.ink70)),
          Text(' من ', style: Nx.uiSmall),
          Nx.digits(Nx.ar(plan.total), style: Nx.uiSmall.copyWith(color: Nx.ink70)),
          Text(' يوم', style: Nx.uiSmall),
        ]),
      ]),
    );
  }
}
