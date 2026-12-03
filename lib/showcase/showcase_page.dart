import 'package:flutter/material.dart';

import '../glass/glass.dart';
import 'backdrop.dart';

class ShowcasePage extends StatefulWidget {
  const ShowcasePage({
    super.key,
    required this.dark,
    required this.onThemeChanged,
  });

  final bool dark;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}

class _ShowcasePageState extends State<ShowcasePage> {
  int _tab = 0;

  // Controls
  bool _wifi = true;
  bool _bluetooth = false;
  bool _airplane = false;
  bool _checkA = true;
  bool _checkB = false;
  int _radio = 1;
  double _brightness = 0.6;
  double _volume = 40;
  int _segment = 0;
  final TextEditingController _search = TextEditingController();

  static const _tabs = [
    GlassTabItem(icon: Icons.tune_rounded, label: 'Điều khiển'),
    GlassTabItem(icon: Icons.layers_rounded, label: 'Lớp phủ'),
    GlassTabItem(icon: Icons.zoom_in_rounded, label: 'Kính lúp'),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).padding;
    final p = GlassPalette.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: GlassBackdrop()),
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              child: ListView(
                key: ValueKey<int>(_tab),
                padding: EdgeInsets.fromLTRB(
                  18,
                  pad.top + 84,
                  18,
                  pad.bottom + 110,
                ),
                children: switch (_tab) {
                  0 => _controlsPage(p),
                  1 => _overlaysPage(p),
                  _ => _loupePage(p),
                },
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            top: pad.top + 10,
            child: GlassAppBar(
              title: 'Liquid Glass Kit',
              leading: GlassIconButton(
                icon: Icons.menu_rounded,
                size: 44,
                onPressed: _openDrawer,
              ),
              trailing: GlassIconButton(
                icon: widget.dark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                size: 44,
                onPressed: () => widget.onThemeChanged(!widget.dark),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: pad.bottom + 14,
            child: GlassTabBar(
              items: _tabs,
              index: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Trang 1
  List<Widget> _controlsPage(GlassPalette p) {
    return [
      _Section(
        title: 'Nút bấm',
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GlassButton(label: 'Kính', onPressed: () {}),
            GlassButton(
              label: 'Tô màu',
              icon: Icons.bolt_rounded,
              style: GlassButtonStyle.tinted,
              onPressed: () {},
            ),
            GlassButton(
              label: 'Xoá',
              style: GlassButtonStyle.tinted,
              color: GlassPalette.red,
              onPressed: () {},
            ),
            const GlassButton(label: 'Vô hiệu'),
            GlassIconButton(icon: Icons.favorite_rounded, onPressed: () {}),
            GlassIconButton(icon: Icons.share_rounded, onPressed: () {}),
            GlassIconButton(icon: Icons.add_rounded, onPressed: () {}),
          ],
        ),
      ),
      _Section(
        title: 'Công tắc (Toggle)',
        child: Column(
          children: [
            _SwitchRow(
              label: 'Wi-Fi',
              value: _wifi,
              onChanged: (v) => setState(() => _wifi = v),
            ),
            _SwitchRow(
              label: 'Bluetooth',
              value: _bluetooth,
              color: GlassPalette.blue,
              onChanged: (v) => setState(() => _bluetooth = v),
            ),
            _SwitchRow(
              label: 'Chế độ máy bay',
              value: _airplane,
              color: GlassPalette.orange,
              onChanged: (v) => setState(() => _airplane = v),
            ),
            _SwitchRow(
              label: 'Giao diện tối',
              value: widget.dark,
              color: const Color(0xFF8E5CFF),
              onChanged: widget.onThemeChanged,
            ),
          ],
        ),
      ),
      _Section(
        title: 'Ô chọn & Radio',
        child: Column(
          children: [
            _LabelRow(
              label: 'Nhận thông báo',
              trailing: GlassCheckbox(
                value: _checkA,
                onChanged: (v) => setState(() => _checkA = v),
              ),
            ),
            _LabelRow(
              label: 'Đồng bộ nền',
              trailing: GlassCheckbox(
                value: _checkB,
                color: GlassPalette.green,
                onChanged: (v) => setState(() => _checkB = v),
              ),
            ),
            const SizedBox(height: 6),
            for (var i = 0; i < 3; i++)
              _LabelRow(
                label: ['Nhỏ', 'Vừa', 'Lớn'][i],
                trailing: GlassRadio<int>(
                  value: i,
                  groupValue: _radio,
                  onChanged: (v) => setState(() => _radio = v),
                ),
              ),
          ],
        ),
      ),
      _Section(
        title: 'Thanh trượt (Slider)',
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.brightness_low_rounded, color: p.secondaryLabel),
                Expanded(
                  child: GlassSlider(
                    value: _brightness,
                    onChanged: (v) => setState(() => _brightness = v),
                  ),
                ),
                Icon(Icons.brightness_high_rounded, color: p.secondaryLabel),
              ],
            ),
            Row(
              children: [
                Icon(Icons.volume_mute_rounded, color: p.secondaryLabel),
                Expanded(
                  child: GlassSlider(
                    value: _volume,
                    min: 0,
                    max: 100,
                    divisions: 10,
                    activeColor: GlassPalette.green,
                    onChanged: (v) => setState(() => _volume = v),
                  ),
                ),
                Icon(Icons.volume_up_rounded, color: p.secondaryLabel),
              ],
            ),
            Text(
              'Âm lượng: ${_volume.round()}%',
              style: TextStyle(color: p.secondaryLabel, fontSize: 13),
            ),
          ],
        ),
      ),
      _Section(
        title: 'Tiến trình',
        child: Column(
          children: [
            GlassProgressBar(value: _volume / 100),
            const SizedBox(height: 16),
            const GlassProgressBar(color: GlassPalette.orange),
          ],
        ),
      ),
      _Section(
        title: 'Bộ chọn phân đoạn & Ô nhập',
        child: Column(
          children: [
            GlassSegmentedControl(
              labels: const ['Ngày', 'Tuần', 'Tháng', 'Năm'],
              index: _segment,
              onChanged: (i) => setState(() => _segment = i),
            ),
            const SizedBox(height: 14),
            GlassTextField(
              controller: _search,
              hintText: 'Tìm kiếm…',
              icon: Icons.search_rounded,
            ),
          ],
        ),
      ),
    ];
  }

  // ---------------------------------------------------------------- Trang 2
  List<Widget> _overlaysPage(GlassPalette p) {
    return [
      _Section(
        title: 'Hộp thoại (Dialog)',
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            GlassButton(label: 'Thông báo', onPressed: _alertDialog),
            GlassButton(label: 'Xác nhận', onPressed: _confirmDialog),
            GlassButton(label: 'Nhập liệu', onPressed: _inputDialog),
            GlassButton(
              label: 'Nguy hiểm',
              style: GlassButtonStyle.tinted,
              color: GlassPalette.red,
              onPressed: _destructiveDialog,
            ),
          ],
        ),
      ),
      _Section(
        title: 'Sheet, Drawer, Toast',
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            GlassButton(
              label: 'Bottom sheet',
              icon: Icons.vertical_align_top_rounded,
              onPressed: _openSheet,
            ),
            GlassButton(
              label: 'Drawer',
              icon: Icons.menu_open_rounded,
              onPressed: _openDrawer,
            ),
            GlassButton(
              label: 'Toast',
              icon: Icons.notifications_rounded,
              onPressed: () => showGlassToast(
                context,
                message: 'Đã lưu thay đổi',
                icon: Icons.check_circle_rounded,
              ),
            ),
          ],
        ),
      ),
      _Section(
        title: 'Menu ngữ cảnh',
        child: Row(
          children: [
            Builder(
              builder: (ctx) => GlassButton(
                label: 'Mở menu',
                icon: Icons.more_horiz_rounded,
                onPressed: () => _openMenu(ctx),
              ),
            ),
            const Spacer(),
            Builder(
              builder: (ctx) => GlassIconButton(
                icon: Icons.more_vert_rounded,
                onPressed: () => _openMenu(ctx),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  // ---------------------------------------------------------------- Trang 3
  List<Widget> _loupePage(GlassPalette p) {
    return [
      _Section(
        title: 'Kính lúp (Loupe)',
        child: Text(
          'Chạm và kéo trên vùng bên dưới. Kính lúp sẽ phóng to nội dung '
          'dưới ngón tay, giống kính lúp chọn văn bản trên iOS.',
          style: TextStyle(color: p.secondaryLabel, fontSize: 14, height: 1.4),
        ),
      ),
      GlassLoupe(
        child: GlassSurface(
          borderRadius: BorderRadius.circular(30),
          blur: 8,
          tintOpacity: p.dark ? 0.08 : 0.2,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Liquid Glass',
                style: TextStyle(
                  color: p.label,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Chữ nhỏ để thử phóng to: Kính cong đón ánh sáng, làm mờ '
                'phần nền phía sau và đẩy các sắc màu lại gần mép như một '
                'giọt chất lỏng trong suốt.',
                style: TextStyle(color: p.label, fontSize: 14, height: 1.45),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  for (final c in const [
                    Color(0xFFFF4D8D),
                    Color(0xFFFFB020),
                    Color(0xFF22D3A6),
                    Color(0xFF3D7BFF),
                    Color(0xFF9B5CFF),
                  ])
                    Expanded(
                      child: Container(
                        height: 46,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: c,
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                '0123456789  ABCDEFGHIJKLMNOP  abcdefghijklmnop',
                style: TextStyle(
                  color: p.secondaryLabel,
                  fontSize: 11,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  // ---------------------------------------------------------------- Hành động
  Future<void> _alertDialog() {
    return showGlassDialog<void>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: 'Xin chào!',
        message: 'Đây là hộp thoại kính với nền mờ, viền sáng và hiệu ứng '
            'phóng to nhẹ khi xuất hiện.',
        actions: [
          GlassDialogAction(
            label: 'Đã hiểu',
            isDefault: true,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDialog() async {
    final ok = await showGlassDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: 'Bật đồng bộ?',
        message: 'Ghi chú của bạn sẽ được đồng bộ trên mọi thiết bị.',
        actions: [
          GlassDialogAction(
            label: 'Huỷ',
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          GlassDialogAction(
            label: 'Bật',
            isDefault: true,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    if (!mounted || ok == null) return;
    showGlassToast(
      context,
      message: ok ? 'Đã bật đồng bộ' : 'Đã huỷ',
      icon: ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
    );
  }

  Future<void> _inputDialog() async {
    final controller = TextEditingController();
    final name = await showGlassDialog<String>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: 'Đổi tên ghi chú',
        message: 'Nhập tên mới cho ghi chú.',
        content: GlassTextField(
          controller: controller,
          hintText: 'Tên ghi chú',
          autofocus: true,
        ),
        actions: [
          GlassDialogAction(
            label: 'Huỷ',
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          GlassDialogAction(
            label: 'Lưu',
            isDefault: true,
            onPressed: () => Navigator.of(ctx).pop(controller.text),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || name == null || name.isEmpty) return;
    showGlassToast(context, message: 'Đã đổi tên: $name');
  }

  Future<void> _destructiveDialog() {
    return showGlassDialog<void>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: 'Xoá vĩnh viễn?',
        message: 'Hành động này không thể hoàn tác.',
        actions: [
          GlassDialogAction(
            label: 'Xoá',
            isDestructive: true,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          GlassDialogAction(
            label: 'Giữ lại',
            isDefault: true,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _openSheet() {
    return showGlassSheet<void>(
      context: context,
      builder: (ctx) {
        final p = GlassPalette.of(ctx);
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Chia sẻ ghi chú',
                style: TextStyle(
                  color: p.label,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              const GlassTextField(
                hintText: 'Thêm người…',
                icon: Icons.person_add_alt_rounded,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      label: 'Sao chép liên kết',
                      icon: Icons.link_rounded,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      label: 'Gửi',
                      icon: Icons.send_rounded,
                      style: GlassButtonStyle.tinted,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openDrawer() {
    return showGlassDrawer<void>(
      context: context,
      builder: (ctx) {
        final p = GlassPalette.of(ctx);
        Widget item(IconData icon, String label, {bool selected = false}) {
          return GlassPressable(
            borderRadius: BorderRadius.circular(20),
            scaleDown: 0.98,
            onTap: () => Navigator.of(ctx).pop(),
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: selected ? Colors.white.withAlpha(p.dark ? 36 : 110) : null,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: selected ? GlassPalette.blue : p.label,
                    size: 22,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    label,
                    style: TextStyle(
                      color: p.label,
                      fontSize: 16,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  'Ghi chú',
                  style: TextStyle(
                    color: p.label,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                const GlassTextField(
                  hintText: 'Tìm kiếm',
                  icon: Icons.search_rounded,
                ),
                const SizedBox(height: 14),
                item(Icons.notes_rounded, 'Tất cả ghi chú', selected: true),
                item(Icons.folder_rounded, 'Thư mục'),
                item(Icons.star_rounded, 'Yêu thích'),
                item(Icons.delete_rounded, 'Thùng rác'),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openMenu(BuildContext anchorContext) {
    showGlassMenu(
      context,
      anchor: globalRectOf(anchorContext),
      items: [
        GlassMenuItem(
          label: 'Sao chép',
          icon: Icons.copy_rounded,
          onTap: () => showGlassToast(context, message: 'Đã sao chép'),
        ),
        GlassMenuItem(
          label: 'Chia sẻ',
          icon: Icons.ios_share_rounded,
          onTap: _openSheet,
        ),
        const GlassMenuItem(label: 'Ghim', icon: Icons.push_pin_rounded),
        const GlassMenuItem.divider(),
        GlassMenuItem(
          label: 'Xoá',
          icon: Icons.delete_rounded,
          destructive: true,
          onTap: _destructiveDialog,
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ Helpers

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 10),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                color: p.secondaryLabel,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
          GlassSurface(
            borderRadius: BorderRadius.circular(30),
            blur: 20,
            padding: const EdgeInsets.all(18),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ],
      ),
    );
  }
}

class _LabelRow extends StatelessWidget {
  const _LabelRow({required this.label, required this.trailing});

  final String label;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final p = GlassPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: p.label, fontSize: 16.5),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.color = GlassPalette.green,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _LabelRow(
      label: label,
      trailing: GlassToggle(
        value: value,
        onChanged: onChanged,
        activeColor: color,
      ),
    );
  }
}
