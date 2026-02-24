# Nominatim をセルフホストして無料で利用する

**結論：はい、可能です。** 自分でサーバーに Nominatim をインストールすれば、**無料**で利用でき、公開APIのレート制限も受けません。

---

## メリット

| 項目 | 公開API（nominatim.openstreetmap.org） | セルフホスト |
|------|----------------------------------------|--------------|
| 料金 | 無料 | **無料**（サーバー代は別） |
| レート制限 | 1秒1リクエスト等の制約あり | **自前のため制限を自由に設定可能** |
| 商用利用 | 要確認・負荷考慮 | 自前運用の範囲で利用可能 |
| データ | OSM データを利用 | 同じ OSM データを自前DBにインポート |

大量リクエストや安定利用をしたい場合は、セルフホストが推奨されます。

---

## 必要なもの

### ソフトウェア

- **PostgreSQL** 12以上（13以上推奨）
- **PostGIS** 3.0以上（3.2以上推奨）
- **osm2pgsql** 1.8以上
- **Python** 3.9以上
- その他（PHP または Python の Web フロント用：Falcon / Starlette / Uvicorn など）

### ハードウェア（目安）

| 対象データ | RAM（目安） | ディスク | 備考 |
|------------|-------------|----------|------|
| 日本や一国程度 | 7GB〜 | 100GB SSD 程度 | 地域用 PBF を利用 |
| 全世界（planet） | **128GB 以上**推奨 | **1TB 以上** | インポートに 2.5 日程度かかる場合も |

- ディスクは **SSD（できれば NVMe）** が推奨
- インポートは数時間〜数日かかるため、初期構築に時間がかかります

---

## 導入方法の選択肢

### 1. Docker で動かす（おすすめ）

事前に用意されたイメージを使うと、構築が簡単です。

- **[mediagis/nominatim](https://hub.docker.com/r/mediagis/nominatim)**  
  - 1コンテナで Nominatim + PostgreSQL 等をまとめて実行
  - `docker run` で起動できる
- **[nominatim-docker（GitHub）](https://github.com/mediagis/nominatim-docker)**  
  - ドキュメント・設定例あり

地域用データ（例：日本の PBF）を指定してインポートする運用にすると、リソースを抑えられます。

### 2. 手動インストール

公式マニュアルに沿って、サーバーに直接インストールする方法です。

- **[Nominatim - Installation](https://nominatim.org/release-docs/develop/admin/Installation/)**
- 手順概要：依存パッケージ導入 → PostgreSQL / PostGIS 構築 → OSM データ（PBF）ダウンロード → Nominatim ビルド → osm2pgsql でインポート → Web フロント設定

柔軟にカスタマイズできますが、手順と運用の負荷は増えます。

---

## ParkFind で使う場合

セルフホストした Nominatim のエンドポイント（例：`https://your-nominatim.example.com/search?format=json&q=...`）を、アプリ側の **GeocodingService** の `_base` URL に設定すれば、そのまま利用できます。

- **変更箇所**: `lib/services/geocoding_service.dart` の `_base`
- 公開APIと同じクエリ形式（`/search?format=json&q=...`）なので、**既存の「地名検索」機能はそのまま**使えます。

---

## まとめ

| 質問 | 回答 |
|------|------|
| Nominatim をインストールして自己ホストできる？ | **はい、可能です。** |
| 無料で利用できる？ | **ソフト自体は無料。** サーバー代・運用工数は別途かかります。 |
| 公開APIの制限を避けられる？ | **はい。** 自前サーバーなのでレート制限は自分で決められます。 |

小規模・検証なら公開APIのまま、**リクエスト数が多い・商用で安定させたい**なら、Docker で地域データ用の Nominatim をセルフホストする構成が現実的です。
