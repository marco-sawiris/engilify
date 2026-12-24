import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:engilify/glass_core/glass_core.dart';

void main() {
  testWidgets('GlassSurface fires onTap and keeps selected semantics',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: GlassSurface(
            label: 'تجربة',
            selected: true,
            onTap: () => taps++,
          ),
        ),
      ),
    ));
    await tester.tap(find.text('تجربة'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(
      tester.getSemantics(find.byType(GlassSurface)),
      matchesSemantics(
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        // FocusableActionDetector بيدي الزرار إجراء focus (تنقّل بالكيبورد)،
        // فالتست لازم يتوقعه — من غيره التست مستحيل ينجح.
        hasFocusAction: true,
        label: 'تجربة',
      ),
    );
  });

  testWidgets('disabled GlassSurface ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: GlassSurface(
            label: 'x',
            enabled: false,
            onTap: () => taps++,
          ),
        ),
      ),
    ));
    await tester.tap(find.text('x'), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('GlassSurface uses the shared press scale', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: GlassSurface(
            onTap: () {},
            child: const Text('press'),
          ),
        ),
      ),
    ));
    final surface = find.byType(GlassSurface);
    final transform = find.descendant(
      of: surface,
      matching: find.byType(Transform),
    ).first;
    double scale() => tester
        .widget<Transform>(transform)
        .transform
        .entry(0, 0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('press')),
    );
    // Dispatch pointer-down/onTapDown first; then advance the press animation.
    await tester.pump();
    await tester.pump(GlassTokens.pressDuration);
    expect(scale(), closeTo(GlassTokens.pressScale, 0.01));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(scale(), closeTo(1, 0.001));
  });

  test('rim angle follows the reference', () {
    expect(GlassTokens.rimAngle(0, 0, true), -75);
    expect(GlassTokens.rimAngle(0, 1, true), -125); // hover
    expect(GlassTokens.rimAngle(1, 1, true), -75); // active
    expect(GlassTokens.border(16), 1.0);
    expect(GlassTokens.border(100), 4.0);
  });

  test('shared glass and motion tokens stay consistent', () {
    expect(GlassTokens.buttonRadius, 8);
    expect(GlassTokens.rowRadius, 16);
    expect(GlassTokens.cardRadius, 28);
    expect(GlassTokens.sheetRadius, 32);
    expect(GlassTokens.imageCardRadius, 14);
    expect(GlassTokens.circularRadius, 999);
    expect(GlassTokens.backdropBlur, 16);
    expect(GlassTokens.blurSigma(14, 0), 16);
    expect(GlassTokens.pressScale, 0.94);
    expect(GlassTokens.pressTiltDeg, 25);
    expect(GlassTokens.pressDuration, const Duration(milliseconds: 180));
    expect(GlassTokens.time, const Duration(milliseconds: 400));
    expect(GlassTokens.homeHeroTiltDeg, 8);
    expect(GlassTokens.homeHeroPressScale, 1.0);
    expect(GlassTokens.tiltDeg, 25);
  });

  test('motion presets are adjustable', () {
    final sweep = GlassTokens.touchRimSweep, persp = GlassTokens.perspective;
    addTearDown(() {
      GlassTokens.touchRimSweep = sweep;
      GlassTokens.perspective = persp;
    });
    GlassTokens.strictReference();
    expect(GlassTokens.rimAngle(1, 0, false), -75); // touch: rim pinned
    GlassTokens.clearMotion();
    expect(GlassTokens.rimAngle(1, 0, false), -125); // touch: rim sweeps
    expect(GlassTokens.perspective, greaterThan(0));
  });

  test('glassStrip keeps shape/radius and drops fill/border', () {
    final d = glassStrip(BoxDecoration(
      color: Colors.red,
      border: Border.all(color: Colors.cyan),
      borderRadius: BorderRadius.circular(12),
    ));
    expect(d.color, isNull);
    expect(d.border, isNull);
    expect(d.borderRadius, BorderRadius.circular(12));
  });

  testWidgets('quiet tab with white tint still taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 80,
            height: 50,
            child: GlassSurface(
              overlay: true,
              quiet: true,
              expand: true,
              inset: false,
              selected: true,
              selectedTint: Colors.white,
              onTap: () => taps++,
              child: const Center(child: Text('tab')),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('tab'));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });
}
