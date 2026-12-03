import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Nền động nhiều màu + hoạ tiết để thấy rõ hiệu ứng làm mờ/khúc xạ của kính.
class GlassBackdrop extends StatefulWidget {
  const GlassBackdrop({super.key});

  @override
  State<GlassBackdrop> createState() => _GlassBackdropState();
}

class _GlassBackdropState extends State<GlassBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _BackdropPainter(_c.value, dark),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _Blob {
  const _Blob(this.color, this.x, this.y, this.r, this.phase);

  final Color color;
  final double x;
  final double y;
  final double r;
  final double phase;
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.t, this.dark);

  final double t;
  final bool dark;

  static const _blobs = <_Blob>[
    _Blob(Color(0xFFFF4D8D), 0.20, 0.18, 0.46, 0.0),
    _Blob(Color(0xFF3D7BFF), 0.82, 0.30, 0.52, 1.7),
    _Blob(Color(0xFF22D3A6), 0.30, 0.62, 0.50, 3.1),
    _Blob(Color(0xFFFFB020), 0.85, 0.80, 0.44, 4.4),
    _Blob(Color(0xFF9B5CFF), 0.12, 0.92, 0.42, 5.6),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF080B1A), Color(0xFF170F33)]
              : const [Color(0xFFEAF2FF), Color(0xFFFFEEF5)],
        ).createShader(rect),
    );

    final a = t * math.pi * 2;
    for (final b in _blobs) {
      final cx = size.width * (b.x + 0.10 * math.sin(a + b.phase));
      final cy = size.height * (b.y + 0.07 * math.cos(a * 1.0 + b.phase * 1.3));
      final radius = size.shortestSide * b.r;
      canvas.drawCircle(
        Offset(cx, cy),
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              b.color.withAlpha(dark ? 190 : 170),
              b.color.withAlpha(0),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(cx, cy), radius: radius),
          ),
      );
    }

    // Hoạ tiết chéo + chấm: giúp thấy rõ lớp kính đang làm mờ/phóng đại.
    final line = Paint()
      ..strokeWidth = 2
      ..color = (dark ? Colors.white : Colors.black).withAlpha(dark ? 22 : 18);
    const gap = 46.0;
    final shift = t * gap * 2 % gap;
    for (double x = -size.height + shift; x < size.width; x += gap) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        line,
      );
    }
    final dot = Paint()
      ..color = (dark ? Colors.white : Colors.black).withAlpha(dark ? 40 : 30);
    for (double y = 24; y < size.height; y += 72) {
      for (double x = 24; x < size.width; x += 72) {
        canvas.drawCircle(Offset(x, y), 3, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.t != t || old.dark != dark;
}
