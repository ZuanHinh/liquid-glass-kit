import 'package:flutter/material.dart';

import 'glass_surface.dart';

/// Ô nhập liệu kính, có vòng sáng khi được focus.
class GlassTextField extends StatefulWidget {
  const GlassTextField({
    super.key,
    this.controller,
    this.hintText,
    this.icon,
    this.onChanged,
    this.obscureText = false,
    this.autofocus = false,
  });

  final TextEditingController? controller;
  final String? hintText;
  final IconData? icon;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final bool autofocus;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    final focused = _focus.hasFocus;
    final radius = BorderRadius.circular(26);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: focused
            ? [
                BoxShadow(
                  color: GlassPalette.blue.withAlpha(110),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ]
            : const [],
      ),
      child: GlassSurface(
        borderRadius: radius,
        blur: 16,
        elevation: focused ? 0 : 0.5,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        height: 52,
        child: Row(
          children: [
            if (widget.icon != null) ...[
              Icon(widget.icon, size: 20, color: p.secondaryLabel),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: widget.autofocus,
                obscureText: widget.obscureText,
                onChanged: widget.onChanged,
                cursorColor: GlassPalette.blue,
                style: TextStyle(color: p.label, fontSize: 16),
                decoration: InputDecoration.collapsed(
                  hintText: widget.hintText,
                  hintStyle: TextStyle(color: p.secondaryLabel, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
