---
name: beautiful-mermaid-render-recipes-en
description: Implementation skill for beautiful-mermaid (zero-dependency, DOM-free Mermaid SVG renderer) — covers Astro/Next.js/Node integration, static SVG embedding, interactive editor, layout direction/sizing/subgraphs, supported diagram types, and common stumbles. Use when rendering Mermaid in TypeScript projects without the heavyweight official mermaid package. Verified 1.1.3 on 2026-05-09.
---

# beautiful-mermaid Implementation Skill

> **Verified**: `beautiful-mermaid@1.1.3`
> **Date**: 2026-05-09
> **Target**: Rendering Mermaid syntax to SVG at build time or runtime

`beautiful-mermaid` renders Mermaid syntax → SVG/ASCII **synchronously**, with **zero dependencies** and **no DOM access**.
Unlike the official `mermaid` package, it works in Node / Bun / Deno / browsers without setup. Perfect for Astro build-time diagram generation.

## Three things to know up front

1. **Different from the official `mermaid` package** — search results often mix the two
2. **Limited diagram support (v1.x)**: flowchart / sequence / class / ER work; gantt / mindmap / journey don't
3. **Theme customization is limited** — `%%{init: {...}}%%` directives aren't supported in v1

## Minimum sample

```ts
import { renderMermaidSVG } from "beautiful-mermaid";

const code = `graph TD
  A[Start] --> B{Decision}
  B -->|Yes| C[Path A]
  B -->|No| D[Path B]`;

const svg = renderMermaidSVG(code);    // SVG string
const ascii = render(code, { format: "ascii" }); // ASCII art string
```

`render()` is synchronous and returns a string. No setup needed in either Node or browser.

## Astro component (build-time SVG)

```astro title="src/components/Mermaid.astro"
---
import { renderMermaidSVG } from "beautiful-mermaid";

interface Props {
  code: string;
  caption?: string;
  maxWidth?: string;
}
const { code, caption, maxWidth = "100%" } = Astro.props;

let svg = "";
let error: string | null = null;
try {
  svg = renderMermaidSVG(code);
} catch (e) {
  error = (e as Error).message;
}
---

<figure>
  <div style={`max-width: ${maxWidth}; overflow-x: auto`}>
    {error ? <pre>{error}</pre> : <div set:html={svg} />}
  </div>
  {caption && <figcaption>{caption}</figcaption>}
</figure>
```

Use it in MDX as `<Mermaid code={...} />`.

## React Island (runtime interactive editor)

```tsx title="src/components/MermaidEditor.tsx (excerpt)"
import { useMemo, useRef, useEffect, useState } from "react";
import { renderMermaidSVG } from "beautiful-mermaid";

export function MermaidEditor() {
  const [code, setCode] = useState("graph TD\n  A --> B");
  const containerRef = useRef<HTMLDivElement>(null);

  const svg = useMemo(() => {
    try { return renderMermaidSVG(code); } catch { return ""; }
  }, [code]);

  useEffect(() => {
    if (containerRef.current) containerRef.current.innerHTML = svg;
  }, [svg]);

  return (
    <div className="grid md:grid-cols-2">
      <textarea value={code} onChange={(e) => setCode(e.target.value)} />
      <div ref={containerRef} />
    </div>
  );
}
```

In Astro, hydrate via `<MermaidEditor client:load />`. Drops into MDX articles directly.

## Layout adjustments

### Direction

```
graph TD    # Top-Down
graph LR    # Left-Right (good for wide graphs)
graph BT
graph RL
```

### Subgraph (clustering)

```
graph TD
  subgraph Public
    A[/articles/]
    B[/skills/]
  end
  subgraph Private
    C[(editorial-skills)]
  end
  A -.-> C
```

### Node shapes

| Syntax | Shape | Use |
|---|---|---|
| `A[text]` | rounded rectangle | generic step |
| `A(text)` | ellipse | start/end |
| `A{text}` | diamond | decision |
| `A[(text)]` | cylinder | data store |
| `A>text]` | flag | output/report |

### Edge styles

```
A --> B    # arrow
A -.-> B   # dotted arrow
A ==> B    # thick arrow
A -- label --> B
```

## Supported diagram types (v1.x)

| Type | Supported | Notes |
|---|---|---|
| flowchart (`graph`) | ✅ | Direction, subgraph, all node shapes |
| sequenceDiagram | ✅ | participant, ->>, -->>, activate/deactivate |
| classDiagram | ✅ | Classes + relationships |
| erDiagram | ✅ | Entities + relations |
| stateDiagram | ⚠ | Limited |
| gantt | ❌ | Not supported as of v1.1.x |
| mindmap | ❌ | Same |
| journey | ❌ | Same |

For full coverage, the official `mermaid` package in browser is the alternative — at the cost of bundle size and runtime overhead.

## Common stumbles

- **Use template literals (`` ` ``) when passing code from JSX** — avoids confusion with `{}`
- **Labels containing `<` are auto-escaped** — no need to manually replace with `&lt;`
- **Wrap `render()` in try/catch** — show parse errors as `<pre>{error}</pre>` so users see the bad syntax during editing
- **Large diagrams slow build** — 5 nodes × 10 figures is comfortable; beyond that, split
- **Size control via CSS** — apply `svg { max-width: 100%; height: auto }`
- **Dark mode** — SVG fill colors are baked in; use CSS `filter: invert(1) hue-rotate(180deg)` as a hack, or switch to official `mermaid` for theme support

## Choosing a diagram type

| Subject | Recommended type |
|---|---|
| Process / business flow / branching | flowchart (graph) |
| API call order / protocols | sequenceDiagram |
| Domain model / class hierarchy | classDiagram |
| DB schema / entity relations | erDiagram |
| State transitions | stateDiagram (limited) |

When in doubt, start with flowchart, then switch type if abstraction doesn't fit.

## Where it fits, where it doesn't

- **Fits**: Static-site article diagrams (Astro / Next.js), Node scripts producing SVG, AI agent diagram output
- **Doesn't fit**: gantt / mindmap / journey scenarios → use official `mermaid` in browser
- **Doesn't fit**: Strict brand color/font theming → post-process SVG or pick another diagram lib

## See also (optional — this skill is self-contained)

Adjacent skills:

- `mdx-shiki-code-rendering-en` — Code blocks around the diagrams

Japanese version available as `beautiful-mermaid-render-recipes`.

## References

- npm: `beautiful-mermaid`
- GitHub: https://github.com/lukilabs/beautiful-mermaid
- Mermaid syntax: https://mermaid.js.org (beautiful-mermaid implements a subset)
