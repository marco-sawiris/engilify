import 'dart:ui';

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

/// لوحة القرار التانية: شكل الأزرار نفسها (مش الأيقونات).
/// تلات معالجات، وكل معالجة على الخلفيتين اللي التطبيق بيشغّلهم فعلاً:
/// كحلي التطبيق و«أبيض سادة» (0xFFF5F6F8) اللي في خلفيات التطبيق.
class NxButtonsBoard extends StatelessWidget {
  const NxButtonsBoard({super.key});

  /// خلفية القراءة البيضاء اللي التطبيق فعلاً بيشغّلها (c-white).
  static const Color _light = Color(0xFFF5F6F8);

  /// سماوي غامق للخلفية الفاتحة — نفس الدور، بس مقروء.
  static const Color _deepCyan = Color(0xFF0E7C8C);

  static const _names = [
    'تعبئة بيضاء، بدون حد',
    'زجاج + الحافة الفاتحة',
    'تعبئة سماوية، بدون حد',
  ];
  static const _states = ['عادي', 'مضغوط', 'معطّل'];

  @override
  Widget build(BuildContext context) => NxScaffold(
    title: 'الأزرار',
    subtitle: 'على الغامق والفاتح',
    showBack: false,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 2, Nx.gutter, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'نفس المقاسات، والفرق في السطح واللون بس.',
              style: Nx.uiSmall.copyWith(fontSize: 10.5, height: 1.4),
            ),
            const SizedBox(height: 6),
            for (var s = 0; s < 3; s++) ...[
              if (s > 0) const SizedBox(height: 8),
              _section(s),
            ],
            const SizedBox(height: 10),
            _secondaryStrip(),
          ],
        ),
      ),
    ),
  );

  Widget _section(int style) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.08),
            ),
            child: Nx.digits(
              '${style + 1}',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Nx.ink,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            _names[style],
            style: Nx.uiSmall.copyWith(
              fontSize: 10.5,
              height: 1.2,
              color: Nx.ink.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
      const SizedBox(height: 5),
      _band(style: style, light: false),
      const SizedBox(height: 5),
      _band(style: style, light: true),
    ],
  );

  /// شريط الخلفية: كحلي التطبيق أو الأبيض السادة، وجواه نفس الزر بتلات حالات.
  Widget _band({required int style, required bool light}) => Container(
    padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
    decoration: BoxDecoration(
      color: light ? _light : Nx.navy,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: light
            ? Colors.black.withValues(alpha: 0.10)
            : Colors.white.withValues(alpha: 0.10),
        width: 0.9,
      ),
    ),
    child: Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: _cell(style, i, light)),
        ],
      ],
    ),
  );

  Widget _cell(int style, int state, bool light) => Column(
    children: [
      _btn(style: style, state: state, light: light, wide: true),
      const SizedBox(height: 3),
      Text(
        _states[state],
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 9,
          height: 1.1,
          color: light
              ? Nx.navy.withValues(alpha: 0.62)
              : Nx.ink.withValues(alpha: 0.60),
        ),
      ),
    ],
  );

  /// الثانوي والصغير: التلات معالجات جنب بعض على الخلفيتين (حالة عادية).
  Widget _secondaryStrip() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'الثانوي والصغير بالتلات معالجات (عادي)',
        style: Nx.uiSmall.copyWith(
          fontSize: 10,
          height: 1.2,
          color: Nx.ink.withValues(alpha: 0.55),
        ),
      ),
      const SizedBox(height: 6),
      for (final light in [false, true]) ...[
        Container(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          decoration: BoxDecoration(
            color: light ? _light : Nx.navy,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: light
                  ? Colors.black.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.10),
              width: 0.9,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  for (var st = 0; st < 3; st++) ...[
                    if (st > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _btn(
                        style: st,
                        state: 0,
                        light: light,
                        wide: false,
                        type: 1,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  for (var st = 0; st < 3; st++) ...[
                    if (st > 0) const SizedBox(width: 6),
                    Expanded(
                      child: _btn(
                        style: st,
                        state: 0,
                        light: light,
                        wide: false,
                        type: 2,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
      ],
    ],
  );

  Widget _btn({
    required int style,
    required int state,
    required bool light,
    required bool wide,
    int type = 0,
  }) {
    final (h, fs, radius, label, icon) = switch (type) {
      1 => (44.0, 12.5, Nx.rBtn, 'حفظ', Icons.bookmark_border_rounded),
      2 => (32.0, 11.0, 12.0, 'نسخ', Icons.copy_rounded),
      _ => (Nx.btn, 13.5, Nx.rBtn, 'التالي', Icons.chevron_left_rounded),
    };
    final off = state == 2;
    final pressed = state == 1;

    // لون النص: سماوي على الغامق، وسماوي غامق أو كحلي على الفاتح.
    final Color fg = switch ((style, light)) {
      (2, false) => off ? Nx.ink.withValues(alpha: 0.40) : Nx.ink,
      (2, true) => off ? Nx.navy.withValues(alpha: 0.35) : Nx.navy,
      (_, false) => off ? Nx.ink.withValues(alpha: 0.40) : Nx.cyan,
      (_, true) => off ? Nx.navy.withValues(alpha: 0.35) : _deepCyan,
    };

    final Color fill = switch ((style, light)) {
      // 1: تعبئة سادة بدون حد
      (0, false) => Colors.white.withValues(
        alpha: pressed ? 0.22 : (off ? 0.06 : 0.13),
      ),
      (0, true) => Nx.navy.withValues(
        alpha: pressed ? 0.16 : (off ? 0.03 : 0.08),
      ),
      // 2: زجاج + حافة فاتحة
      (1, false) => Colors.white.withValues(
        alpha: pressed ? 0.20 : (off ? 0.06 : 0.13),
      ),
      (1, true) => Colors.white.withValues(
        alpha: pressed ? 0.75 : (off ? 0.35 : 0.55),
      ),
      // 3: تعبئة سماوية
      (_, false) => Nx.cyan.withValues(
        alpha: pressed ? 0.26 : (off ? 0.06 : 0.15),
      ),
      (_, true) => Nx.cyan.withValues(
        alpha: pressed ? 0.30 : (off ? 0.07 : 0.18),
      ),
    };

    final Color? edge = switch ((style, light)) {
      (1, false) => Colors.white.withValues(
        alpha: pressed ? 0.45 : (off ? 0.14 : 0.34),
      ),
      (1, true) => Nx.navy.withValues(
        alpha: pressed ? 0.20 : (off ? 0.05 : 0.12),
      ),
      _ => null,
    };

    return Container(
      height: h,
      width: wide ? null : null,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: type == 2 ? 10 : 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(radius),
        border: edge == null ? null : Border.all(color: edge, width: 0.9),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: type == 0 ? 17 : (type == 1 ? 15 : 13), color: fg),
            SizedBox(width: type == 2 ? 4 : 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: fs,
                fontWeight: type == 0 ? FontWeight.w800 : FontWeight.w700,
                color: fg,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// لوحة القرار التالتة: نفس التلات معالجات، بس على صورة حقيقية من خلفيات
/// التطبيق (جبال في الضباب) بدل اللون السادة. كل معالجة بتظهر مرتين:
/// على الصورة زي ما هي، وعلى الصورة مع سكريم غامق ورا الزر.
class NxButtonsOverPhoto extends StatelessWidget {
  const NxButtonsOverPhoto({super.key});

  static const _photo = 'assets/bg/photo-mist-mountains.jpg';
  static const _names = [
    'تعبئة بيضاء، بدون حد',
    'زجاج + حافة فاتحة',
    'تعبئة سماوية، بدون حد',
  ];
  static const _states = ['عادي', 'مضغوط', 'معطّل'];

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: Image.asset(_photo, fit: BoxFit.cover)),
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.42),
                Colors.black.withValues(alpha: 0.10),
                Colors.black.withValues(alpha: 0.42),
              ],
            ),
          ),
        ),
      ),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 8, Nx.gutter, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'الأزرار على صورة حقيقية (جبال في الضباب)',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  decoration: TextDecoration.none,
                  shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'كل معالجة: الصف الأول على الصورة زي ما هي، والتاني بسكريم غامق ورا الزر.',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 10,
                  height: 1.5,
                  color: Colors.white.withValues(alpha: 0.85),
                  decoration: TextDecoration.none,
                  shadows: const [Shadow(color: Colors.black87, blurRadius: 6)],
                ),
              ),
              const SizedBox(height: 10),
              for (var s = 0; s < 3; s++) ...[
                if (s > 0) const SizedBox(height: 10),
                _section(s),
              ],
            ],
          ),
        ),
      ),
    ],
  );

  Widget _section(int style) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Nx.digits(
              '${style + 1}',
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0A2450),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            _names[style],
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10.5,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              decoration: TextDecoration.none,
              shadows: [Shadow(color: Colors.black87, blurRadius: 6)],
            ),
          ),
        ],
      ),
      const SizedBox(height: 5),
      _row(style, scrim: false),
      const SizedBox(height: 5),
      _row(style, scrim: true),
    ],
  );

  Widget _row(int style, {required bool scrim}) => Row(
    children: [
      for (var i = 0; i < 3; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(
          child: Column(
            children: [
              Container(
                padding: scrim ? const EdgeInsets.all(3) : EdgeInsets.zero,
                decoration: scrim
                    ? BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(Nx.rBtn + 3),
                      )
                    : null,
                child: _btn(style, i),
              ),
              const SizedBox(height: 3),
              Text(
                _states[i],
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 9,
                  height: 1.1,
                  color: Colors.white.withValues(alpha: 0.85),
                  decoration: TextDecoration.none,
                  shadows: const [Shadow(color: Colors.black87, blurRadius: 5)],
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _btn(int style, int state) {
    final off = state == 2;
    final pressed = state == 1;
    final fg = switch (style) {
      2 => off ? Colors.white.withValues(alpha: 0.45) : Colors.white,
      _ => off ? Nx.cyan.withValues(alpha: 0.40) : Nx.cyan,
    };
    final fill = switch (style) {
      0 => Colors.white.withValues(alpha: pressed ? 0.22 : (off ? 0.06 : 0.13)),
      1 => Colors.white.withValues(alpha: pressed ? 0.20 : (off ? 0.06 : 0.13)),
      _ => Nx.cyan.withValues(alpha: pressed ? 0.26 : (off ? 0.06 : 0.15)),
    };
    final edge = style == 1
        ? Colors.white.withValues(alpha: pressed ? 0.45 : (off ? 0.14 : 0.34))
        : null;

    final content = Container(
      height: Nx.btn,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(Nx.rBtn),
        border: edge == null ? null : Border.all(color: edge, width: 0.9),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chevron_left_rounded, size: 17, color: fg),
            const SizedBox(width: 6),
            Text(
              'التالي',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: fg,
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );

    // الزجاج الحقيقي: بلور للصورة اللي وراه، مش تعبئة سادة.
    if (style != 1) return content;
    return ClipRRect(
      borderRadius: BorderRadius.circular(Nx.rBtn),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: content,
      ),
    );
  }
}

/// لوحة الزجاج: زر زجاجي من غير أي أبيض — أربع ألوان بس (#071B3B،
/// #030711، #20C7E8، #123FCE). شفافية وبلور على صورة حقيقية وعلى الكحلي.
class NxGlassButtonBoard extends StatelessWidget {
  const NxGlassButtonBoard({super.key});

  static const _photo = 'assets/bg/photo-mist-mountains.jpg';
  static const _states = ['عادي', 'مضغوط', 'معطّل'];

  static const _navy = Color(0xFF071B3B);
  static const _deep = Color(0xFF030711);
  static const _cyan = Color(0xFF20C7E8);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        flex: 46,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRect(
                child: Transform.scale(
                  scale: 1.8,
                  alignment: Alignment.topCenter,
                  child: Image.asset(_photo, fit: BoxFit.cover),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Nx.gutter, 40, Nx.gutter, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _caption('على صورة حقيقية — كحلي شفاف', onPhoto: true),
                    const SizedBox(height: 6),
                    _row(onPhoto: true),
                    const SizedBox(height: 10),
                    _caption(
                      'نفس الزر + سكريم كحلي #030711 بشفافية 0.18',
                      onPhoto: true,
                    ),
                    const SizedBox(height: 6),
                    _row(onPhoto: true, scrim: 0.18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        flex: 24,
        child: Container(
          color: Nx.navy,
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 12, Nx.gutter, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _caption('على الكحلي السادة', onPhoto: false),
              const SizedBox(height: 8),
              _row(onPhoto: false),
            ],
          ),
        ),
      ),
      Container(
        width: double.infinity,
        color: _deep,
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 12, Nx.gutter, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _num('بلور الخلفية: 14 — مفيش أي أبيض في الزر'),
            _num('التعبئة (كحلي #071B3B → #030711): 0.45→0.30 عادي'),
            _num('مضغوط: 0.55→0.40 | معطّل: 0.30→0.18'),
            _num(
              'الحافة: #20C7E8 بشفافية 0.22 (مضغوط 0.38 / معطّل 0.10)، سماكة 0.9',
            ),
            _num('لمعة داخلية: #20C7E8 بشفافية 0.18 (معطّل 0.06)، خط 1'),
            _num('النص: #20C7E8 (معطّل 0.40) + ظل #030711 0.45 بلور 4'),
            _num('سكريم الصورة: #030711 بشفافية 0.18 تحت التعبئة'),
          ],
        ),
      ),
    ],
  );

  Widget _caption(String t, {required bool onPhoto}) => Text(
    t,
    textAlign: TextAlign.right,
    style: TextStyle(
      fontFamily: 'Cairo',
      fontSize: 11,
      fontWeight: FontWeight.w800,
      color: Nx.ink,
      decoration: TextDecoration.none,
      shadows: onPhoto
          ? const [Shadow(color: Colors.black87, blurRadius: 6)]
          : null,
    ),
  );

  Widget _num(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Text(
      t,
      textAlign: TextAlign.right,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 10,
        height: 1.35,
        color: Nx.ink.withValues(alpha: 0.72),
        decoration: TextDecoration.none,
      ),
    ),
  );

  Widget _row({required bool onPhoto, double scrim = 0}) => Row(
    children: [
      for (var i = 0; i < 3; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              _glass(i, scrim: scrim),
              const SizedBox(height: 4),
              Text(
                _states[i],
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 9.5,
                  height: 1.1,
                  color: Nx.ink.withValues(alpha: 0.80),
                  decoration: TextDecoration.none,
                  shadows: onPhoto
                      ? const [Shadow(color: Colors.black87, blurRadius: 5)]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ],
    ],
  );

  /// الزجاج: بلور + تدرّج كحلي شفاف + حافة سماوية + لمعة سماوية.
  Widget _glass(int state, {double scrim = 0}) {
    final pressed = state == 1;
    final off = state == 2;
    final (a1, a2) = switch (state) {
      1 => (0.55, 0.40),
      2 => (0.30, 0.18),
      _ => (0.45, 0.30),
    };
    final rim = pressed ? 0.38 : (off ? 0.10 : 0.22);
    final glow = off ? 0.06 : (pressed ? 0.28 : 0.18);
    final fg = off ? _cyan.withValues(alpha: 0.40) : _cyan;
    const r = Nx.rBtn;
    return ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: Nx.btn,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _navy.withValues(alpha: a1),
                _navy.withValues(alpha: a2),
                _deep.withValues(alpha: a2),
                _deep.withValues(alpha: a1),
              ],
              stops: const [0.0, 0.40, 0.72, 1.0],
            ),
            border: Border.all(color: _cyan.withValues(alpha: rim), width: 0.9),
          ),
          child: Stack(
            children: [
              if (scrim > 0)
                Positioned.fill(
                  child: ColoredBox(color: _deep.withValues(alpha: scrim)),
                ),
              Positioned(
                top: 0.9,
                left: 12,
                right: 12,
                child: Container(
                  height: 1,
                  color: _cyan.withValues(alpha: glow),
                ),
              ),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_left_rounded, size: 17, color: fg),
                      const SizedBox(width: 6),
                      Text(
                        'التالي',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: fg,
                          decoration: TextDecoration.none,
                          shadows: [
                            Shadow(
                              color: _deep.withValues(alpha: 0.45),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// مقارنة: الزر الزجاجي الكحلي (ag89) جنب الزجاج الأزرق من ألوان التطبيق
/// (#123FCE و#20C7E8). مفيش أبيض ومفيش أسود في أي منهم.
class NxGlassCompareBoard extends StatelessWidget {
  const NxGlassCompareBoard({super.key});

  static const _photo = 'assets/bg/photo-mist-mountains.jpg';
  static const _states = ['عادي', 'مضغوط', 'معطّل'];

  static const _navy = Color(0xFF071B3B);
  static const _deep = Color(0xFF030711);
  static const _cyan = Color(0xFF20C7E8);
  static const _royal = Color(0xFF123FCE);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        flex: 48,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRect(
                child: Transform.scale(
                  scale: 1.8,
                  alignment: Alignment.topCenter,
                  child: Image.asset(_photo, fit: BoxFit.cover),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Nx.gutter, 38, Nx.gutter, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _caption('على صورة حقيقية', onPhoto: true),
                    const SizedBox(height: 6),
                    Expanded(child: _columns(onPhoto: true)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      Expanded(
        flex: 28,
        child: Container(
          color: Nx.navy,
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 10, Nx.gutter, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _caption('على الكحلي السادة', onPhoto: false),
              const SizedBox(height: 6),
              Expanded(child: _columns(onPhoto: false)),
            ],
          ),
        ),
      ),
      Container(
        width: double.infinity,
        color: _deep,
        padding: const EdgeInsets.fromLTRB(Nx.gutter, 10, Nx.gutter, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _num(
              'الاتنين: بلور 14 + شفافية بتورّي الصورة من ورا، ومفيش أبيض ولا أسود',
            ),
            _num(
              'كحلي — تعبئة #071B3B ← #030711: 0.45→0.30 | مضغوط 0.55→0.40 | معطّل 0.30→0.18',
            ),
            _num('أزرق — تعبئة #123FCE ← #20C7E8: 0.42→0.30 وكحلي 0.14→0.22'),
            _num(
              'أزرق مضغوط: 0.52→0.40 و0.20→0.30 | معطّل: 0.26→0.18 و0.08→0.12',
            ),
            _num(
              'الحافة واللمعة والنص: #20C7E8 (حافة 0.22 / مضغوط 0.38 / معطّل 0.10)',
            ),
          ],
        ),
      ),
    ],
  );

  Widget _caption(String t, {required bool onPhoto}) => Text(
    t,
    textAlign: TextAlign.right,
    style: TextStyle(
      fontFamily: 'Cairo',
      fontSize: 11,
      fontWeight: FontWeight.w800,
      color: Nx.ink,
      decoration: TextDecoration.none,
      shadows: onPhoto
          ? const [Shadow(color: Colors.black87, blurRadius: 6)]
          : null,
    ),
  );

  Widget _num(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Text(
      t,
      textAlign: TextAlign.right,
      style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: 9.5,
        height: 1.3,
        color: Nx.ink.withValues(alpha: 0.72),
        decoration: TextDecoration.none,
      ),
    ),
  );

  Widget _columns({required bool onPhoto}) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: _column('كحلي', false, onPhoto)),
      const SizedBox(width: 10),
      Expanded(child: _column('أزرق', true, onPhoto)),
    ],
  );

  Widget _column(String title, bool blue, bool onPhoto) => Column(
    children: [
      Text(
        title,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: Nx.ink.withValues(alpha: 0.85),
          decoration: TextDecoration.none,
          shadows: onPhoto
              ? const [Shadow(color: Colors.black87, blurRadius: 5)]
              : null,
        ),
      ),
      const SizedBox(height: 5),
      for (var i = 0; i < 3; i++) ...[
        if (i > 0) const SizedBox(height: 7),
        _glass(i, blue: blue),
        const SizedBox(height: 3),
        Text(
          _states[i],
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 9,
            height: 1.1,
            color: Nx.ink.withValues(alpha: 0.75),
            decoration: TextDecoration.none,
            shadows: onPhoto
                ? const [Shadow(color: Colors.black87, blurRadius: 5)]
                : null,
          ),
        ),
      ],
    ],
  );

  Widget _glass(int state, {required bool blue}) {
    final pressed = state == 1;
    final off = state == 2;
    final List<Color> colors;
    if (!blue) {
      final (a1, a2) = switch (state) {
        1 => (0.55, 0.40),
        2 => (0.30, 0.18),
        _ => (0.45, 0.30),
      };
      colors = [
        _navy.withValues(alpha: a1),
        _navy.withValues(alpha: a2),
        _deep.withValues(alpha: a2),
        _deep.withValues(alpha: a1),
      ];
    } else {
      final (a1, a2) = switch (state) {
        1 => (0.52, 0.40),
        2 => (0.26, 0.18),
        _ => (0.42, 0.30),
      };
      final (c1, c2) = switch (state) {
        1 => (0.20, 0.30),
        2 => (0.08, 0.12),
        _ => (0.14, 0.22),
      };
      colors = [
        _royal.withValues(alpha: a1),
        _royal.withValues(alpha: a2),
        _cyan.withValues(alpha: c1),
        _cyan.withValues(alpha: c2),
      ];
    }
    final rim = pressed ? 0.38 : (off ? 0.10 : 0.22);
    final fg = off ? _cyan.withValues(alpha: 0.40) : _cyan;
    const r = Nx.rBtn;
    return ClipRRect(
      borderRadius: BorderRadius.circular(r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: Nx.btn,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
              stops: const [0.0, 0.40, 0.72, 1.0],
            ),
            border: Border.all(color: _cyan.withValues(alpha: rim), width: 0.9),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0.9,
                left: 12,
                right: 12,
                child: Container(
                  height: 1,
                  color: _cyan.withValues(
                    alpha: off ? 0.06 : (pressed ? 0.28 : 0.18),
                  ),
                ),
              ),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_left_rounded, size: 17, color: fg),
                      const SizedBox(width: 6),
                      Text(
                        'التالي',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: fg,
                          decoration: TextDecoration.none,
                          shadows: [
                            Shadow(
                              color: _deep.withValues(alpha: 0.45),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// زر الأيقونة الزجاجي الدائري زي مرجع ماركو: دايرة زجاج شفافة على صورة
/// فيها تفاصيل، أيقونة بيضاء، من غير حافة ولا تعبئة لون ولا ظل.
/// الصفوف: تلات قيم بلور × تلات حالات، وتحتهم تلات شفافيات للتعبئة.
class NxCircleGlassBoard extends StatelessWidget {
  const NxCircleGlassBoard({super.key});

  static const _photo = 'assets/bg/ph-sea.jpg';
  static const _states = ['عادي', 'مضغوط', 'معطّل'];

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: Image.asset(_photo, fit: BoxFit.cover)),
      Positioned.fill(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Nx.gutter, 36, Nx.gutter, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _t('زر الأيقونة الزجاجي — زي المرجع'),
              const SizedBox(height: 2),
              _t('دايرة 44، أيقونة بيضاء، من غير حافة ولا ظل', small: true),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final b in [8.0, 12.0, 16.0]) ...[
                    if (b > 8) const SizedBox(width: 10),
                    Expanded(child: _blurColumn(b)),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _t('نفس الزر بمقاس 64 زي المرجع — بلور 12 / 18', small: true),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final b in [12.0, 18.0]) ...[
                    if (b > 12) const SizedBox(width: 12),
                    _circle(64, b, 0.10, 0),
                    const SizedBox(width: 8),
                    _t('بلور ${b.toInt()}', small: true),
                  ],
                  const Spacer(),
                ],
              ),
              const SizedBox(height: 14),
              _t('تعبئة أبيض 0.06 / 0.10 / 0.14 عند بلور 12', small: true),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final a in [0.06, 0.10, 0.14]) ...[
                    if (a > 0.06) const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        children: [
                          _circle(44, 12, a, 0),
                          const SizedBox(height: 4),
                          _t('$a', small: true),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF030711).withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _t(
                      'مضغوط: تعبئة 0.18 | معطّل: 0.05 والأيقونة 0.40',
                      small: true,
                    ),
                    _t(
                      'كل الدواير: بلور + تعبئة أبيض، صفر حافة وصفر ظل',
                      small: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _t(String s, {bool small = false}) => Text(
    s,
    textAlign: TextAlign.right,
    style: TextStyle(
      fontFamily: 'Cairo',
      fontSize: small ? 10 : 12,
      height: 1.5,
      fontWeight: small ? FontWeight.w600 : FontWeight.w800,
      color: Colors.white,
      decoration: TextDecoration.none,
      shadows: const [Shadow(color: Colors.black87, blurRadius: 6)],
    ),
  );

  Widget _blurColumn(double blur) => Column(
    children: [
      _t('بلور ${blur.toInt()}', small: true),
      const SizedBox(height: 6),
      for (var i = 0; i < 3; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        _circle(44, blur, 0.10, i),
        const SizedBox(height: 4),
        _t(_states[i], small: true),
      ],
    ],
  );

  Widget _circle(double size, double blur, double alpha, int state) {
    final a = state == 1 ? 0.18 : (state == 2 ? 0.05 : alpha);
    final icon = state == 2
        ? Colors.white.withValues(alpha: 0.40)
        : Colors.white;
    return ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          color: Colors.white.withValues(alpha: a),
          child: Icon(Icons.play_arrow_rounded, size: size * 0.48, color: icon),
        ),
      ),
    );
  }
}
