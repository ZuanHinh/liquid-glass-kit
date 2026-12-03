import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Hiển thị một hộp thoại kính với nền mờ dần và hiệu ứng phóng to nhẹ.
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'Đóng',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 340),
    pageBuilder: (ctx, animation, secondary) =>
        SafeArea(child: Center(child: builder(ctx))),
    transitionBuilder: (ctx, animation, secondary, child) {
      final t = Curves.easeOutCubic.transform(animation.value);
      return Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 7 * t + 0.01, sigmaY: 7 * t + 0.01),
              child: ColoredBox(
                color: Color.fromARGB((80 * t).round(), 0, 0, 0),
              ),
            ),
          ),
          Opacity(
            opacity: t.clamp(0.0, 1.0).toDouble(),
            child: Transform.scale(scale: 0.84 + 0.16 * t, child: child),
          ),
        ],
      );
    },
  );
}

/// Nội dung hộp thoại kính (alert).
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.title,
    this.message,
    this.content,
    required this.actions,
  });

  final String title;
  final String? message;
  final Widget? content;
  final List<GlassDialogAction> actions;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final horizontal = actions.length == 2;

    return Material(
      type: MaterialType.transparency,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 310),
        child: GlassSurface(
          borderRadius: BorderRadius.circular(36),
          blur: 36,
          tintOpacity: p.dark ? 0.18 : 0.52,
          elevation: 1.4,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: p.label,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: p.secondaryLabel,
                          fontSize: 14.5,
                          height: 1.35,
                        ),
                      ),
                    ],
                    if (content != null) ...[
                      const SizedBox(height: 16),
                      content!,
                    ],
                  ],
                ),
              ),
              Container(height: 0.6, color: p.separator),
              if (horizontal)
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(child: actions[0]),
                      Container(width: 0.6, color: p.separator),
                      Expanded(child: actions[1]),
                    ],
                  ),
                )
              else
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) Container(height: 0.6, color: p.separator),
                  actions[i],
                ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Một nút hành động ở đáy hộp thoại.
class GlassDialogAction extends StatelessWidget {
  const GlassDialogAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.isDefault = false,
    this.isDestructive = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isDefault;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final color = isDestructive
        ? GlassPalette.red
        : (isDefault ? GlassPalette.blue : p.label);
    return GlassPressable(
      onTap: onPressed,
      borderRadius: BorderRadius.zero,
      scaleDown: 1.0,
      child: SizedBox(
        height: 52,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: isDefault ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
