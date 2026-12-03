import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Thông báo nhỏ (toast) kính trượt từ trên xuống.
void showGlassToast(
  BuildContext context, {
  required String message,
  IconData? icon,
  Duration duration = const Duration(milliseconds: 2200),
}) {
  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _GlassToast(
      message: message,
      icon: icon,
      duration: duration,
      onDone: () => entry.remove(),
    ),
  );
  overlay.insert(entry);
}

class _GlassToast extends StatefulWidget {
  const _GlassToast({
    required this.message,
    required this.icon,
    required this.duration,
    required this.onDone,
  });

  final String message;
  final IconData? icon;
  final Duration duration;
  final VoidCallback onDone;

  @override
  State<_GlassToast> createState() => _GlassToastState();
}

class _GlassToastState extends State<_GlassToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await _c.forward();
    await Future<void>.delayed(widget.duration);
    if (!mounted) return;
    await _c.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final top = MediaQuery.of(context).padding.top + 76;
    return Positioned(
      top: top,
      left: 24,
      right: 24,
      child: IgnorePointer(
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) {
              final t = Curves.easeOutBack.transform(_c.value);
              return Opacity(
                opacity: Curves.easeOut.transform(_c.value).clamp(0.0, 1.0).toDouble(),
                child: Transform.translate(
                  offset: Offset(0, -30 * (1 - t)),
                  child: Transform.scale(scale: 0.85 + 0.15 * t, child: child),
                ),
              );
            },
            child: Material(
              type: MaterialType.transparency,
              child: GlassSurface(
                borderRadius: BorderRadius.circular(30),
                blur: 26,
                tintOpacity: p.dark ? 0.2 : 0.5,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 20, color: GlassPalette.green),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Text(
                        widget.message,
                        style: TextStyle(
                          color: p.label,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
