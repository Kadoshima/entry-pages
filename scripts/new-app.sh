#!/usr/bin/env bash
# 新規アプリの公開ページを _template/ からスキャフォールドする
#
# 使い方:
#   ./scripts/new-app.sh <app-slug>
#
# 例:
#   ./scripts/new-app.sh my-new-app
#   → my-new-app/privacy.html と my-new-app/support.html を作成
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <app-slug>" >&2
  echo "  例: $0 my-new-app" >&2
  exit 1
fi

SLUG="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TEMPLATE_DIR="${ROOT}/_template"
TARGET_DIR="${ROOT}/${SLUG}"

# slug バリデーション（小文字・数字・ハイフンのみ）
if ! [[ "$SLUG" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
  echo "Error: app-slug は小文字英数字とハイフンのみ使えます: '$SLUG'" >&2
  exit 1
fi

if [[ -d "$TARGET_DIR" ]]; then
  echo "Error: $TARGET_DIR は既に存在します" >&2
  exit 1
fi

if [[ ! -d "$TEMPLATE_DIR" ]]; then
  echo "Error: テンプレートが見つかりません: $TEMPLATE_DIR" >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"
cp "${TEMPLATE_DIR}/privacy.html" "${TARGET_DIR}/privacy.html"
cp "${TEMPLATE_DIR}/support.html" "${TARGET_DIR}/support.html"

# 今日の日付を {{LAST_UPDATED}} に埋める（残りはユーザーが置換）
TODAY="$(date '+%Y年%-m月%-d日')"
# macOS / GNU sed 両対応
if sed --version >/dev/null 2>&1; then
  SED_INPLACE=(sed -i)
else
  SED_INPLACE=(sed -i "")
fi
"${SED_INPLACE[@]}" "s/{{LAST_UPDATED}}/${TODAY}/g" "${TARGET_DIR}/privacy.html"

echo "✓ 作成しました: ${TARGET_DIR}/"
echo ""
echo "次の手順:"
echo "  1. 以下のプレースホルダを置換:"
echo "     {{APP_NAME}}, {{APP_PURPOSE}}, {{LOCATION_USE}},"
echo "     {{CAMERA_USE}}, {{MICROPHONE_USE}}, {{STORAGE_DESCRIPTION}},"
echo "     {{CONTACT_EMAIL}}"
echo "     使わない項目（位置情報を使わない等）は <li> ごと削除"
echo ""
echo "  2. commit & push:"
echo "     git add ${SLUG}/"
echo "     git commit -m 'Add pages for ${SLUG}'"
echo "     git push"
echo ""
echo "  3. 数分待つと以下で公開:"
echo "     https://kadoshima.github.io/entry-pages/${SLUG}/privacy.html"
echo "     https://kadoshima.github.io/entry-pages/${SLUG}/support.html"
