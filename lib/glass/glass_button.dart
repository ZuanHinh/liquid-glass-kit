import 'package:flutter/material.dart';

import 'glass_surface.dart';

enum GlassButtonStyle { glass, tinted }

/// Nút kính dạng viên thuốc, có hiệu ứng nhấn (scale + press glow).
class GlassButton extends StatelessWidget {
  const GlassButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.style = GlassButtonStyle.glass,
    this.color = GlassPalette.blue,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final GlassButtonStyle style;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final tinted = style == GlassButtonStyle.tinted;
    final fg = tinted ? Colors.white : p.label;
    const radius = BorderRadius.all(Radius.circular(26));

    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: GlassPressable(
        onTap: onPressed,
        borderRadius: radius,
        child: GlassSurface(
          borderRadius: radius,
          blur: 14,
          elevation: 0.6,
          tintColor: tinted ? color : null,
          tintOpacity: tinted ? 0.78 : null,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nút tròn chỉ có icon.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 48,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final radius = BorderRadius.circular(size / 2);
    return GlassPressable(
      onTap: onPressed,
      borderRadius: radius,
      scaleDown: 0.9,
      child: GlassSurface(
        borderRadius: radius,
        blur: 14,
        elevation: 0.6,
        width: size,
        height: size,
        child: Center(
          child: Icon(icon, size: size * 0.46, color: color ?? p.label),
        ),
      ),
    );
  }
}
