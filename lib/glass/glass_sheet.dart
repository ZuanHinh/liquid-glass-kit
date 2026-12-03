import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Bottom sheet kính.
Future<T?> showGlassSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black38,
    isScrollControlled: true,
    builder: (ctx) {
      final p = GlassPalette.of(ctx);
      return Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: Material(
          type: MaterialType.transparency,
          child: GlassSurface(
            borderRadius: BorderRadius.circular(38),
            blur: 34,
            tintOpacity: p.dark ? 0.16 : 0.5,
            elevation: 1.4,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 38,
                    height: 5,
                    decoration: BoxDecoration(
                      color: p.secondaryLabel.withAlpha(110),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 6),
                  builder(ctx),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Ngăn kéo (drawer) kính trượt từ cạnh trái.
Future<T?> showGlassDrawer<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double width = 300,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Đóng',
    barrierColor: Colors.black38,
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, animation, secondary) {
      final p = GlassPalette.of(ctx);
      return SafeArea(
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Material(
              type: MaterialType.transparency,
              child: GlassSurface(
                width: width,
                height: double.infinity,
                borderRadius: BorderRadius.circular(38),
                blur: 34,
                tintOpacity: p.dark ? 0.16 : 0.5,
                elevation: 1.4,
                child: builder(ctx),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (ctx, animation, secondary, child) {
      final t = Curves.easeOutCubic.transform(animation.value);
      return Transform.translate(
        offset: Offset(-(width + 30) * (1 - t), 0),
        child: child,
      );
    },
  );
}
