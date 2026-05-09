# ハマりポイント集（Pitfalls）

廃油回収報告アプリ (collection-voice-entry) の提出時に実際に踏んだ地雷と、その対処法。

---

## 1. プライバシーポリシーURL が必須なのを忘れていて、URLがない

### 症状

「審査用に追加」ボタンを押すと「審査用に追加できません: 〈アプリプライバシー〉でプライバシーポリシーURLを入力してください」のエラー。

### 原因

App Store の全アプリで **プライバシーポリシーURLは必須**。データを一切収集しないアプリでも必須。

### 対処

GitHub Pages か Notion 公開ページなどに静的なポリシーを置いてURLを取得する。

このリポジトリ (`entry-pages`) はそのために作られている。`./scripts/new-app.sh <slug>` で雛形が作れる。

### Tips

- **GitHub Pages を private リポジトリで使うには Pro 以上のプランが必要**（Free だと public リポジトリのみ）
- 専用の **public リポジトリを別に作る** のが安全（コードの本体は private のまま）
- そのため entry-pages は **private リポジトリのコードとは別の public リポジトリ** として運用している

---

## 2. サポートURL が必須

### 症状

同じく「審査用に追加できません」エラーで「日本語 - サポートURL - このフィールドは必須です。」

### 対処

これも entry-pages にある `support.html` で対応。

ベストはコンタクト方法とFAQが書かれた静的ページ。最低限「お問い合わせメール」だけ書いてあればOK。

---

## 3. 概要・キーワードが空で提出しようとする

### 症状

「日本語 - 概要 - このフィールドは必須です。」「日本語 - キーワード - このフィールドは必須です。」

### 対処

両方とも各言語ごとに必須。日本語アプリだけなら日本語のみ埋めれば足りる。

- **概要**: 4000字以内、改行可。最初の1〜2行が一覧に表示されるので、最初に「これは何のアプリか」を書く
- **キーワード**: 100字以内、カンマ区切り。検索流入に直接影響

---

## 4. 暗号化エクスポートコンプライアンスが新ビルドごとにリセットされる

### 症状

Build 5 を上げて TestFlight に出した後、配信ページの「ビルド」追加ダイアログを開いても新しいビルドが出てこない。TestFlight タブを見ると **「コンプライアンスがありません」** の警告。

### 原因

各ビルドごとに「暗号化エクスポート規制への準拠情報」が必要。これがないとそのビルドは提出できない。

### 対処

TestFlight タブ → 該当ビルドの「管理」→ 暗号化アルゴリズムの種類を選択 → フランス配信の有無 → 保存。

HTTPSしか使わないアプリは：
- 「標準的な暗号化アルゴリズム（Appleのオペレーティングシステム内の暗号化を使用…）」を選択
- フランス配信「いいえ」

### 恒久対策

`Info.plist` に以下を追加すれば毎回の質問が不要：

```xml
<key>ITSAppUsesNonExemptEncryption</key>
<false/>
```

これで HTTPSのみ使うアプリは以降のビルドで自動的に「免除」扱いになる。

---

## 5. iPhone 17 Pro Simulator の出力サイズが App Store の 6.5" スロットに合わない

### 症状

iPhone 17 Pro Simulator で `Cmd+S` すると 1206×2622 のPNGが出力される。App Store Connect の 6.5" スクリーンショット枠は **1242×2688 か 1284×2778 のみ受け付ける**。

### 原因

iPhone 17 Pro は 6.3" ディスプレイで、1206×2622。App Store Connect の 6.5" スロットには直接入らない（6.5" は11 Pro Max / XS Max のサイズ）。

### 対処

PIL でリサイズ：

```python
from PIL import Image
img = Image.open("source.png")
img.resize((1242, 2688), Image.LANCZOS).save("output.png", "PNG")
```

ワンライナー版：

```bash
python3 -c "from PIL import Image; Image.open('input.png').resize((1242,2688), Image.LANCZOS).save('output.png', 'PNG')"
```

アスペクト比は 1206×2622 (1:2.174) → 1242×2688 (1:2.164) でほぼ同じ（誤差0.5%）なので歪みは目立たない。

### 別解

- iPhone 16 Pro Max Simulator（1320×2868）で撮る → App Store の 6.7"/6.9" スロットに直接入る
- 6.7" / 6.9" のスロットだけ埋めて、6.5" を空にする運用も可（古い機種のスロットなので、最近のアプリは 6.7"/6.9" だけでも審査通る）

---

## 6. Apple Watch のスクショサイズ

### 仕様

Series 11 シミュレータの `Cmd+S` 出力 = **416×496**。App Store Connect の Apple Watch タブはこのサイズを Series 11 として認識し、Ultra 3 / Series 11 / Series 9 / Series 6 / Series 3 のスロットを埋めてくれる。

### 推奨

