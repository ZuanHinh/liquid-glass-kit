import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Công tắc kính: khi nhấn/kéo, núm giãn ra và trở nên trong suốt như thấu kính.
class GlassToggle extends StatefulWidget {
  const GlassToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = GlassPalette.green,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color activeColor;

  @override
  State<GlassToggle> createState() => _GlassToggleState();
}

class _GlassToggleState extends State<GlassToggle>
    with TickerProviderStateMixin {
  static const double _trackW = 68;
  static const double _trackH = 40;
  static const double _pad = 3;

  late final AnimationController _pos = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: widget.value ? 1.0 : 0.0,
  );
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    reverseDuration: const Duration(milliseconds: 280),
  );

  @override
  void didUpdateWidget(GlassToggle old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) {
      _pos.animateTo(
        widget.value ? 1.0 : 0.0,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pos.dispose();
    _press.dispose();
    super.dispose();
  }

  void _dragUpdate(DragUpdateDetails d) {
    final travel = _trackW - 2 * _pad - 46;
    _pos.value =
        (_pos.value + d.delta.dx / travel).clamp(0.0, 1.0).toDouble();
  }

  void _dragEnd() {
    _press.reverse();
    final on = _pos.value > 0.5;
    if (on != widget.value) {
      widget.onChanged(on);
    } else {
      _pos.animateTo(on ? 1.0 : 0.0, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return Semantics(
      toggled: widget.value,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press.forward(),
        onTapUp: (_) => _press.reverse(),
        onTapCancel: () => _press.reverse(),
        onTap: () => widget.onChanged(!widget.value),
        onHorizontalDragStart: (_) => _press.forward(),
        onHorizontalDragUpdate: _dragUpdate,
        onHorizontalDragEnd: (_) => _dragEnd(),
        onHorizontalDragCancel: _dragEnd,
        child: AnimatedBuilder(
          animation: Listenable.merge([_pos, _press]),
          builder: (context, _) {
            final pos = _pos.value;
            final press = Curves.easeOut.transform(_press.value);
            final thumbW = lerpDouble(46, 60, press)!;
            final thumbH = lerpDouble(34, 38, press)!;
            final left = _pad + (_trackW - 2 * _pad - thumbW) * pos;
            final top = (_trackH - thumbH) / 2;
            final trackColor =
                Color.lerp(p.trackOff, widget.activeColor, pos)!;
            const thumbRadius = BorderRadius.all(Radius.circular(24));

            return SizedBox(
              width: _trackW,
              height: _trackH,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: GlassSurface(
                      borderRadius: BorderRadius.circular(_trackH / 2),
                      blur: 8,
                      elevation: 0,
                      tintColor: trackColor,
                      tintOpacity: lerpDouble(0.30, 0.85, pos),
                    ),
                  ),
                  Positioned(
                    left: left,
                    top: top,
                    width: thumbW,
                    height: thumbH,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const GlassSurface(
                          borderRadius: thumbRadius,
                          blur: 2,
                          elevation: 0.35,
                          tintOpacity: 0.12,
                        ),
                        Opacity(
                          opacity: 1 - press,
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: thumbRadius,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
