import 'package:flutter/material.dart';
import '../../motion.dart';

Widget _rise(Animation<double> animation, Widget child) => AnimatedBuilder(
  animation: animation,
  child: child,
  builder: (_, child) {
    final t = Motion.ease.transform(animation.value);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, Motion.pageRise * (1 - t)),
        child: child,
      ),
    );
  },
);

PageRouteBuilder<T> v3Route<T>(BuildContext context, Widget page) {
  final duration = Motion.of(context, Motion.medium);
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, _, child) =>
        Motion.reduce(context) ? child : _rise(animation, child),
  );
}

Future<T?> showV3Sheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required Color backgroundColor,
  required Color barrierColor,
  bool isScrollControlled = false,
}) => Navigator.of(context).push(
  V3SheetRoute<T>(
    context: context,
    builder: builder,
    backgroundColor: backgroundColor,
    modalBarrierColor: barrierColor,
    isScrollControlled: isScrollControlled,
    barrierLabel: MaterialLocalizations.of(context).scrimLabel,
    barrierOnTapHint: MaterialLocalizations.of(
      context,
    ).scrimOnTapHint(MaterialLocalizations.of(context).bottomSheetLabel),
    capturedThemes: InheritedTheme.capture(
      from: context,
      to: Navigator.of(context).context,
    ),
  ),
);

// Keep Material's barrier, drag controller and sheet constraints. The default
// modal layout translates by the full sheet height, even for a short fade.
class V3SheetRoute<T> extends ModalBottomSheetRoute<T> {
  V3SheetRoute({
    required BuildContext context,
    required super.builder,
    required super.isScrollControlled,
    required super.backgroundColor,
    required super.modalBarrierColor,
    required super.barrierLabel,
    super.barrierOnTapHint,
    required super.capturedThemes,
  }) : super(
         sheetAnimationStyle: AnimationStyle(
           duration: Motion.of(context, Motion.medium),
           reverseDuration: Motion.of(context, Motion.medium),
         ),
       );

  bool _dragging = false;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final theme = Theme.of(context);
    final sheetTheme = theme.bottomSheetTheme;
    final sheet = BottomSheet(
      elevation: sheetTheme.modalElevation ?? sheetTheme.elevation,
      showDragHandle: sheetTheme.showDragHandle,
      animationController: controller,
      backgroundColor: backgroundColor,
      onDragStart: (_) => _dragging = true,
      onDragEnd: (_, {isClosing = false}) {
        if (isClosing != true) {
          void settled(AnimationStatus status) {
            if (status == AnimationStatus.completed ||
                status == AnimationStatus.dismissed) {
              _dragging = false;
              animation.removeStatusListener(settled);
            }
          }

          animation.addStatusListener(settled);
          settled(animation.status);
        }
      },
      onClosing: () {
        if (isCurrent) navigator!.pop();
      },
      builder: builder,
    );
    final content = DisplayFeatureSubScreen(
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth,
              maxHeight:
                  constraints.maxHeight *
                  (isScrollControlled
                      ? 1
                      : scrollControlDisabledMaxHeightRatio),
            ),
            child: AnimatedBuilder(
              animation: animation,
              child: sheet,
              builder: (context, child) {
                final t = _dragging || Motion.reduce(context)
                    ? 1.0
                    : Motion.ease.transform(animation.value);
                return FractionalTranslation(
                  translation: Offset(0, _dragging ? 1 - animation.value : 0),
                  child: Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, Motion.pageRise * (1 - t)),
                      child: child,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    final page = MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: content,
    );
    final scoped = Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: switch (theme.platform) {
        TargetPlatform.iOS || TargetPlatform.macOS => '',
        _ => MaterialLocalizations.of(context).dialogLabel,
      },
      child: ClipRect(child: page),
    );
    return capturedThemes?.wrap(scoped) ?? scoped;
  }
}
