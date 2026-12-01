#!/bin/bash
# 打包 wanxiang-mini 整合方案到 dist/wanxiang-mini.zip
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIST_DIR="$ROOT_DIR/dist"
PACKAGE_NAME="${PACKAGE_NAME:-wanxiang-mini}"
STAGE_DIR="$DIST_DIR/$PACKAGE_NAME"
ZIP_PATH="$DIST_DIR/$PACKAGE_NAME.zip"
ZIP_LEVEL="${ZIP_LEVEL:-9}"
OPENCC_DICT="${OPENCC_DICT:-opencc_dict}"

if [[ ! "$ZIP_LEVEL" =~ ^[0-9]$ ]]; then
  echo "ZIP_LEVEL 必须是 0-9，当前: $ZIP_LEVEL" >&2
  exit 1
fi

list_opencc_sources() {
  local opencc_dir="$1"
  local f base

  if [[ ! -d "$opencc_dir" ]]; then
    return
  fi

  shopt -s nullglob
  for f in "$opencc_dir"/*.txt; do
    base="$(basename "$f")"
    case "$base" in
      Custom_STPhrases.txt|Custom_Emoji.txt)
        continue
        ;;
    esac
    printf '%s\n' "$f"
  done
  shopt -u nullglob
}

check_opencc_tool() {
  local src_opencc_dir="$ROOT_DIR/opencc/wanxiang"
  local -a txt_files=()
  local f

  while IFS= read -r f; do
    [[ -n "$f" ]] && txt_files+=("$f")
  done < <(list_opencc_sources "$src_opencc_dir")

  if [[ ${#txt_files[@]} -gt 0 ]] && ! command -v "$OPENCC_DICT" >/dev/null 2>&1; then
    echo "错误: 未找到 opencc_dict（请先安装 opencc，或通过 OPENCC_DICT 指定可执行文件路径）" >&2
    exit 1
  fi
}

build_opencc_wanxiang() {
  local opencc_dir="$STAGE_DIR/opencc/wanxiang"
  local f base tmp_file
  local -a txt_files=()

  while IFS= read -r f; do
    [[ -n "$f" ]] && txt_files+=("$f")
  done < <(list_opencc_sources "$opencc_dir")

  if [[ ${#txt_files[@]} -eq 0 ]]; then
    return
  fi

  for f in "${txt_files[@]}"; do
    base="$(basename "$f")"
    tmp_file="${f}.clean.tmp"
    echo "build opencc: $base -> ${base%.txt}.ocd2"
    sed '/^#/d' "$f" > "$tmp_file"
    "$OPENCC_DICT" \
      -i "$tmp_file" \
      -o "${f%.txt}.ocd2" \
      -f text \
      -t ocd2
    rm -f "$tmp_file" "$f"
  done
}

# 先检查依赖再操作 dist，避免失败时残留半成品目录
check_opencc_tool

cleanup_on_error() {
  rm -rf "$STAGE_DIR" "$ZIP_PATH"
}
trap cleanup_on_error ERR

rm -rf "$STAGE_DIR" "$ZIP_PATH"
mkdir -p "$STAGE_DIR"

rsync -a \
  --exclude='/.*' \
  --exclude='.DS_Store' \
  --exclude='/Makefile' \
  --exclude='/scripts/' \
  --exclude='/dist/' \
  --exclude='/build/' \
  --exclude='/sync/' \
  --exclude='*.userdb/' \
  --exclude='/*.md' \
  --exclude='/LICENSE' \
  --exclude='/version.txt' \
  --exclude='/installation.yaml' \
  --exclude='/user.yaml' \
  --exclude='*.custom.yaml' \
  "$ROOT_DIR/" "$STAGE_DIR/"

build_opencc_wanxiang

(
  cd "$STAGE_DIR"
  zip -r "-$ZIP_LEVEL" -q "$ZIP_PATH" .
)

trap - ERR
echo "✅ 打包完成: $ZIP_PATH"
