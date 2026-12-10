import 'package:flutter/material.dart';

import 'tokens.dart';
import 'widgets.dart';

/// لوحة قرار لزر الأيقونة: تلات معالجات جنب بعض، كل واحدة بتلات حالات
/// (عادي / مضغوط / محدد). الغرض إن ماركو يختار رقم واحد، وبعد كده الشكل
/// المختار يتطبق على كل التطبيق. مفيش أي شاشة بتتغير من هنا.
class NxButtonBoard extends StatelessWidget {
  const NxButtonBoard({super.key});

  /// نفس الأيقونة ونفس المقاس في التلاتة عشان المقارنة تبقى على الإطار بس.
  static const IconData _icon = Icons.calendar_month_rounded;
  static const double _box = 44;
  static const double _radius = 14;

  @override
  Widget build(BuildContext context) => NxScaffold(
    title: 'زر الأيقونة',
    subtitle: 'شكل واحد للتطبيق كله',
    showBack: false,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 8, Nx.gutter, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'نفس الأيقونة ونفس المقاس في التلاتة. الفرق في الإطار والتعبئة بس.',
              style: Nx.uiSmall.copyWith(fontSize: 11.5, height: 1.7),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _column('1', 'تعبئة خفيفة\nبدون إطار', _v1)),
                const SizedBox(width: 10),
                Expanded(
                  child: _column('2', 'أيقونة بس\nبدون تعبئة ولا إطار', _v2),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _column('3', 'تعبئة + حد سماوي\nخفيف جدًا', _v3),
                ),
              ],
            ),
            const SizedBox(height: 26),
            Container(height: 0.9, color: Colors.white.withValues(alpha: 0.10)),
            const SizedBox(height: 18),
            Text(
              'الحالات: عادي = الشكل الهادي، مضغوط = لحظة اللمس، محدد = الزر شغال.',
              style: Nx.uiSmall.copyWith(fontSize: 11, height: 1.7),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _column(String no, String caption, List<_Look> looks) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.08),
        ),
        child: Nx.digits(
          no,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Nx.ink,
          ),
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: 32,
        child: Text(
          caption,
          textAlign: TextAlign.center,
          style: Nx.uiSmall.copyWith(fontSize: 10.5, height: 1.5),
        ),
      ),
      const SizedBox(height: 12),
      for (var i = 0; i < looks.length; i++) ...[
        if (i > 0) const SizedBox(height: 14),
        _tile(looks[i]),
      ],
    ],
  );

  Widget _tile(_Look look) => Column(
    children: [
      Container(
        width: _box,
        height: _box,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: look.fill,
          borderRadius: BorderRadius.circular(_radius),
          border: look.edge == null
              ? null
              : Border.all(color: look.edge!, width: 0.9),
        ),
        child: Icon(_icon, size: 21, color: look.icon),
      ),
      const SizedBox(height: 6),
      Text(
        look.state,
        style: Nx.uiSmall.copyWith(
          fontSize: 10,
          height: 1.2,
          color: Nx.ink.withValues(alpha: 0.62),
        ),
      ),
    ],
  );

  // ---------------------------------------------------------------- 1
  /// تعبئة سماوية خفيفة، من غير أي حد.
  static final List<_Look> _v1 = [
    _Look(state: 'عادي', fill: Nx.cyan.withValues(alpha: 0.10), icon: Nx.cyan),
    _Look(state: 'مضغوط', fill: Nx.cyan.withValues(alpha: 0.20), icon: Nx.cyan),
    _Look(state: 'محدد', fill: Nx.cyan.withValues(alpha: 0.26), icon: Nx.ink),
  ];

  // ---------------------------------------------------------------- 2
  /// أيقونة بس: مفيش تعبئة ومفيش حد، مساحة اللمس 44×44.
  static final List<_Look> _v2 = [
    _Look(state: 'عادي', fill: Colors.transparent, icon: Nx.cyan),
    _Look(
      state: 'مضغوط',
      fill: Colors.white.withValues(alpha: 0.08),
      icon: Nx.cyan,
    ),
    _Look(state: 'محدد', fill: Colors.transparent, icon: Nx.ink),
  ];

  // ---------------------------------------------------------------- 3
  /// تعبئة خفيفة + حد سماوي أهدى من الحالي (0.22 ← 0.10).
  static final List<_Look> _v3 = [
    _Look(
      state: 'عادي',
      fill: Nx.cyan.withValues(alpha: 0.08),
      edge: Nx.cyan.withValues(alpha: 0.10),
      icon: Nx.cyan,
    ),
    _Look(
      state: 'مضغوط',
      fill: Nx.cyan.withValues(alpha: 0.16),
      edge: Nx.cyan.withValues(alpha: 0.18),
      icon: Nx.cyan,
    ),
    _Look(
      state: 'محدد',
      fill: Nx.cyan.withValues(alpha: 0.22),
      edge: Nx.cyan.withValues(alpha: 0.45),
      icon: Nx.ink,
    ),
  ];
}

/// شكل واحد من حالات الزر: التعبئة والحد ولون الأيقونة.
class _Look {
  final String state;
  final Color fill;
  final Color? edge;
  final Color icon;
  const _Look({
    required this.state,
    required this.fill,
    required this.icon,
    this.edge,
  });
}
