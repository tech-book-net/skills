# tech-book-net / skills

Claude Code / Gemini CLI などの AI agent から呼び出せる **公開 skill** 群。
**ライブラリ別 / ツール別の実装 skill** に絞って公開しています。

> 本 repo は [`labs.tech-book.net`](https://labs.tech-book.net) の編集チームが運用する skill カタログの canonical なソースです。各 skill のドキュメント表示は [labs.tech-book.net/skills](https://labs.tech-book.net/skills) でも読めます。

> 編集ガイドライン系の skill は **編集チーム内部用** として private に置いており、本リポジトリには含まれません。

## 言語規約:**English がデフォルト、日本語はオプション**

- `<skill-name>/SKILL.md` = **英語版**(canonical、サフィックスなし)
- `<skill-name>-ja/SKILL.md` = **日本語訳**(オプション、`-ja` サフィックス)

英語版が常に正本。日本語版は同じ内容の翻訳で、日本語のほうが扱いやすいユーザー向け。

```
.
├── libraries/
│   ├── react-flow-v12-setup/SKILL.md            ← English (default)
│   └── react-flow-v12-setup-ja/SKILL.md         ← Japanese (optional)
└── techniques/
    └── ...
```

AI agent は SKILL.md の `name` と `description` を見て自動で適切な skill を選ぶので、両方インストールしても衝突しません(name の `-ja` サフィックスで区別される)。

## 2 層構造

| 層 | 役割 | 更新頻度 | 対象 |
|---|---|---|---|
| **libraries/** | 個別ライブラリの最小設定 + 実装パターン + よく詰まる落とし穴 | 中(lib のメジャー版) | コーディング中の人 / AI agent |
| **techniques/** | MDX / Astro / Tailwind 等のツール固有レシピ | 中(ツールのメジャー版) | コーディング中 / 記事執筆時 |

## 設計哲学:**1 つだけ symlink しても完全に機能する**

各 SKILL.md は **完全に単独で機能** するように書かれています。

- 他の skill を前提にしない(各 skill 内で必要な概念は完結)
- リポジトリの他のファイルへの参照は **必ず public URL 化**(clone 不要)
- "See also" は **依存ではなく "もっと知りたい人へ" のヒント**
- 任意の 1 skill だけインストールして使っても、他をインストールした時と機能が変わらない

## 収録 skill(2026-05-10)

### libraries/

| skill(英語名 = canonical) | 検証バージョン | 用途 | JA 訳 |
|---|---|---|---|
| `react-flow-v12-setup` | 12.10.1 | React Flow v12 の最小設定 + カスタムノード + 永続化 + TS 型 | ✓ `-ja` |
| `zod-v4-schema-patterns` | 4.3.x | Zod v4 系の基本スキーマ / refinement / transform / discriminated union | ✓ `-ja` |
| `beautiful-mermaid-render-recipes` | 1.1.3 | beautiful-mermaid を Astro / Next.js / Node に組み込み、SVG / interactive editor 化する | ✓ `-ja` |

### techniques/

| skill(英語名 = canonical) | 用途 | JA 訳 |
|---|---|---|
| `mdx-shiki-code-rendering` | MDX のコードブロックを Shiki で「ファイル名タブ + dual テーマ + diff + 行ハイライト」する設定 | ✓ `-ja` |

## インストール

```bash
git clone https://github.com/tech-book-net/skills.git tech-book-net-skills
cd tech-book-net-skills

# デフォルト = 英語版を Claude + Gemini に symlink
bash install.sh

# 言語オプション
bash install.sh --lang=en          # 英語のみ(デフォルト)
bash install.sh --lang=ja          # 日本語のみ
bash install.sh --lang=both        # 英語 + 日本語

# agent オプション
bash install.sh claude
bash install.sh gemini --lang=ja

# カテゴリで絞る
bash install.sh --only=libraries
bash install.sh --only=techniques

# 動作確認のみ
bash install.sh --dry-run
```

`install.sh` は **symlink を作るだけ**(コピーはしない)。最新化は `git pull` だけで済みます。

### 個別 1 skill だけインストール

```bash
# 例: react-flow の英語 skill だけ Claude Code に入れる
git clone https://github.com/tech-book-net/skills.git
ln -sfn "$(pwd)/skills/libraries/react-flow-v12-setup" ~/.claude/skills/react-flow-v12-setup
```

### 個別に読む

`<category>/<skill-name>/SKILL.md` を直接読んで運用ルールとして参考にしても OK。各 SKILL.md は単独で完結したガイドです。

## ロードマップ

libraries/ に **ライブラリ × 実装 skill** を順次追加予定:

- forms: `react-hook-form-v7-setup`
- visualization: `recharts-v3-chart-recipes`, `tanstack-table-v8-patterns`, `react-virtuoso-v4-virtualization`, `react-leaflet-v5-map-basics`
- ui-interaction: `framer-motion-v12-animation-recipes`, `dnd-kit-v6-drag-patterns`
- data-utils: `date-fns-v4-immutable`, `papaparse-csv-streaming`, `marked-v17-markdown`, `uuid-v14-id-generation`
- data-platform: `duckdb-wasm-browser-analytics`, `grafeodb-wasm-graph-rag`

techniques/ には:

- `astro-content-collections-zod` — Astro Content Collection の Zod schema 設計
- `tailwind-v4-css-vars` — Tailwind v4 の `@theme` ブロックでテーマ管理
- `mdx-component-injection` — MDX に React/Astro コンポーネントを差し込む

各 skill は **対応する記事([labs.tech-book.net/articles/](https://labs.tech-book.net/articles/))とセット**で公開していく方針です。

## ライセンス

| 範囲 | ライセンス |
|---|---|
| SKILL.md(各 skill 本体テキスト) | [CC BY 4.0](./LICENSE-CONTENT)(クレジット: `tech-book.net Editorial`) |
| install.sh(インストールスクリプト) | [MIT](./LICENSE-MIT) |

## このスキル集が想定していないこと

- 個別企業の社内固有運用
- 記事の自動生成(SKILL.md は人間 / agent が記事を書く時の guideline であり、出力テンプレではない)
- アフィリエイト記事量産

## 関連

- 公開サイト: [labs.tech-book.net](https://labs.tech-book.net) — 各 skill のドキュメント表示
- 本拠地: [tech-book.net](https://www.tech-book.net) — 書籍カタログ
- 運営: [tech-book.net 編集部](https://www.tech-book.net/about)
- 関連: [tech-book-net/awesome-japanese-tech-books](https://github.com/tech-book-net/awesome-japanese-tech-books) — 編集部キュレーションの awesome リスト
