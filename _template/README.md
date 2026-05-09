# `_template/` — 新規アプリ用テンプレート

新しいアプリの公開ページ（プライバシーポリシー・サポートページ）を追加するときの雛形です。

## 自動スキャフォールド（推奨）

リポジトリルートで以下を実行：

```bash
./scripts/new-app.sh <app-slug>
# 例
./scripts/new-app.sh my-new-app
```

`<app-slug>/privacy.html` と `<app-slug>/support.html` が `_template/` から作成され、プレースホルダがそのまま入った状態になります。後述の置換だけ行えばOK。

## 手動で追加する場合

1. `_template/` を `<app-slug>/` にコピー
2. `<app-slug>/README.md` を削除（このファイル）
3. 下記のプレースホルダを置換

## プレースホルダ一覧

| プレースホルダ | 内容 | 例 |
|---|---|---|
| `{{APP_NAME}}` | アプリの表示名（日本語OK） | `廃油回収報告` |
| `{{APP_PURPOSE}}` | アプリの目的を1文で | `業務記録の作成および保存` |
| `{{LOCATION_USE}}` | 位置情報の利用目的 | `回収業務の発生場所を記録する` |
| `{{CAMERA_USE}}` | カメラ・写真の利用目的 | `業務記録に画像を添付する` |
| `{{MICROPHONE_USE}}` | マイクの利用目的 | `音声入力で業務記録を作成する` |
| `{{STORAGE_DESCRIPTION}}` | データ保存先の説明 | `利用者の端末内および所属組織のサーバに保管` |
| `{{CONTACT_EMAIL}}` | 問い合わせ用メール | `galaxykadosima@gmail.com` |
| `{{LAST_UPDATED}}` | 公開日 | `2026年5月10日` |

該当しない項目（位置情報を使わないアプリなど）は、`<li>` ごと削除してください。

## 公開URL

GitHub Pages 有効化後、以下で参照可能：

```
https://kadoshima.github.io/entry-pages/<app-slug>/privacy.html
https://kadoshima.github.io/entry-pages/<app-slug>/support.html
```
