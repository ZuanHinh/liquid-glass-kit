import 'package:flutter/material.dart';

/// Kính lúp: chạm và kéo trên [child] để phóng to vùng bên dưới ngón tay
/// (giống text loupe của iOS).
class GlassLoupe extends StatefulWidget {
  const GlassLoupe({
    super.key,
    required this.child,
    this.lensSize = const Size(140, 80),
    this.scale = 1.7,
    this.lift = 54,
  });

  final Widget child;
  final Size lensSize;
  final double scale;

  /// Khoảng cách từ ngón tay tới mép dưới của kính lúp.
  final double lift;

  @override
  State<GlassLoupe> createState() => _GlassLoupeState();
}

class _GlassLoupeState extends State<GlassLoupe> {
  Offset? _p;

  void _set(Offset? p) => setState(() => _p = p);

  @override
  Widget build(BuildContext context) {
    final size = widget.lensSize;
    final p = _p;

    return GestureDetector(
      onPanDown: (d) => _set(d.localPosition),
      onPanUpdate: (d) => _set(d.localPosition),
      onPanEnd: (_) => _set(null),
      onPanCancel: () => _set(null),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (p != null)
            Positioned(
              left: p.dx - size.width / 2,
              top: p.dy - size.height - widget.lift,
              child: IgnorePointer(
                child: RawMagnifier(
                  size: size,
                  magnificationScale: widget.scale,
                  focalPointOffset:
                      Offset(0, size.height / 2 + widget.lift),
                  decoration: MagnifierDecoration(
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: Colors.white.withAlpha(210),
                        width: 1.6,
                      ),
                    ),
                    shadows: const [
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
