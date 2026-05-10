---
name: react-flow-v12-setup-en
description: Implementation skill for React Flow v12 (@xyflow/react) — minimal setup, custom nodes with handles, programmatic add/remove, localStorage persistence, TypeScript types, and the most common stumbles. Use this when coding any React node-based UI (workflow editor, mindmap, ER diagram, DAG editor) with @xyflow/react v12. Verified version 12.10.1 on 2026-05-09.
---

# React Flow v12 (@xyflow/react) Implementation Skill

> **Verified**: `@xyflow/react@12.10.1`
> **Date**: 2026-05-09
> **Target**: React 19 + TypeScript projects using `@xyflow/react`

Node-based UI patterns (workflow editors, mindmaps, ER diagrams, DAG editors) in React.

## Three things to check before you write any code

1. **Container needs explicit `width` and `height`**, otherwise nothing renders (treated as 0px). Use `100vh` or a fixed parent height.
2. **You must import `@xyflow/react/dist/style.css`**. Without it, handles (connection points) are invisible.
3. **Node `id` must be a string**. Passing numbers or `undefined` causes silent bugs. Stringify explicitly via `crypto.randomUUID()` or similar.

## Minimum sample (copy-paste runnable)

```tsx
import {
  ReactFlow,
  ReactFlowProvider,
  useNodesState,
  useEdgesState,
  Controls,
  Background,
} from "@xyflow/react";
import "@xyflow/react/dist/style.css";

const initialNodes = [
  { id: "1", position: { x: 0, y: 0 }, data: { label: "Input" } },
  { id: "2", position: { x: 200, y: 100 }, data: { label: "Process" } },
];

function FlowInner() {
  const [nodes, , onNodesChange] = useNodesState(initialNodes);
  const [edges, , onEdgesChange] = useEdgesState([]);

  return (
    <div style={{ width: "100vw", height: "100vh" }}>
      <ReactFlow
        nodes={nodes}
        edges={edges}
        onNodesChange={onNodesChange}
        onEdgesChange={onEdgesChange}
        fitView
      >
        <Controls />
        <Background />
      </ReactFlow>
    </div>
  );
}

export default function Flow() {
  return (
    <ReactFlowProvider>
      <FlowInner />
    </ReactFlowProvider>
  );
}
```

Always wrap with `ReactFlowProvider`. You'll want `useReactFlow()` later — make this a habit.

## Custom node with handles

```tsx
import { Handle, Position, type NodeProps } from "@xyflow/react";

type MyData = { label: string; status: "ok" | "warn" | "ng" };

export function MyNode({ data }: NodeProps<MyData>) {
  return (
    <div className="rounded border p-2 bg-white">
      <Handle type="target" position={Position.Top} />
      <strong>{data.label}</strong>
      <span data-status={data.status}>{data.status}</span>
      <Handle type="source" position={Position.Bottom} />
    </div>
  );
}

const nodeTypes = { my: MyNode };

// <ReactFlow nodeTypes={nodeTypes} ... />
```

**`nodeTypes` is implicitly memo-dependent**. Define it outside the component. Creating `{}` inline on every render causes a re-render loop.

## Programmatic add / remove

```tsx
import { useReactFlow } from "@xyflow/react";

function ToolBar() {
  const { addNodes, deleteElements, getNodes } = useReactFlow();

  const add = () =>
    addNodes({
      id: crypto.randomUUID(),
      position: { x: Math.random() * 400, y: Math.random() * 400 },
      data: { label: "new" },
    });

  const removeSelected = () => {
    const selected = getNodes().filter((n) => n.selected);
    deleteElements({ nodes: selected });
  };

  return (
    <>
      <button onClick={add}>Add</button>
      <button onClick={removeSelected}>Delete selected</button>
    </>
  );
}
```

`useReactFlow()` only works inside `ReactFlowProvider`. Calling outside the provider fails silently.

## localStorage persistence

```tsx
const { toObject } = useReactFlow();

const onSave = useCallback(() => {
  localStorage.setItem("my-flow", JSON.stringify(toObject()));
}, [toObject]);

const onRestore = useCallback(() => {
  const raw = localStorage.getItem("my-flow");
  if (!raw) return;
  const flow = JSON.parse(raw);
  setNodes(flow.nodes ?? []);
  setEdges(flow.edges ?? []);
  setViewport(flow.viewport);
}, [setNodes, setEdges, setViewport]);
```

`toObject()` includes the viewport. Without `setViewport(flow.viewport)`, the camera position isn't restored.

## TypeScript

`Node` / `Edge` are generic — narrow the `data` shape:

```ts
import type { Node, Edge } from "@xyflow/react";

type StepData = { label: string; status: "ok" | "warn" | "ng" };
type StepNode = Node<StepData, "step">;
type FlowEdge = Edge;

const initialNodes: StepNode[] = [
  { id: "1", type: "step", position: { x: 0, y: 0 }, data: { label: "...", status: "ok" } },
];
```

Pinning the second generic (`type: "step"`) ties `nodeTypes.step` to a component that receives `NodeProps<StepData>`.

## Version traps (easy to grab stale info)

- The pre-v12 package was **`reactflow`** — completely separate from `@xyflow/react`. Older tutorials use the old import path.
- v11's `reactflow/dist/style.css` is a different path.
- `useStore` was redesigned in v12. Copying v11 code often fails to run.

When searching, **filter on `@xyflow/react`** (just "reactflow" surfaces v11 noise).

## Performance

| Node count | Feel | Mitigation |
|---|---|---|
| up to a few hundred | smooth | defaults are fine |
| thousands | sluggish on interaction | enable `onlyRenderVisibleElements`, memoize node components |
| 10k+ | painful | consider Cytoscape / Sigma instead, or a virtualization layer |

Mutating `data` doesn't re-render (same reference). **Always create a new object** (`{ ...prev, label: "new" }`).

## Where it fits, where it doesn't

- **Fits**: workflow editors, ER diagrams, dataflow UI, configuration UI, mindmaps
- **Doesn't fit**: 10k+ node visualization, purely static diagrams (Mermaid is enough), heavy graph computation (pair with d3-force)

## See also (optional — this skill is self-contained)

This skill is React Flow-specific and stands on its own. If you're writing an article about it, see the public editorial principles in this repo at `src/content/methodology/01-editorial-principles`.

Japanese translation available as `react-flow-v12-setup-ja`.

## References

- Official docs: https://reactflow.dev
- npm: `@xyflow/react`
- GitHub: https://github.com/xyflow/xyflow
