# BTSetting_Ran_San_Moi

Game **Rắn săn mồi** viết bằng **Flutter/Dart**, có màn **Home / Game / Setting** và lưu cài đặt + điểm số bằng **SQLite (sqflite)**. Điều khiển rắn bằng **vuốt màn hình** (phù hợp chạy trên giả lập LDPlayer).

## Mục tiêu

- **Home**: xem điểm cao nhất/điểm lần trước, vào game/setting
- **Game (Snake)**: chơi đầy đủ, vuốt để đổi hướng, game over, chơi lại
- **Setting** (theo ảnh): Âm thanh, Điểm cao nhất, Tự động lưu, Volume
- **SQLite**: lưu setting + `high_score` + `last_score`
- Chạy được trên **LDPlayer**

## Công nghệ

- **Flutter**: 3.38.x
- **Dart**: 3.10.x
- **State management**: `provider`
- **Database**: `sqflite`

## Cấu trúc dự án (MVC)

- **Model**: `lib/models/` (vd: `GameSettings`)
- **Data**: `lib/data/` (SQLite + repository)
- **Controller**: `lib/controllers/` (logic + state)
- **View**: `lib/views/` (screens/widgets)

## Chạy ứng dụng (Flutter)

```bash
flutter pub get
flutter run
```

## Chạy trên LDPlayer

### 1) Bật ADB trong LDPlayer

- Mở LDPlayer → Settings → bật **ADB / Debugging** (tùy phiên bản)

### 2) Kiểm tra thiết bị bằng Flutter

```bash
flutter devices
```

Bạn sẽ thấy 1 thiết bị Android (thường là emulator) trong danh sách.

### 3) Chạy app vào LDPlayer

```bash
flutter run -d <device_id>
```

Trong đó `<device_id>` lấy từ lệnh `flutter devices`.

## Cách chơi (Rắn săn mồi)

- **Vuốt** lên/xuống/trái/phải để điều khiển hướng rắn
- Ăn **táo** để tăng điểm
- Đụng tường hoặc tự đâm vào thân → **Game Over**

## Lưu dữ liệu (SQLite)

File DB: `bt_setting_game.db` (tự tạo trong thư mục documents của app)

### Bảng `settings`

Chỉ có **1 dòng** với `id=1`:

- `sound_enabled` (0/1)
- `autosave_enabled` (0/1)
- `volume` (0..1)
- `high_score` (int)
- `last_score` (int)

## Chức năng chính

- **Setting lưu DB**: chỉnh ở Setting xong, thoát ra vào lại vẫn giữ.
- **Điểm cao nhất**: tự cập nhật khi game over nếu điểm mới cao hơn.
- **Tự động lưu**:
  - Bật: `last_score` sẽ lưu theo điểm ván vừa chơi
  - Tắt: giữ nguyên `last_score` cũ

## Gợi ý kiểm tra nhanh

1. Vào Setting → bật/tắt âm thanh, kéo volume
2. Chơi game → ăn mồi để tăng điểm → Game Over
3. Quay về Home/Setting → kiểm tra **Điểm cao nhất** và **Điểm lần trước** đã được lưu

## Lệnh tiện dụng

```bash
flutter analyze
flutter test
```
