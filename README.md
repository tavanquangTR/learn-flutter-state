# 🍽️ QRコード注文システム

店内でQRコードを使って注文できるレストラン向けシステム

## 📋 概要

このシステムは、レストランで客がテーブルに設置されたQRコードをスキャンして、直接注文できるWebアプリケーションです。

## 🛠️ 技術スタック

### バックエンド
- **Spring Boot 3.2.1** (Java 17)
- **Spring Data JPA** - データベースアクセス
- **Spring Security** - セキュリティとトークン認証
- **PostgreSQL** - データベース
- **JWT (JSON Web Token)** - セッション管理
- **ZXing** - QRコード生成

### フロントエンド
- **Flutter Web** - クロスプラットフォームUI
- **Provider** - 状態管理
- **GoRouter** - ルーティング
- **HTTP** - API通信

### データベース
- **PostgreSQL 15**

## 🔐 セキュリティ機能

### 不正注文対策

1. **二段階トークン認証**
   - QRトークン：QRコードに埋め込まれた時間制限付きトークン（1時間有効）
   - セッショントークン：注文時に使用する長期トークン（24時間有効）

2. **注文回数制限**
   - 1つのセッショントークンで最大10回まで注文可能
   - セッション終了後は再度QRコードスキャンが必要

3. **トークン検証**
   - 全ての注文リクエストでセッショントークンを検証
   - 有効期限切れや不正なトークンは拒否

4. **テーブル連携**
   - QRコードは各テーブルに紐付けられている
   - 注文はテーブルIDと共に記録

## 📁 プロジェクト構成

```
food-order/
├── backend/                    # Spring Bootバックエンド
│   ├── src/main/java/com/restaurant/foodorder/
│   │   ├── config/            # 設定（JWT, Security）
│   │   ├── controller/        # RESTコントローラー
│   │   ├── entity/            # JPA エンティティ
│   │   ├── repository/        # データアクセス
│   │   ├── service/           # ビジネスロジック
│   │   └── FoodOrderApplication.java
│   ├── src/main/resources/
│   │   └── application.yml    # アプリケーション設定
│   ├── pom.xml
│   └── Dockerfile
├── frontend/                   # Flutter Webフロントエンド
│   ├── lib/
│   │   ├── config/            # API設定
│   │   ├── models/            # データモデル
│   │   ├── providers/         # 状態管理
│   │   ├── screens/           # 画面
│   │   ├── services/          # APIサービス
│   │   └── main.dart
│   └── pubspec.yaml
├── database/
│   └── schema.sql             # データベーススキーマ
└── docker-compose.yml         # Docker設定
```

## 🚀 セットアップ

### 前提条件

- Java 17以上
- Maven 3.6以上
- PostgreSQL 15以上
- Flutter 3.0以上
- Docker & Docker Compose（オプション）

### データベースセットアップ

#### 方法1: Docker Compose使用（推奨）

```bash
docker-compose up -d postgres
```

#### 方法2: 手動セットアップ

```bash
# PostgreSQLに接続
psql -U postgres

# データベース作成とスキーマ適用
\i database/schema.sql
```

### バックエンド起動

```bash
cd backend
mvn spring-boot:run
```

または

```bash
mvn clean package
java -jar target/food-order-backend-1.0.0.jar
```

バックエンドは `http://localhost:8080/api` で起動します。

### フロントエンド起動

```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port 3000
```

フロントエンドは `http://localhost:3000` で起動します。

## 📡 API エンドポイント

### テーブル管理

- `POST /api/tables` - テーブル作成
- `GET /api/tables` - テーブル一覧
- `GET /api/tables/{id}` - テーブル詳細
- `GET /api/tables/{id}/qr` - QRコード画像取得
- `POST /api/tables/validate-qr` - QRコード検証とセッショントークン発行

### メニュー管理

- `GET /api/menu?available=true` - 利用可能なメニュー一覧
- `GET /api/menu/{id}` - メニュー詳細
- `POST /api/menu` - メニュー作成
- `PUT /api/menu/{id}` - メニュー更新
- `DELETE /api/menu/{id}` - メニュー削除

### 注文管理

- `POST /api/orders` - 注文作成
- `GET /api/orders/{id}` - 注文詳細
- `GET /api/orders/table/{tableId}` - テーブル別注文一覧
- `PATCH /api/orders/{id}/status` - 注文ステータス更新

## 💡 使用フロー

### 顧客側

1. テーブルのQRコードをスキャン
2. メニュー画面が表示される
3. 商品をカートに追加
4. 注文を確定
5. 注文確認画面で注文番号を確認

### 店舗側

1. 管理画面でテーブルを作成
2. 各テーブルのQRコードを印刷・設置
3. メニューアイテムを登録
4. 注文を受け取り、ステータスを更新

## 🔧 設定

### バックエンド設定 (application.yml)

```yaml
jwt:
  secret: your-secret-key-change-this-in-production
  expiration: 86400000  # 24時間
  qr-token-expiration: 3600000  # 1時間

app:
  qr-code-base-url: http://localhost:3000/order
  max-orders-per-token: 10
```

### フロントエンド設定 (lib/config/api_config.dart)

```dart
static const String baseUrl = 'http://localhost:8080/api';
```

## 🧪 テスト用データ

データベーススキーマには以下のサンプルデータが含まれています：

- **テーブル**: T01〜T05（5つのテーブル）
- **メニュー**: ハンバーガー、フライドチキン、サラダ、ドリンクなど12アイテム

## 🐳 Docker デプロイ

すべてのサービスをDockerで起動：

```bash
docker-compose up -d
```

サービス停止：

```bash
docker-compose down
```

## 📝 今後の機能拡張

- [ ] 管理者ダッシュボード
- [ ] リアルタイム注文通知
- [ ] 支払い機能統合
- [ ] 多言語対応
- [ ] 注文履歴
- [ ] レビュー・評価機能
- [ ] プッシュ通知

## 🤝 貢献

プルリクエストを歓迎します。大きな変更の場合は、まずissueを開いて変更内容を議論してください。

## 📄 ライセンス

MIT License

## 👨‍💻 開発者

作成者: GitHub Copilot
作成日: 2026年1月24日
