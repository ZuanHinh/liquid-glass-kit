import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Thanh tiêu đề nổi bằng kính.
class GlassAppBar extends StatelessWidget {
  const GlassAppBar({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return GlassSurface(
      height: 60,
      borderRadius: BorderRadius.circular(30),
      blur: 26,
      tintOpacity: p.dark ? 0.12 : 0.34,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          SizedBox(width: 48, child: leading),
          Expanded(
            child: Center(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: p.label,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          SizedBox(width: 48, child: trailing),
        ],
      ),
    );
  }
}
