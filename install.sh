#!/usr/bin/env bash
#
# tech-book-net / skills installer
#
# 使い方:
#   bash install.sh                         # 英語 skill を Claude + Gemini に symlink
#   bash install.sh claude                  # Claude Code のみ
#   bash install.sh gemini                  # Gemini CLI のみ
#
#   bash install.sh --lang=ja               # 日本語のみ(デフォルト)
#   bash install.sh --lang=en               # 英語のみ
#   bash install.sh --lang=both             # 日本語 + 英語両方
#
#   bash install.sh --only=libraries        # libraries/ 配下のみ
#   bash install.sh --only=techniques       # techniques/ 配下のみ
#
# Note: 編集ガイドライン系の skill は編集チーム内部で別管理しており、
#       本リポジトリ(github.com/tech-book-net/skills)には含まれません。
#       公開版の編集方針は https://labs.tech-book.net/methodology/01-editorial-principles で読めます。
#
#   bash install.sh --dry-run               # 実行内容だけ表示
#
# 言語規約:
#   <skill-name>/SKILL.md     = 日本語(canonical、--lang=ja または --lang=both で対象、デフォルト)
#   <skill-name>-en/SKILL.md  = 英語(--lang=en または --lang=both で対象)
#
# License: MIT

set -euo pipefail

target="all"
lang="ja"
dry_run=0
only=""

for arg in "$@"; do
  case "$arg" in
    claude|gemini|all) target="$arg" ;;
    --dry-run) dry_run=1 ;;
    --only=*) only="${arg#--only=}" ;;
    --lang=*)
      lang="${arg#--lang=}"
      case "$lang" in
        en|ja|both) ;;
        *) echo "unknown --lang: $lang (use en|ja|both)"; exit 1 ;;
      esac
      ;;
    *) echo "unknown arg: $arg"; exit 1 ;;
  esac
done

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
claude_dir="${CLAUDE_HOME:-$HOME/.claude}/skills"
gemini_dir="${GEMINI_HOME:-$HOME/.gemini}/skills"

# SKILL.md を含むディレクトリを検出。lang オプションで絞り込む。
collect_skills() {
  local base_dir="$script_dir"
  if [[ -n "$only" ]]; then
    base_dir="$script_dir/$only"
  fi
  find "$base_dir" -mindepth 1 -maxdepth 3 -name SKILL.md -print 2>/dev/null | while read -r path; do
    local dir
    dir="$(dirname "$path")"
    local name
    name="$(basename "$dir")"
    case "$lang" in
      ja)
        # -en サフィックスを除外(日本語 = canonical)
        [[ "$name" == *-en ]] && continue
        echo "$path"
        ;;
      en)
        # -en サフィックスのみ
        [[ "$name" == *-en ]] && echo "$path"
        ;;
      both)
        echo "$path"
        ;;
    esac
  done
}

link_one() {
  local target_dir="$1"
  local skill_dir="$2"
  local skill_name
  skill_name="$(basename "$skill_dir")"

  if [[ $dry_run -eq 1 ]]; then
    echo "  [dry-run] ln -sfn $skill_dir $target_dir/$skill_name"
    return
  fi
  mkdir -p "$target_dir"
  ln -sfn "$skill_dir" "$target_dir/$skill_name"
}

install_to() {
  local target_dir="$1"
  local label="$2"

  echo ""
  echo "→ $label ($target_dir) [lang=$lang]"

  local count=0
  while IFS= read -r skill_md; do
    [[ -z "$skill_md" ]] && continue
    local skill_dir
    skill_dir="$(dirname "$skill_md")"
    local category
    category="$(basename "$(dirname "$skill_dir")")"
    local name
    name="$(basename "$skill_dir")"
    link_one "$target_dir" "$skill_dir"
    echo "  ✓ [$category] $name"
    count=$((count + 1))
  done < <(collect_skills)

  echo "  $count skill(s) linked."
}

case "$target" in
  claude) install_to "$claude_dir" "Claude Code" ;;
  gemini) install_to "$gemini_dir" "Gemini CLI" ;;
  all)
    install_to "$claude_dir" "Claude Code"
    install_to "$gemini_dir" "Gemini CLI"
    ;;
esac

echo ""
echo "Done. Reload your AI agent (Claude Code / Gemini CLI) to pick up the new skills."