Series 11 シミュレータで撮る。古いシリーズ別に撮る必要はない（互換的に表示される）。

---

## 7. ログイン必須アプリの審査で詰まる（LIFF / OAuth など）

### 症状

LINE Login (LIFF) や独自OAuth等、外部認証が必要なアプリは、Apple の審査担当者が動作確認できない → 高確率でリジェクト。

### 対処

**デモモード** を実装する。特定のコード（例: `DEMO` や `000-000`）を入力したら、ハードコードされたサンプルデータでアプリが動作するモードを用意。

実装ポイント：
- ログイン画面で特定コード入力時に分岐
- バックエンド呼び出しをスキップしてローカルのフィクスチャデータを返す
- 実データを送信する処理はスキップ（成功扱いにする）

そして App Review メモにデモコードと操作手順を記載：

```
Demo mode: enter "DEMO" or "000-000" on the sign-in screen to access sample data.
```

「サインイン情報」の「サインインが必要です」チェックは外す。

### 別解

- Apple 担当者用のテストアカウントを実環境に作る → 実データで動作確認してもらう（ただし、メンテが必要）
- デモモード組み込みの方が長期的には楽

---

## 8. デモモード実装後、Build 番号を上げ忘れる

### 症状

新しいビルドをアップロードしようとすると「This bundle version is already in use」エラー。

### 原因

`CFBundleVersion` (Build番号) を更新せずに同じ番号で archive している。

### 対処

XcodeGen 使用なら `project.yml` の `CURRENT_PROJECT_VERSION` を上げる。Xcode直接の場合 General → Build を上げる。

```yaml
settings:
  CURRENT_PROJECT_VERSION: "5"  # 4 → 5 にインクリメント
  MARKETING_VERSION: "1.0.0"     # こちらは外向けバージョン（同じビルドにつき変えなくてOK）
```

`xcodegen` 再実行 → Archive → Export → Transporter → アップロード。

---

## 9. Transporter にビルドを上げてから App Store Connect に反映されるまで時間がかかる

### 症状

Transporter で「Successfully delivered」が出ても、App Store Connect の TestFlight タブにはすぐ出ない。

### 対処

通常 5〜15 分程度待つ。30分経っても来ない場合は別の問題（バリデーションエラーがメールで来てるはず）。

---

## 10. プライベートリポジトリで GitHub Pages が使えない

### 症状

private リポジトリ + GitHub Free → Pages が「This repository's pages are not enabled」と表示されてセットアップできない。

### 対処

- **Pro / Team / Enterprise を契約する** → private のまま使える
- **public リポジトリにする** → Free のままOK

→ コード本体は private、`entry-pages` のような **公開ページ専用の public リポジトリを別に作る** のが折衷案。

---

## 11. Xcode の初回セットアップ画面で SDK ダウンロードが必要

### 症状

Xcode 起動時に「Select the components you want to get started with」ダイアログが出て iOS / watchOS の SDK 数GB分のダウンロードを要求される。

### 対処

「Download & Install」を押す以外にない。回線速度次第で 30 分〜数時間。

### 回避

事前に Xcode のメジャーバージョンを上げるときはまとまった時間を取って実施する。リリース直前にやらない。

---

## 12. 連絡先情報や著作権を「決まってない」状態で提出する

### 結論

連絡先情報・著作権は **後から変更可能**。
- 連絡先情報: 同じバージョン提出後でも編集可
- 著作権: 提出後の編集は次のバージョンで反映

なので「あとで会社化する予定だが今は個人名」みたいな状況なら、一旦個人名で出して問題ない。

---

## 13. アプリアイコンが Watch のみで iPhone 用が出てない（Watch-only アプリ）

### 症状

「バイナリにApple Watchサポート指定が含まれています。Apple Watchスクリーンショットを提供する必要があります。」 + iPhone screenshot も求められる。

### 原因

Apple Watch app は単独配信できず、必ず iPhone のコンパニオンアプリと一緒にバンドルされる。バンドルに iPhone 用 UI が含まれていれば iPhone 用スクショも要求される。

### 対処

iPhone コンパニオンアプリにも何かしらの UI（最低でもペアリング画面）を実装。デモコード入力UIなどを iPhone 側にも入れておくのが審査通過にも便利。

---

## 14. メディアマネージャーで他サイズへの自動コピーをし忘れる

### 症状

「6.5" のスクショは入れたのに 6.7" がない」のような警告。

### 対処

App Store Connect の「メディアマネージャーですべてのサイズを表示」から、デバイスサイズ間で **コピー** 操作ができる。1つのサイズで作ったスクショを他サイズに流用するときに使う。

---

## 15. App Store Connect の UI が時々英語/日本語ハイブリッドになる

ブラウザ側の言語設定や Cookie によって英語UIになることがあるが機能は同じ。困ったら右上のアカウントメニューから言語切り替え。

このプレイブックの UI 文言は日本語ベース。
