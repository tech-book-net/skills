---
name: mdx-shiki-code-rendering-en
description: Skill for rendering code blocks in MDX articles with Shiki — readable, diffable, with filename tabs. Covers dual themes (light/dark), filename tabs, line highlighting, diff display, language hints, and inline code. Use this when authoring MDX on Astro / Next.js / Docusaurus or any Shiki-based site. Verified shiki@1.x, Astro 6.x on 2026-05-09.
---

# MDX × Shiki Code Rendering Skill

> **Verified**: shiki@1.x / Astro 6.x Shiki integration / MDX v3
> **Date**: 2026-05-09
> **Target**: Authoring MDX with code blocks that are pleasant to read

Code blocks make up **half the surface area** of technical articles. Their look directly affects perceived credibility.
Shiki is the syntax highlighter VSCode itself uses, **TextMate grammar–based**, with high accuracy across languages.

## Three things to nail down up front

1. **Forgetting `shikiConfig.themes`** leaves you with grey blocks (no theme = no color)
2. **MDX `remark` plugins and `markdown` settings live on different paths** — in Astro 6, pass `shikiConfig` to `mdx({ shikiConfig })` separately
3. **Filename tab syntax differs across processors** (`title="..."` vs `:filename`)

## Dual theme (light / dark, automatic)

Astro 6 + MDX:

```js title="astro.config.mjs"
import mdx from "@astrojs/mdx";

export default defineConfig({
  integrations: [
    mdx({
      shikiConfig: {
        themes: {
          light: "github-light",
          dark: "github-dark",
        },
        wrap: true,
      },
    }),
  ],
  markdown: {
    shikiConfig: {
      themes: { light: "github-light", dark: "github-dark" },
      wrap: true,
    },
  },
});
```

Astro emits `<pre style="--shiki-light: #...; --shiki-dark: #...">` — the colors for both themes are baked in as CSS variables. Switch them based on `prefers-color-scheme`:

```css title="global.css"
@media (prefers-color-scheme: dark) {
  pre, code {
    color-scheme: dark;
  }
}
```

Astro overrides the variables with the dark scheme automatically when the user prefers dark. For class-based dark mode (`html.dark`), set `defaultColor: false` and write the swap yourself.

## Filename tab

```ts title="src/lib/db.ts"
import { sql } from "./client";
export async function findUser(id: string) {
  return sql`SELECT * FROM users WHERE id = ${id}`;
}
```

The example uses `title="src/lib/db.ts"` in the **info string** (after the language token, separated by a space). Astro / Next.js / Docusaurus all support this pattern.

An alternative `js:filename.js` (colon separator) exists, but **`title="..."` is more portable** in MDX v3-based sites.

## Line highlighting

Highlight specific lines (depends on a rehype plugin):

```js title="server.js" {3-5,8}
import express from "express";
const app = express();
app.use((req, res, next) => {     // highlighted (3-5)
  console.log(req.url);
  next();
});
app.get("/", (req, res) => res.send("ok"));
app.listen(3000);                  // highlighted (8)
```

Astro's stock MDX doesn't include line-highlighting syntax (you need a rehype plugin).
Practical choices: `rehype-pretty-code` or `expressive-code`. The latter has a dedicated Astro integration that bundles filename tabs, line highlighting, and diff support together.

## Diff display

```diff
- const result = await fetch(url);
+ const result = await fetch(url, { signal: controller.signal });
```

**Specify `diff` after the opening fence** and `+` / `-` lines colorize green / red.
For mixed-language diffs (e.g., diff-ts), use a derived grammar — support varies by processor.

## Inline code (highlighted)

Shiki can also highlight inline code:

```mdx
You can write `const x: number = 1` inline like {`const x: number = 1`}.
```

Astro's `<Code>` component is the deterministic option:

```astro
---
import { Code } from "astro:components";
---

<Code code="const x: number = 1" lang="ts" inline />
```

For articles heavy on inline code (API references), define a single dedicated component for consistency.

## Language hints (supported languages)

Shiki ships VSCode-compatible grammars. Common identifiers:

| Language | Specifier |
|---|---|
| TypeScript | `ts`, `typescript` |
| JSX/TSX | `tsx`, `jsx` |
| JSON | `json`, `jsonc` (with comments) |
| Shell | `sh`, `bash`, `zsh` |
| Env files | `dotenv` |
| Config | `toml`, `yaml`, `ini` |
| Diagrams | `mermaid` (rendering itself needs separate handling) |

Use `txt` or `text` to disable highlighting. Useful for output / logs.

## Common stumbles

- **Configuring only one of `mdx({ shikiConfig })` or `markdown.shikiConfig`** makes `.md` and `.mdx` look different — apply the same config to both
- **Changing the CSS variable prefix breaks Astro's dark mode swap** — keep `--shiki-`
- **Build slows on huge code blocks** — Shiki renders at build time. Excerpt + "full source at <link>" is better than pasting thousands of lines
- **Wrong language specifier silently falls back to plain text** — `js` and `javascript` work, but `javasc` produces grey output without error
- **Slight differences from VSCode's display** — VSCode sometimes layers extra grammars

## Recommended setup (Astro 6 MDX site)

```js title="astro.config.mjs"
import { defineConfig } from "astro/config";
import mdx from "@astrojs/mdx";

const shikiConfig = {
  themes: { light: "github-light", dark: "github-dark" },
  wrap: true,
};

export default defineConfig({
  integrations: [
    mdx({
      shikiConfig,
      // For line highlights / diffs, add expressive-code separately
    }),
  ],
  markdown: { shikiConfig },
});
```

For `expressive-code`, install `astro-expressive-code` and order it before `mdx()` per official docs.

## Where it fits, where it doesn't

- **Fits**: MDX/MD-based tech articles, documentation sites, blogs, books
- **Doesn't fit**: Runtime-generated code (LLM output) — Shiki/wasm in the browser is possible but adds bundle weight
- **Doesn't fit**: Massive code blocks (thousands of lines) — link or embed a Gist instead

## See also (optional — this skill is self-contained)

This skill is MDX × Shiki–specific and stands on its own. Adjacent topics:

See `src/content/methodology/01-editorial-principles` in this repo for public editorial conventions.

Japanese translation available as `mdx-shiki-code-rendering-ja`.

## References

- Shiki: https://shiki.style
- Astro Markdown configuration: https://docs.astro.build/en/guides/markdown-content/
- expressive-code: https://expressive-code.com
