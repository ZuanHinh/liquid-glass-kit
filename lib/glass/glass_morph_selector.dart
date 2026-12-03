import 'package:flutter/material.dart';

import 'glass_surface.dart';

typedef GlassItemBuilder = Widget Function(
  BuildContext context,
  int index,
  double selectedness,
);

/// Bộ chọn có "giọt kính" trượt giữa các mục và giãn ra khi di chuyển
/// (hiệu ứng morph). Dùng làm nền cho GlassTabBar và GlassSegmentedControl.
class GlassMorphSelector extends StatefulWidget {
  const GlassMorphSelector({
    super.key,
    required this.count,
    required this.index,
    required this.onChanged,
    required this.itemBuilder,
    this.inset = const EdgeInsets.all(6),
    this.indicatorRadius = 28,
    this.indicatorTintOpacity = 0.26,
  });

  final int count;
  final int index;
  final ValueChanged<int> onChanged;
  final GlassItemBuilder itemBuilder;
  final EdgeInsets inset;
  final double indicatorRadius;
  final double indicatorTintOpacity;

  @override
  State<GlassMorphSelector> createState() => _GlassMorphSelectorState();
}

class _GlassMorphSelectorState extends State<GlassMorphSelector>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  // Cạnh trái/phải của giọt kính, tính theo đơn vị "mục".
  late double _fromL = widget.index.toDouble();
  late double _fromR = widget.index + 1.0;
  late int _to = widget.index;
  bool _movingRight = true;
  bool _pressed = false;

  double get _t => _c.value;

  double get _curL {
    final fast = Curves.easeOutQuart.transform(_t);
    final slow = Curves.easeInOutCubic.transform(_t);
    final k = _movingRight ? slow : fast;
    return _fromL + (_to - _fromL) * k;
  }

  double get _curR {
    final fast = Curves.easeOutQuart.transform(_t);
    final slow = Curves.easeInOutCubic.transform(_t);
    final k = _movingRight ? fast : slow;
    return _fromR + (_to + 1.0 - _fromR) * k;
  }

  void _moveTo(int i) {
    if (i == _to) return;
    final l = _curL;
    final r = _curR;
    _movingRight = i > _to;
    _fromL = l;
    _fromR = r;
    _to = i;
    _c.forward(from: 0);
  }

  @override
  void didUpdateWidget(GlassMorphSelector old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) _moveTo(widget.index);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  int _indexAt(double dx, double innerW) {
    final itemW = innerW / widget.count;
    return ((dx - widget.inset.left) / itemW)
        .floor()
        .clamp(0, widget.count - 1)
        .toInt();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final innerW = width - widget.inset.horizontal;
        final itemW = innerW / widget.count;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (d) {
            setState(() => _pressed = false);
            widget.onChanged(_indexAt(d.localPosition.dx, innerW));
          },
          onHorizontalDragStart: (_) => setState(() => _pressed = true),
          onHorizontalDragUpdate: (d) =>
              widget.onChanged(_indexAt(d.localPosition.dx, innerW)),
          onHorizontalDragEnd: (_) => setState(() => _pressed = false),
          onHorizontalDragCancel: () => setState(() => _pressed = false),
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final l = _curL;
              final r = _curR;
              final center = (l + r) / 2 - 0.5;
              final stretch = (r - l - 1.0).clamp(0.0, 2.0).toDouble();

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: widget.inset.left + l * itemW,
                    width: (r - l) * itemW,
                    top: widget.inset.top - (_pressed ? 3 : 0),
                    bottom: widget.inset.bottom - (_pressed ? 3 : 0),
                    child: GlassSurface(
                      borderRadius:
                          BorderRadius.circular(widget.indicatorRadius),
                      blur: 4,
                      elevation: 0.3 + stretch * 0.15,
                      tintOpacity: widget.indicatorTintOpacity +
                          (_pressed ? 0.1 : 0.0),
                    ),
                  ),
                  Padding(
                    padding: widget.inset,
                    child: Row(
                      children: [
                        for (var i = 0; i < widget.count; i++)
                          Expanded(
                            child: widget.itemBuilder(
                              context,
                              i,
                              (1 - (center - i).abs()).clamp(0.0, 1.0).toDouble(),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
