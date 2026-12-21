import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/glass_core/glass_core.dart';

Widget _app(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

/// ماتريكس الميل بتاع أول GlassSurface جوّه [of] (الـTransform بتاعه هو أول
/// Transform نازل منه).
Matrix4 _tilt(WidgetTester t, Finder of) => t
    .widget<Transform>(
      find.descendant(of: of, matching: find.byType(Transform)).first,
    )
    .transform;

/// الضغطة بتبدأ بعد مهلة ١٠٠ms، وبعدين الأنيميشن ٤٠٠–٥٠٠ms.
Future<TestGesture> _hold(WidgetTester t, Offset at) async {
  final g = await t.startGesture(at);
  await t.pump(const Duration(milliseconds: 150));
  await t.pump(const Duration(milliseconds: 700));
  return g;
}

void main() {
  group('GlassPolicy', () {
    test('reference carries the HTML numbers; frozen has no motion', () {
      expect(GlassPolicy.reference.hoverScale, 0.975);
      expect(GlassPolicy.reference.tiltDeg, 25);
      expect(GlassPolicy.reference.touchRimSweep, 0);
      expect(GlassPolicy.reference.separateClocks, isTrue);
      expect(GlassPolicy.frozen.hasMotion, isFalse);
      expect(GlassPolicy.frozen.separateClocks, isFalse);
      expect(GlassPolicy.frozen.touchRimSweep, 1);
    });

    test('motion is full for button-sized surfaces, restrained for large', () {
      const ref = GlassPolicy.reference;
      expect(ref.motionScale(const Size(160, 48)), 1.0);
      expect(ref.motionScale(const Size(320, 56)), 1.0);
      expect(ref.motionScale(const Size(320, 120)), closeTo(0.28, 1e-9));
      expect(ref.motionScale(const Size(320, 200), broad: true), 0.28);
      expect(ref.motionScale(const Size(44, 44), broad: true), 1.0);
      expect(GlassPolicy.frozen.motionScale(const Size(320, 200)), 1.0);
    });

    test('touch rim is pinned at -75deg in reference, sweeps when frozen', () {
      expect(
        GlassTokens.rimAngle(1, 0, false, GlassPolicy.reference.touchRimSweep),
        -75,
      );
      expect(
        GlassTokens.rimAngle(1, 0, false, GlassPolicy.frozen.touchRimSweep),
        -125,
      );
      // الماوس زي ما هو في الاتنين.
      expect(GlassTokens.rimAngle(0, 1, true, 0), -125);
      expect(GlassTokens.rimAngle(1, 1, true, 0), -75);
    });

    test('rim and body use separate clocks (500ms vs 400ms)', () {
      expect(GlassTokens.rimTime, const Duration(milliseconds: 500));
      expect(GlassTokens.time, const Duration(milliseconds: 400));
    });
  });

  group('press motion', () {
    testWidgets('standalone button gets the full 25deg tilt + 0.975 scale', (
      t,
    ) async {
      await t.pumpWidget(_app(GlassSurface(label: 'ok', onTap: () {})));
      final f = find.byType(GlassSurface);
      expect(_tilt(t, f).storage, orderedEquals(Matrix4.identity().storage));
      final g = await _hold(t, t.getCenter(f));
      final m = _tilt(t, f);
      expect(
        m.entry(1, 1),
        closeTo(0.975 * math.cos(25 * math.pi / 180), 0.01),
      );
      await g.up();
      await t.pumpAndSettle();
      expect(_tilt(t, f).storage, orderedEquals(Matrix4.identity().storage));
    });

    testWidgets('GlassFrozen keeps the previous no-motion behaviour', (t) async {
      var taps = 0;
      await t.pumpWidget(
        _app(GlassFrozen(child: GlassSurface(label: 'ok', onTap: () => taps++))),
      );
      final f = find.byType(GlassSurface);
      final g = await _hold(t, t.getCenter(f));
      expect(_tilt(t, f).storage, orderedEquals(Matrix4.identity().storage));
      await g.up();
      await t.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('nested controls', () {
    Widget parentWith(
      Widget child,
      VoidCallback onParent,
    ) => _app(
      SizedBox(
        width: 320,
        height: 56,
        child: GlassSurface(
          expand: true,
          onTap: onParent,
          child: Center(child: child),
        ),
      ),
    );

    testWidgets('pressing a child control does not press or tilt the parent', (
      t,
    ) async {
      var parentTaps = 0, childTaps = 0;
      await t.pumpWidget(
        parentWith(
          SizedBox(
            width: 80,
            height: 40,
            child: GlassSurface(
              expand: true,
              onTap: () => childTaps++,
              child: const Center(child: Text('c')),
            ),
          ),
          () => parentTaps++,
        ),
      );
      final parent = find.byType(GlassSurface).first;
      final child = find.byType(GlassSurface).last;
      final g = await _hold(t, t.getCenter(find.text('c')));
      expect(_tilt(t, parent).storage, orderedEquals(Matrix4.identity().storage));
      expect(_tilt(t, child).storage, orderedEquals(Matrix4.identity().storage));
      await g.up();
      await t.pumpAndSettle();
      expect(childTaps, 1);
      expect(parentTaps, 0);

      // الضغط على الأب نفسه (برا الابن) لسه بيشتغل.
      await t.tapAt(t.getTopLeft(parent) + const Offset(12, 28));
      await t.pumpAndSettle();
      expect(parentTaps, 1);
      expect(childTaps, 1);
    });

    testWidgets('a slider inside a parent keeps dragging and spares the parent', (
      t,
    ) async {
      var parentTaps = 0;
      double v = 0.5;
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 320,
            height: 56,
            child: GlassSurface(
              expand: true,
              onTap: () => parentTaps++,
              child: StatefulBuilder(
                builder: (context, setState) => GlassNestedControl(
                  child: Slider(value: v, onChanged: (x) => setState(() => v = x)),
                ),
              ),
            ),
          ),
        ),
      );
      final parent = find.byType(GlassSurface);
      final g = await _hold(t, t.getCenter(find.byType(Slider)));
      expect(_tilt(t, parent).storage, orderedEquals(Matrix4.identity().storage));
      await g.up();
      await t.pumpAndSettle();
      await t.drag(find.byType(Slider), const Offset(60, 0));
      await t.pumpAndSettle();
      expect(v, isNot(0.5));
      expect(parentTaps, 0);
    });

    testWidgets('controls inside a GlassCompound stay still but still work', (
      t,
    ) async {
      var taps = 0;
      await t.pumpWidget(
        _app(
          GlassCompound(
            child: GlassSurface(label: 'play', onTap: () => taps++),
          ),
        ),
      );
      final f = find.byType(GlassSurface);
      final g = await _hold(t, t.getCenter(f));
      expect(_tilt(t, f).storage, orderedEquals(Matrix4.identity().storage));
      await g.up();
      await t.pumpAndSettle();
      expect(taps, 1);
    });
  });
}
