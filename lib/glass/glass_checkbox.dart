import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Ô chọn (checkbox) kính.
class GlassCheckbox extends StatelessWidget {
  const GlassCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.color = GlassPalette.blue,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: value ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) {
          return GlassSurface(
            width: 30,
            height: 30,
            borderRadius: BorderRadius.circular(10),
            blur: 6,
            elevation: 0.4,
            tintColor: color,
            tintOpacity: 0.12 + 0.78 * t,
            child: Center(
              child: Opacity(
                opacity: t.clamp(0.0, 1.0).toDouble(),
                child: Transform.scale(
                  scale: 0.5 + 0.5 * t,
                  child: const Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Nút radio kính.
class GlassRadio<T> extends StatelessWidget {
  const GlassRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.color = GlassPalette.blue,
  });

  final T value;
  final T groupValue;
  final ValueChanged<T> onChanged;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(value),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: selected ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) {
          return GlassSurface(
            width: 30,
            height: 30,
            borderRadius: BorderRadius.circular(15),
            blur: 6,
            elevation: 0.4,
            tintColor: color,
            tintOpacity: 0.12 + 0.55 * t,
            child: Center(
              child: Container(
                width: 12 * t,
                height: 12 * t,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
