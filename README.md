# ParkFind - Flutter

駐車場検索アプリ「ParkFind」の Flutter 版です。Web 版（base_data）の機能をトレースして構築しています。

## 機能

- **現在地取得** … 起動時に現在地を取得（失敗時は東京駅をデフォルト）
- **目的地検索** … 地名・住所で検索（Nominatim）
- **検索範囲** … 3分圏内(約1km) / 5分圏内(約2km) / 10分圏内(約4km)
- **ソート** … 料金が安い順 / 距離が近い順
- **フィルタ** … すべて / ハイルーフ可 / 最大料金あり / 空車のみ / パーキングメーター
- **駐車場一覧** … カード表示（高コスパ・最安・一番近いバッジ）
- **詳細モーダル** … 料金・収容台数・車両制限・支払方法
- **ルート案内** … OSRM で車ルートを描画、Google Maps でナビ開始
- **このエリアで再検索** … 地図を動かした後に表示

## 技術スタック

- **地図**: flutter_map + latlong2（CartoDB Voyager タイル）
- **ルート**: OSRM API
- **ジオコーディング**: Nominatim
- **位置情報**: geolocator
- **アイコン**: phosphor_flutter
- **フォント**: google_fonts（Zen Kaku Gothic New）

## デモモード

現在は **ダミーデータ** で動作します。実データ連携時は `lib/services/parking_service.dart` の `generateDummyParking` を実APIに差し替えてください。

## 実行方法

```bash
cd parkfind_flutter
flutter pub get
flutter run
```

- **Web**: `flutter run -d chrome`
- **iOS**: シミュレータまたは実機（Info.plist に位置情報の説明を追加済み）
- **Android**: エミュレータまたは実機（AndroidManifest に位置権限を追加済み）

## 構成

```
lib/
├── main.dart
├── models/
│   └── parking.dart
├── screens/
│   └── home_screen.dart
├── services/
│   ├── geocoding_service.dart
│   ├── parking_service.dart
│   └── route_service.dart
├── theme/
│   └── app_theme.dart
└── widgets/
    ├── parking_card_item.dart
    ├── parking_detail_sheet.dart
    └── search_area.dart
```
