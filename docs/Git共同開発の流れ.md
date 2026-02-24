# ParkFind - Git 共同開発の流れ

このドキュメントでは、ParkFind を Git で複数人で開発するときの**実際の手順**を説明します。

> **Git が初めての方は** → [Git初心者向け詳解.md](./Git初心者向け詳解.md) に用語の説明と一つ一つの手順を詳しく書いています。先にそちらを読むと理解しやすいです。

---

## 1. 事前準備（1回だけ）

### 1-1. リモートリポジトリを用意する

- **GitHub / GitLab / Bitbucket** などで新規リポジトリを作成
- 例: `https://github.com/あなたの組織/parkfind-flutter.git`

### 1-2. ローカルを Git 管理にする（まだの場合）

```bash
cd parkfind_flutter
git init
git add .
git commit -m "Initial commit: ParkFind Flutter app"
git branch -M main
git remote add origin https://github.com/あなたの組織/parkfind-flutter.git
git push -u origin main
```

### 1-3. 共同開発者が参加する場合

```bash
git clone https://github.com/あなたの組織/parkfind-flutter.git
cd parkfind-flutter
flutter pub get
```

### 1-4. 管理するリモートリポジトリを変更したい場合

**今どのリモートを向いているか確認する**

```bash
git remote -v
```

→ `origin` の fetch / push の URL が表示されます。

**同じ「origin」の URL だけ変える（リポジトリを移した・URL を変えた場合）**

```bash
git remote set-url origin https://github.com/新しい組織またはユーザー/新しいリポジトリ名.git
```

※ 新しいリポジトリの URL に置き換えてください。  
※ 変更後は `git push` / `git pull` が**新しいリポジトリ**に対して行われます。

**別のリモートを追加して使い分ける（例: 本番用とフォーク用）**

```bash
# 追加（名前を付ける）
git remote add upstream https://github.com/元の組織/リポジトリ.git

# 使うとき
git pull upstream main   # upstream から main を取る
git push origin main    # 自分の origin に push
```

**「origin」をやめて、まったく別のリポジトリだけを向かせたい**

```bash
git remote remove origin
git remote add origin https://github.com/新しい組織/新しいリポジトリ.git
git push -u origin main
```

※ 最初に push するときは `-u origin main` を付けて、追跡を設定します。  
※ 詳しい説明は [Git初心者向け詳解「リモートの変更」](./Git初心者向け詳解.md#リモートの変更) を参照。

---

## 2. 普段の開発の流れ（毎回の作業）

### 流れのイメージ

```
main を最新にする → 作業用ブランチを作る → 開発 → コミット → プッシュ → プルリク → レビュー → main にマージ
```

### ステップ1: main を最新にする

```bash
git checkout main
git pull origin main
```

### ステップ2: 作業用ブランチを作成

**ルール例**: ブランチ名は `feature/機能名` または `fix/修正内容`

```bash
# 例: 駐車場詳細画面を追加する
git checkout -b feature/parking-detail

# 例: オーバーフローを直す
git checkout -b fix/card-overflow
```

### ステップ3: 開発してコミット

```bash
# ファイルを編集したあと
git status                    # 変更ファイルを確認
git add lib/screens/xxx.dart   # 特定ファイルだけ
# または
git add .                     # すべて（.gitignore 外のみ）

git commit -m "feat: 駐車場詳細に営業時間を表示"
```

**コミットメッセージの例（Conventional Commits 風）**

- `feat: 〇〇を追加`
- `fix: 〇〇のオーバーフローを修正`
- `docs: README を更新`
- `refactor: 〇〇を整理`

### ステップ4: リモートにプッシュ

```bash
git push -u origin feature/parking-detail
```

（2回目以降は `git push` だけでよい）

### ステップ5: プルリクエスト（PR）を作成

1. GitHub / GitLab のリポジトリページを開く
2. 「Compare & pull request」または「Create merge request」を押す
3. **タイトル**: 何をしたか一言（例: 「駐車場詳細に営業時間を追加」）
4. **説明**: 変更内容・理由・確認してほしい点を書く
5. **レビュアー**を指定（組織で決めた人）
6. 「Create pull request」で作成

### ステップ6: レビュー → main にマージ

- レビュアーがコードを確認し、コメント or 承認
- 問題なければ「Merge pull request」で **main にマージ**
- マージ後、その機能ブランチは削除してよい（画面で「Delete branch」）

### ステップ7: 他の人が main を取り込む

```bash
git checkout main
git pull origin main
# 不要になった自分の作業ブランチを削除
git branch -d feature/parking-detail
```

---

## 3. 複数人で同時に触るときの注意

### 同じファイルを編集した場合（コンフリクト）

1. マージ or リベースしたときに「Conflict」が出る
2. 該当ファイルを開くと `<<<<<<<` / `=======` / `>>>>>>>` で競合部分が書いてある
3. どれを残すか（または両方取り入れるか）決めて編集
4. マーカー（`<<<<<<<` など）をすべて削除して保存
5. `git add そのファイル` → `git commit` で解消

### コンフリクトを減らすコツ

- **main は常に動く状態にしておく**
- **1ブランチ = 1機能 or 1修正** にし、細かく PR を出す
- 作業を始める前に **必ず `git pull origin main`** してからブランチを切る
- 長く放置しない（数日ごとに main を取り込む）

---

## 4. このプロジェクトでよく触る場所

| 役割 | 主なディレクトリ・ファイル |
|------|----------------------------|
| 画面・UI | `lib/screens/`, `lib/widgets/` |
| 駐車場データ・API | `lib/services/`, `lib/models/` |
| デザイン | `lib/theme/` |
| 設定 | `pubspec.yaml`, `lib/main.dart` |
| ドキュメント | `docs/` |

同じ機能を触る場合は、**誰がどのファイルを担当するか**を事前に決めておくとコンフリクトが減ります。

---

## 5. 運用ルールの例（チームで決めること）

| 項目 | 例 |
|------|-----|
| デフォルトブランチ | `main`（本番相当） |
| ブランチ名 | `feature/xxx`, `fix/xxx`, `docs/xxx` |
| PR は誰がマージするか | レビュー担当1名 or 全員承認でマージ |
| main に直接 push するか | 禁止（必ず PR 経由） |
| リリースの印 | `main` にマージしたあとタグを打つ（例: `v1.0.0`） |

---

## 6. タグでリリースを残す（任意）

```bash
git checkout main
git pull origin main
git tag -a v1.0.0 -m "リリース v1.0.0: 初回アプリ版"
git push origin v1.0.0
```

---

## 7. よく使うコマンド一覧

| やりたいこと | コマンド |
|--------------|----------|
| 最新の main を取る | `git checkout main` → `git pull origin main` |
| 新しい作業ブランチを作る | `git checkout -b feature/名前` |
| 変更をコミット | `git add .` → `git commit -m "メッセージ"` |
| リモートに送る | `git push origin ブランチ名` |
| 今のブランチを確認 | `git branch` または `git status` |
| 作業を一時退避 | `git stash`（取り出す: `git stash pop`） |

---

この流れに沿えば、**main を常に安定させたまま、機能ごとにブランチで開発 → PR で取り込む**形で共同開発できます。組織のルールに合わせて、ブランチ名や PR の条件だけ調整してください。
