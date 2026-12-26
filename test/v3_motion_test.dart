import 'package:engilify/glass_core/glass_press.dart';
import 'package:engilify/motion.dart';
import 'package:engilify/newui/v3/v3.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('quick tap dispatches immediately and holds both effects', (
    t,
  ) async {
    var taps = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Center(
          child: GlassPress(
            radius: 8,
            onTap: () => taps++,
            child: const SizedBox.square(dimension: 100),
          ),
        ),
      ),
    );
    final button = find.byType(GlassPress);
    double scale() => t
        .widget<Transform>(
          find.descendant(of: button, matching: find.byType(Transform)),
        )
        .transform
        .entry(0, 0);
    double glow() =>
        (t
                    .widget<DecoratedBox>(
                      find.descendant(
                        of: button,
                        matching: find.byType(DecoratedBox),
                      ),
                    )
                    .decoration
                as BoxDecoration)
            .color!
            .a;
    await t.tap(button);
    expect(taps, 1);
    await t.pump();
    await t.pump(Motion.fast + const Duration(milliseconds: 1));
    await t.pump();
    expect(scale(), closeTo(Motion.pressScale, .0001));
    expect(glow(), greaterThan(0));
    await t.pump(Motion.pressHold);
    expect(scale(), closeTo(Motion.pressScale, .0001));
    expect(glow(), greaterThan(0));
    await t.pump(Motion.fast);
    expect(scale(), 1);
    expect(glow(), 0);
  });

  testWidgets('first frame stagger is capped and survives lazy recycling', (
    t,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await t.pumpWidget(
      MaterialApp(
        home: ListView.builder(
          controller: scroll,
          cacheExtent: 0,
          itemCount: 100,
          itemExtent: 40,
          itemBuilder: (_, i) => V3Enter(index: i, child: Text('row $i')),
        ),
      ),
    );
    double opacity(int i) => t
        .widget<Opacity>(
          find
              .ancestor(of: find.text('row $i'), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    await t.pump(Motion.stagger);
    expect(opacity(0), greaterThan(0));
    expect(opacity(1), 0);
    await t.pump(Motion.stagger * 8);
    expect(opacity(8), greaterThan(0));
    expect(opacity(11), opacity(8));
    await t.pumpAndSettle();
    scroll.jumpTo(2000);
    await t.pump();
    scroll.jumpTo(0);
    await t.pump();
    expect(find.text('row 0'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(V3Enter), matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testWidgets('tab line moves on both routes, including back to home', (
    t,
  ) async {
    Widget page(int index) => Scaffold(
      bottomNavigationBar: Builder(
        builder: (context) => V3Nav(
          active: index,
          showMini: false,
          onPick: (next) {
            if (next == 0) {
              Navigator.pop(context);
            } else {
              Navigator.push(context, v3Route(context, page(next)));
            }
          },
        ),
      ),
    );
    await t.pumpWidget(MaterialApp(home: page(0)));
    final line = find.byKey(const ValueKey('v3-tab-line'));
    double x() => t.getCenter(line.last).dx;
    final start = x();
    await t.tap(find.byIcon(Icons.menu_book_rounded).first);
    await t.pump();
    await t.pump(Motion.indicator ~/ 2);
    final mid = x();
    expect(mid, isNot(start));
    await t.pumpAndSettle();
    final end = x();
    expect((mid - start).abs(), lessThan((end - start).abs()));
    await t.tap(find.byIcon(Icons.home_rounded).first);
    await t.pump();
    await t.pump(Motion.indicator ~/ 2);
    expect(x(), closeTo(end + (start - end) * Motion.ease.transform(.5), 1));
    await t.pumpAndSettle();
    expect(x(), start);
  });

  testWidgets('sheet rises ten logical pixels and retains drag dismissal', (
    t,
  ) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: Text('open'))));
    final context = t.element(find.text('open'));
    showV3Sheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => const SizedBox(height: 200, child: Text('sheet')),
    );
    await t.pump();
    await t.pump(Motion.medium ~/ 2);
    final during = t.getTopLeft(find.text('sheet')).dy;
    await t.pumpAndSettle();
    final rest = t.getTopLeft(find.text('sheet')).dy;
    expect(
      during - rest,
      closeTo(Motion.pageRise * (1 - Motion.ease.transform(.5)), .1),
    );
    await t.drag(find.text('sheet'), const Offset(0, 180));
    await t.pumpAndSettle();
    expect(find.text('sheet'), findsNothing);
  });

  testWidgets('accessible navigation disables route, row and press motion', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        builder: (_, child) => MediaQuery(
          data: const MediaQueryData(accessibleNavigation: true),
          child: child!,
        ),
        home: V3Enter(
          child: GlassPress(
            radius: 8,
            onTap: () {},
            child: const Text('ready'),
          ),
        ),
      ),
    );
    final context = t.element(find.text('ready'));
    final route = v3Route<void>(context, const SizedBox());
    expect(route.transitionDuration, Duration.zero);
    expect(route.reverseTransitionDuration, Duration.zero);
    expect(
      find.descendant(of: find.byType(V3Enter), matching: find.byType(Opacity)),
      findsNothing,
    );
    await t.tap(find.text('ready'));
    await t.pump();
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
