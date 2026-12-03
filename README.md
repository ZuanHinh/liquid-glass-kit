# Liquid Glass Kit

Bộ giao diện **Liquid Glass** viết bằng Flutter, build APK bằng GitHub Actions ngay trên Termux.

Các thành phần dựa trên những gì NoteKit 2.3.0 dùng (kính phẳng, lens, morph, press glow, text loupe,
menu, sheet, dialog, bottom bar, tab bar, sidebar), nhưng toàn bộ code ở đây là viết mới
(không chép shader hay mã của NoteKit).

| Thành phần | File |
|---|---|
| Mặt kính (blur, rim light, specular, bóng) + hiệu ứng nhấn | `glass_surface.dart` |
| Nút, nút icon | `glass_button.dart` |
| Toggle (núm giãn thành thấu kính) | `glass_toggle.dart` |
| Slider (núm phình khi kéo) | `glass_slider.dart` |
| Checkbox, Radio | `glass_checkbox.dart` |
| Progress (xác định / không xác định) | `glass_progress.dart` |
| Tab bar, Segmented control (giọt kính morph) | `glass_tab_bar.dart`, `glass_morph_selector.dart` |
| Dialog | `glass_dialog.dart` |
| Bottom sheet, Drawer | `glass_sheet.dart` |
| Menu ngữ cảnh | `glass_menu.dart` |
| Toast | `glass_toast.dart` |
| Ô nhập liệu | `glass_text_field.dart` |
| Kính lúp (loupe) | `glass_loupe.dart` |
| App bar | `glass_app_bar.dart` |

## Build trên Termux

```bash
cd liquid_glass_kit
bash setup_termux.sh
```

Script sẽ cài `git` + `gh`, đăng nhập, tạo repo `ZuanHinh/liquid-glass-kit`, push, đợi workflow
`Build APK` chạy xong và tải `LiquidGlassKit.apk` về.

Workflow tự chạy `flutter create` để sinh thư mục `android/`, nên repo chỉ cần `pubspec.yaml` và `lib/`.
APK cũng được đăng ở mục **Releases** của repo.

## Build lại thủ công

```bash
gh workflow run build-apk.yml -R ZuanHinh/liquid-glass-kit
gh run watch -R ZuanHinh/liquid-glass-kit
```
