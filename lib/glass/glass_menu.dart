import 'package:flutter/material.dart';

import 'glass_surface.dart';

class GlassMenuItem {
  const GlassMenuItem({
    required this.label,
    this.icon,
    this.onTap,
    this.destructive = false,
  }) : isDivider = false;

  const GlassMenuItem.divider()
      : label = '',
        icon = null,
        onTap = null,
        destructive = false,
        isDivider = true;

  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool destructive;
  final bool isDivider;
}

/// Lấy hình chữ nhật (toạ độ màn hình) của widget có [context].
Rect globalRectOf(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Menu ngữ cảnh kính, bung ra từ [anchor].
Future<void> showGlassMenu(
  BuildContext context, {
  required Rect anchor,
  required List<GlassMenuItem> items,
}) {
  const menuW = 240.0;
  var menuH = 12.0;
  for (final it in items) {
    menuH += it.isDivider ? 9 : 48;
  }

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Đóng',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (ctx, animation, secondary) {
      final size = MediaQuery.of(ctx).size;
      final left = (anchor.right - menuW).clamp(12.0, size.width - menuW - 12);
      var top = anchor.bottom + 10;
      var below = true;
      if (top + menuH > size.height - 12) {
        top = anchor.top - 10 - menuH;
        below = false;
      }
      final ax = (((anchor.center.dx - left) / menuW) * 2 - 1)
          .clamp(-1.0, 1.0)
          .toDouble();
      final alignment = Alignment(ax, below ? -1.0 : 1.0);

      return Stack(
        children: [
          Positioned(
            left: left.toDouble(),
            top: top,
            width: menuW,
            child: AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                final t = Curves.easeOutBack.transform(animation.value);
                final o = Curves.easeOut.transform(animation.value);
                return Opacity(
                  opacity: o.clamp(0.0, 1.0).toDouble(),
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * t,
                    alignment: alignment,
                    child: child,
                  ),
                );
              },
              child: _MenuPanel(items: items),
            ),
          ),
        ],
      );
    },
  );
}

class _MenuPanel extends StatelessWidget {
  const _MenuPanel({required this.items});

  final List<GlassMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return Material(
      type: MaterialType.transparency,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(28),
        blur: 32,
        tintOpacity: p.dark ? 0.18 : 0.52,
        elevation: 1.3,
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final it in items)
              if (it.isDivider)
                Container(
                  height: 0.6,
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  color: p.separator,
                )
              else
                GlassPressable(
                  scaleDown: 1.0,
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.of(context).pop();
                    it.onTap?.call();
                  },
                  child: SizedBox(
                    height: 48,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              it.label,
                              style: TextStyle(
                                fontSize: 16,
                                color: it.destructive
                                    ? GlassPalette.red
                                    : p.label,
                              ),
                            ),
                          ),
                          if (it.icon != null)
                            Icon(
                              it.icon,
                              size: 20,
                              color: it.destructive
                                  ? GlassPalette.red
                                  : p.label,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
