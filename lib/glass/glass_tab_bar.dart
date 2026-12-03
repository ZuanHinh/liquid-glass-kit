import 'package:flutter/material.dart';

import 'glass_morph_selector.dart';
import 'glass_surface.dart';

class GlassTabItem {
  const GlassTabItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Thanh tab nổi ở dưới màn hình, có giọt kính trượt giữa các tab.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.items,
    required this.index,
    required this.onChanged,
    this.accent = GlassPalette.blue,
  });

  final List<GlassTabItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return GlassSurface(
      height: 70,
      borderRadius: BorderRadius.circular(35),
      blur: 26,
      tintOpacity: p.dark ? 0.12 : 0.34,
      child: GlassMorphSelector(
        count: items.length,
        index: index,
        onChanged: onChanged,
        inset: const EdgeInsets.all(6),
        indicatorRadius: 29,
        itemBuilder: (context, i, selectedness) {
          final color = Color.lerp(p.secondaryLabel, accent, selectedness)!;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(items[i].icon, size: 24, color: color),
              const SizedBox(height: 3),
              Text(
                items[i].label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Bộ chọn phân đoạn (segmented control) kính.
class GlassSegmentedControl extends StatelessWidget {
  const GlassSegmentedControl({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return GlassSurface(
      height: 46,
      borderRadius: BorderRadius.circular(23),
      blur: 16,
      elevation: 0.5,
      child: GlassMorphSelector(
        count: labels.length,
        index: index,
        onChanged: onChanged,
        inset: const EdgeInsets.all(4),
        indicatorRadius: 19,
        indicatorTintOpacity: 0.3,
        itemBuilder: (context, i, selectedness) {
          return Center(
            child: Text(
              labels[i],
              maxLines: 1,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.lerp(
                  FontWeight.w500,
                  FontWeight.w700,
                  selectedness,
                ),
                color: Color.lerp(p.secondaryLabel, p.label, selectedness),
              ),
            ),
          );
        },
      ),
    );
  }
}
