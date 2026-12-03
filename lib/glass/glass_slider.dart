import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Thanh trượt kính: núm phình to thành thấu kính khi đang kéo.
class GlassSlider extends StatefulWidget {
  const GlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.activeColor = GlassPalette.blue,
  });

  final double value;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;
  final Color activeColor;

  @override
  State<GlassSlider> createState() => _GlassSliderState();
}

class _GlassSliderState extends State<GlassSlider>
    with SingleTickerProviderStateMixin {
  static const double _pad = 24;
  static const double _height = 52;

  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
    reverseDuration: const Duration(milliseconds: 300),
  );

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  double _valueAt(double dx, double width) {
    final double t =
        ((dx - _pad) / (width - 2 * _pad)).clamp(0.0, 1.0).toDouble();
    double v = widget.min + (widget.max - widget.min) * t;
    final d = widget.divisions;
    if (d != null && d > 0) {
      final step = (widget.max - widget.min) / d;
      v = widget.min + (((v - widget.min) / step).round() * step);
    }
    return v.clamp(widget.min, widget.max).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final span = widget.max - widget.min;
        final double t = span == 0
            ? 0.0
            : ((widget.value - widget.min) / span).clamp(0.0, 1.0).toDouble();
        final cx = _pad + t * (width - 2 * _pad);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) {
            _press.forward();
            widget.onChanged(_valueAt(d.localPosition.dx, width));
          },
          onHorizontalDragUpdate: (d) =>
              widget.onChanged(_valueAt(d.localPosition.dx, width)),
          onHorizontalDragEnd: (_) {
            _press.reverse();
            widget.onChangeEnd?.call(widget.value);
          },
          onHorizontalDragCancel: () => _press.reverse(),
          onTapDown: (d) {
            _press.forward();
            widget.onChanged(_valueAt(d.localPosition.dx, width));
          },
          onTapUp: (_) {
            _press.reverse();
            widget.onChangeEnd?.call(widget.value);
          },
          onTapCancel: () => _press.reverse(),
          child: AnimatedBuilder(
            animation: _press,
            builder: (context, _) {
              final press = Curves.easeOut.transform(_press.value);
              final thumbW = lerpDouble(44, 64, press)!;
              final thumbH = lerpDouble(30, 42, press)!;
              const trackH = 12.0;

              return SizedBox(
                height: _height,
                width: width,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Rãnh kính
                    Positioned(
                      left: 0,
                      right: 0,
                      top: (_height - trackH) / 2,
                      height: trackH,
                      child: GlassSurface(
                        borderRadius: BorderRadius.circular(trackH / 2),
                        blur: 6,
                        elevation: 0,
                        tintColor: p.trackOff,
                        tintOpacity: 0.28,
                      ),
                    ),
                    // Phần đã chọn
                    Positioned(
                      left: 0,
                      width: cx.clamp(0.0, width).toDouble(),
                      top: (_height - trackH) / 2,
                      height: trackH,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(trackH / 2),
                          gradient: LinearGradient(
                            colors: [
                              widget.activeColor.withAlpha(200),
                              widget.activeColor,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: widget.activeColor.withAlpha(90),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Núm thấu kính
                    Positioned(
                      left: cx - thumbW / 2,
                      top: (_height - thumbH) / 2,
                      width: thumbW,
                      height: thumbH,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          GlassSurface(
                            borderRadius: BorderRadius.circular(thumbH / 2),
                            blur: 2,
                            elevation: 0.45,
                            tintOpacity: 0.14,
                          ),
                          Opacity(
                            opacity: 1 - press,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(thumbH / 2),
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
        );
      },
    );
  }
}
