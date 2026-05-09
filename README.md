# entry-pages

Kadoshima が公開している iOS / watchOS アプリ用の **プライバシーポリシー** と **サポートページ** をまとめてホスティングするリポジトリです。

GitHub Pages で配信されます: https://kadoshima.github.io/entry-pages/

## 公開中のアプリ

| アプリ | プライバシーポリシー | サポート |
|---|---|---|
| 廃油回収報告 (collection-voice-entry) | [privacy](https://kadoshima.github.io/entry-pages/collection-voice-entry/privacy.html) | [support](https://kadoshima.github.io/entry-pages/collection-voice-entry/support.html) |

## 新規アプリの追加手順

### 1. ページ生成

```bash
./scripts/new-app.sh <app-slug>
```

`<app-slug>/` に `privacy.html` / `support.html` がテンプレートからコピーされます。

### 2. プレースホルダ置換

生成された HTML 内の以下のプレースホルダを実際の値に置き換えます。エディタの一括置換でOK：

| プレースホルダ | 内容 |
|---|---|
| `{{APP_NAME}}` | アプリの表示名 |
| `{{APP_PURPOSE}}` | アプリの目的（1文） |
| `{{LOCATION_USE}}` | 位置情報の利用目的 |
| `{{CAMERA_USE}}` | カメラ・写真の利用目的 |
| `{{MICROPHONE_USE}}` | マイクの利用目的 |
| `{{STORAGE_DESCRIPTION}}` | データ保存先の説明 |
| `{{CONTACT_EMAIL}}` | 問い合わせ用メール |

該当しない項目（位置情報を使わないアプリなど）は、対応する `<li>` ごと削除してください。

### 3. commit & push

```bash
git add <app-slug>/
git commit -m "Add pages for <app-slug>"
git push
```

### 4. 公開

数分待つと以下で公開されます：

```
https://kadoshima.github.io/entry-pages/<app-slug>/privacy.html
https://kadoshima.github.io/entry-pages/<app-slug>/support.html
```

これらのURLを App Store Connect の「プライバシーポリシーURL」「サポートURL」に貼り付け。

## ディレクトリ構成

```
entry-pages/
├── README.md                      # このファイル
├── _template/                     # 新規アプリ用テンプレート
│   ├── privacy.html
│   ├── support.html
│   └── README.md
├── scripts/
│   └── new-app.sh                 # 新規アプリスキャフォールド
├── docs/                          # App Store リリースのナレッジベース
│   ├── release-playbook.md        # 0→提出までのステップ
│   ├── questionnaire.md           # App Store Connect 質問集
│   ├── pitfalls.md                # ハマりポイント集
│   └── checklist.md               # 提出前チェックリスト
└── <app-slug>/                    # 各アプリのページ
    ├── privacy.html
    └── support.html
```

## ドキュメント

App Store にアプリを提出する全体の流れ・知見は `docs/` 配下にまとまっています。

- **[docs/release-playbook.md](docs/release-playbook.md)** — はじめてアプリを提出する人向けの全体手順書
- **[docs/questionnaire.md](docs/questionnaire.md)** — App Store Connect の各フォームの質問と推奨回答
- **[docs/pitfalls.md](docs/pitfalls.md)** — 過去のリリースで踏んだ地雷とその対処
- **[docs/checklist.md](docs/checklist.md)** — 提出前にチェックする項目一覧

## このリポジトリの設計方針

- **公開リポジトリにする**: GitHub Pages を Free プランで使うために必要（Pro なら private でも可）
- **アプリのソースコードは含めない**: ここはあくまで静的な公開ページ専用
- **依存関係なし**: HTMLとCSSのみで動く。Jekyll などを使わないので、push したらすぐ公開される
- **テンプレート駆動**: 同じパターンを増やしやすいよう、`_template/` を雛形に固定

## GitHub Pages 設定（初期化済み）

```
Settings → Pages
- Source: Deploy from a branch
- Branch: main / (root)
```

新しく fork したり別アカウントで使う場合のみ再設定してください。
