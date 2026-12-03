import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:flutter/material.dart';

/// Màu sắc dùng chung cho mọi widget kính (tự đổi theo sáng/tối).
class GlassPalette {
  const GlassPalette._(this.dark);

  final bool dark;

  static GlassPalette of(BuildContext context) =>
      GlassPalette._(Theme.of(context).brightness == Brightness.dark);

  static const Color blue = Color(0xFF0A84FF);
  static const Color green = Color(0xFF34C759);
  static const Color red = Color(0xFFFF453A);
  static const Color orange = Color(0xFFFF9F0A);

  Color get label => dark ? const Color(0xFFFFFFFF) : const Color(0xFF111418);
  Color get secondaryLabel =>
      dark ? const Color(0xB3FFFFFF) : const Color(0x99111418);
  Color get separator =>
      dark ? const Color(0x33FFFFFF) : const Color(0x26000000);
  Color get shadow => dark ? const Color(0x73000000) : const Color(0x33203050);
  Color get trackOff =>
      dark ? const Color(0xFFB4B4C8) : const Color(0xFF6E7488);
}

/// Mặt kính: làm mờ nền + phủ màu + viền sáng (rim) + vệt phản chiếu + bóng đổ.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.blur = 22,
    this.tintOpacity,
    this.tintColor,
    this.padding,
    this.width,
    this.height,
    this.elevation = 1.0,
    this.rim = 1.0,
  });

  final Widget? child;
  final BorderRadius borderRadius;

  /// Độ mờ nền (sigma). 0 = không mờ.
  final double blur;

  /// Độ đậm của lớp phủ màu. Null = tự chọn theo sáng/tối.
  final double? tintOpacity;
  final Color? tintColor;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  /// 0 = không đổ bóng, 1 = bóng chuẩn.
  final double elevation;

  /// Cường độ viền sáng 0..1.
  final double rim;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final opacity = tintOpacity ?? (p.dark ? 0.10 : 0.30);
    final color = tintColor ?? Colors.white;

    Widget inner = child ?? const SizedBox.shrink();
    if (padding != null) {
      inner = Padding(padding: padding!, child: inner);
    }

    Widget glass = CustomPaint(
      painter: _GlassPainter(
        radius: borderRadius,
        dark: p.dark,
        tint: color,
        tintOpacity: opacity,
        rim: rim,
      ),
      child: inner,
    );
    if (blur > 0) {
      glass = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: glass,
      );
    }
    glass = ClipRRect(borderRadius: borderRadius, child: glass);

    final stack = Stack(
      clipBehavior: Clip.none,
      children: [
        if (elevation > 0)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ShadowPainter(
                  radius: borderRadius,
                  color: p.shadow,
                  elevation: elevation,
                ),
              ),
            ),
          ),
        glass,
      ],
    );

    if (width != null || height != null) {
      return SizedBox(width: width, height: height, child: stack);
    }
    return stack;
  }
}

class _ShadowPainter extends CustomPainter {
  _ShadowPainter({
    required this.radius,
    required this.color,
    required this.elevation,
  });

  final BorderRadius radius;
  final Color color;
  final double elevation;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = radius.toRRect(Offset.zero & size);
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(-300, -300, size.width + 600, size.height + 600))
      ..addRRect(rrect);
    canvas.save();
    canvas.clipPath(outside);
    canvas.drawRRect(
      rrect.shift(Offset(0, 10 * elevation)),
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * elevation),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShadowPainter old) =>
      old.radius != radius || old.color != color || old.elevation != elevation;
}

class _GlassPainter extends CustomPainter {
  _GlassPainter({
    required this.radius,
    required this.dark,
    required this.tint,
    required this.tintOpacity,
    required this.rim,
  });

  final BorderRadius radius;
  final bool dark;
  final Color tint;
  final double tintOpacity;
  final double rim;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect);

    int a(double v) => (v.clamp(0.0, 1.0) * 255).round();

    // 1. Lớp phủ màu, sáng hơn ở góc trên-trái.
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withAlpha(a(tintOpacity * 1.25)),
            tint.withAlpha(a(tintOpacity * 0.8)),
          ],
        ).createShader(rect),
    );

    canvas.save();
    canvas.clipRRect(rrect);

    // 2. Ánh sáng tụ ở mép trong (cảm giác dày của kính).
    final shortest = size.shortestSide;
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (shortest * 0.22).clamp(4.0, 14.0).toDouble()
        ..color = Colors.white.withAlpha(dark ? 26 : 70)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          (shortest * 0.16).clamp(3.0, 9.0).toDouble(),
        ),
    );

    // 3. Vệt phản chiếu phía trên.
    final sheen = Rect.fromLTWH(0, 0, size.width, size.height * 0.55);
    canvas.drawRect(
      sheen,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withAlpha(dark ? 34 : 70),
            Colors.white.withAlpha(0),
          ],
        ).createShader(sheen),
    );
    canvas.restore();

    // 4. Viền sáng (rim light): sáng ở hai góc chéo, mờ ở giữa.
    canvas.drawRRect(
      rrect.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withAlpha(a((dark ? 0.55 : 0.9) * rim)),
            Colors.white.withAlpha(a(0.10 * rim)),
            Colors.white.withAlpha(a(0.10 * rim)),
            Colors.white.withAlpha(a((dark ? 0.40 : 0.75) * rim)),
          ],
          stops: const [0.0, 0.38, 0.62, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlassPainter old) =>
      old.radius != radius ||
      old.dark != dark ||
      old.tint != tint ||
      old.tintOpacity != tintOpacity ||
      old.rim != rim;
}

/// Hiệu ứng nhấn: thu nhỏ nhẹ + quầng sáng tại điểm chạm (giống "press glow").
class GlassPressable extends StatefulWidget {
  const GlassPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.scaleDown = 0.95,
    this.glow = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius borderRadius;
  final double scaleDown;
  final bool glow;

  @override
  State<GlassPressable> createState() => _GlassPressableState();
}

class _GlassPressableState extends State<GlassPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
    reverseDuration: const Duration(milliseconds: 340),
  );
  Offset _pos = Offset.zero;
  bool _down = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _press(TapDownDetails d) {
    _down = true;
    _pos = d.localPosition;
    _c.forward().whenComplete(() {
      if (mounted && !_down) _c.reverse();
    });
  }

  void _release() {
    _down = false;
    if (!_c.isAnimating) _c.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? _press : null,
      onTapUp: enabled ? (_) => _release() : null,
      onTapCancel: enabled ? _release : null,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = Curves.easeOut.transform(_c.value);
          return Transform.scale(
            scale: lerpDouble(1.0, widget.scaleDown, t)!,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                child!,
                if (widget.glow && t > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ClipRRect(
                        borderRadius: widget.borderRadius,
                        child: CustomPaint(
                          painter: _GlowPainter(_pos, t),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.center, this.t);

  final Offset center;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.longestSide * 0.7 + 30;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withAlpha((120 * t).round()),
            Colors.white.withAlpha(0),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.center != center || old.t != t;
}
