import 'package:flutter/material.dart';
import '../motion.dart';

/// Keeps hit testing and callbacks independent of the visual release delay.
class GlassPress extends StatefulWidget {
  const GlassPress({
    super.key,
    required this.child,
    required this.radius,
    this.onTap,
    this.onLongPress,
    this.onDown,
    this.onChanged,
  });

  final Widget child;
  final double radius;
  final VoidCallback? onTap, onLongPress, onDown;
  final ValueChanged<bool>? onChanged;

  @override
  State<GlassPress> createState() => _GlassPressState();
}

class _GlassPressState extends State<GlassPress>
    with SingleTickerProviderStateMixin {
  late final _press = AnimationController(vsync: this, duration: Motion.fast);
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = Motion.reduce(context);
    if (_reduced) {
      _press.reset();
    }
  }

  void _down(TapDownDetails _) {
    widget.onDown?.call();
    widget.onChanged?.call(true);
    if (!_reduced) _press.forward();
  }

  void _release() async {
    widget.onChanged?.call(false);
    if (_reduced) return;
    // A quick tap can resolve down and up in the same frame. Finish the
    // attack first so the full glow is visible for the entire hold.
    // Starting another interaction or disposing cancels this ticker future.
    if (!_press.isCompleted) await _press.forward();
    if (!mounted || _reduced) return;
    final release = Motion.pressHold + Motion.fast;
    _press.animateBack(
      0,
      duration: release,
      curve: Interval(
        Motion.pressHold.inMilliseconds / release.inMilliseconds,
        1,
      ),
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? _down : null,
      onTapUp: enabled ? (_) => _release() : null,
      onTapCancel: enabled
          ? () {
              widget.onChanged?.call(false);
              _press.reverse();
            }
          : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _press,
        child: widget.child,
        builder: (_, child) {
          final t = Motion.easeOut.transform(_press.value);
          return Transform.scale(
            scale: 1 - (1 - Motion.pressScale) * t,
            transformHitTests: false,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                color: Colors.white.withValues(alpha: 0.18 * t),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.40 * t),
                ),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
