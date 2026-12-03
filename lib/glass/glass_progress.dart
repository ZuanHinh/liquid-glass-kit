import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Thanh tiến trình kính. [value] = null => chạy không xác định.
class GlassProgressBar extends StatefulWidget {
  const GlassProgressBar({
    super.key,
    this.value,
    this.color = GlassPalette.blue,
    this.height = 14,
  });

  final double? value;
  final Color color;
  final double height;

  @override
  State<GlassProgressBar> createState() => _GlassProgressBarState();
}

class _GlassProgressBarState extends State<GlassProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void initState() {
    super.initState();
    if (widget.value == null) _c.repeat();
  }

  @override
  void didUpdateWidget(GlassProgressBar old) {
    super.didUpdateWidget(old);
    if (widget.value == null && !_c.isAnimating) {
      _c.repeat();
    } else if (widget.value != null && _c.isAnimating) {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final h = widget.height;
    final radius = BorderRadius.circular(h / 2);

    return SizedBox(
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: GlassSurface(
              borderRadius: radius,
              blur: 6,
              elevation: 0,
              tintColor: p.trackOff,
              tintOpacity: 0.26,
            ),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                return ClipRRect(
                  borderRadius: radius,
                  child: widget.value != null
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              end: widget.value!.clamp(0.0, 1.0).toDouble(),
                            ),
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOutCubic,
                            builder: (context, v, _) =>
                                _fill(width: w * v, height: h, radius: radius),
                          ),
                        )
                      : AnimatedBuilder(
                          animation: _c,
                          builder: (context, _) {
                            final seg = w * 0.38;
                            final x = -seg + (w + seg) * _c.value;
                            return Stack(
                              children: [
                                Positioned(
                                  left: x,
                                  top: 0,
                                  child: _fill(
                                    width: seg,
                                    height: h,
                                    radius: radius,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _fill({
    required double width,
    required double height,
    required BorderRadius radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(widget.color, Colors.white, 0.35)!,
            widget.color,
          ],
        ),
        boxShadow: [
          BoxShadow(color: widget.color.withAlpha(110), blurRadius: 10),
        ],
      ),
    );
  }
}
