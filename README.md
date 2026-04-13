# lets_sing

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Debug
```
# 1. 端末一覧（エミュ or 実機）
flutter devices

# 2. 利用可能なemulator一覧
flutter emulators

# 3. 実行（デバイスIDは flutter devices で確認）
flutter run -d emulator-5554

# 4. エミュレーターを起動
flutter emulators --launch emulator-5554

# 5. ホットリロード
flutter run -d emulator-5554 --hot

# 6. ホットリスタート
flutter run -d emulator-5554 --hot --restart

# 7. デバッグモードで実行
flutter run -d emulator-5554 --debug

# 8. エミュレーターを停止
flutter emulators --stop emulator-5554

# 9. ビルド環境のクリーン
flutter clean
```