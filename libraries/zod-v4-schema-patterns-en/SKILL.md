---
name: zod-v4-schema-patterns-en
description: Implementation skill for Zod v4 — covers schema basics, refinements, transforms, discriminated unions, type inference, error handling, and common stumbles. Use this when writing runtime validation at type boundaries (API input, form, env vars, DB rows, LLM output) in TypeScript projects. Verified zod@4.3.x on 2026-05-09.
---

# Zod v4 Schema Patterns Skill

> **Verified**: `zod@4.3.x`
> **Date**: 2026-05-09
> **Target**: TypeScript projects using runtime validation + type inference at boundaries

Zod is the runtime validator for **type boundaries** (API input, forms, env, DB rows, LLM output, etc.).
TypeScript's types only exist at build time, so when external data crosses your boundary you need runtime checks.

## Three things to nail down up front

1. **`parse()` throws; `safeParse()` returns a Result**. Use `safeParse()` everywhere except when throwing is acceptable in context (top of an API handler).
2. **`z.infer<typeof schema>` goes after the schema definition**. Don't bother with `as const` — Zod retains its types intrinsically.
3. **`.optional()` vs `.nullable()` vs `.default()` are distinct**. Mixing them up causes parse failures (details below).

## Basic schemas (seven types)

```ts
import { z } from "zod";

const Email = z.string().email();
const Age = z.number().int().min(0).max(150);
const Url = z.string().url();
const NonEmpty = z.string().min(1);
const Iso8601 = z.string().datetime();
const Uuid = z.string().uuid();
const Enum = z.enum(["draft", "published", "archived"]);
```

`Enum` infers as a union (`"draft" | "published" | "archived"`); you can also retrieve `.options` as an array.

## Objects and partial specification

```ts
const User = z.object({
  id: z.string().uuid(),
  email: z.string().email(),
  age: z.number().int().min(0),
  bio: z.string().optional(),         // missing or string
  nickname: z.string().nullable(),    // null or string
  status: z.enum(["active", "banned"]).default("active"),
});

type User = z.infer<typeof User>;
// { id: string; email: string; age: number; bio?: string;
//   nickname: string | null; status: "active" | "banned" }
```

**Choosing among `.optional()`, `.nullable()`, `.default()`**:

| Method | Input accepts | Output type | When to use |
|---|---|---|---|
| `.optional()` | undefined | `T \| undefined` | Key may be missing |
| `.nullable()` | null | `T \| null` | Key is always present, null is allowed |
| `.default(v)` | undefined | `T` (always present) | Fill in default when missing |

Distinguishing "null" from "missing key" matters in practice (more in GraphQL than REST).

## Refinements (cross-field validation)

Use `refine` for constraints that span multiple fields.

```ts
const PasswordChange = z.object({
  current: z.string(),
  next: z.string().min(8),
  confirm: z.string(),
}).refine((data) => data.next === data.confirm, {
  message: "Confirmation password does not match",
  path: ["confirm"],  // attach the error to "confirm"
}).refine((data) => data.current !== data.next, {
  message: "New password must differ from current",
  path: ["next"],
});
```

Specifying `path` helps tie errors to specific form fields (effective with `react-hook-form` resolvers).

## Transforms (validate and convert)

Zod **transforms**, not just validates. Input and output types can differ:

```ts
const StringNumber = z.string().regex(/^\d+$/).transform((s) => Number(s));

type Input = z.input<typeof StringNumber>;   // string
type Output = z.output<typeof StringNumber>; // number
type Default = z.infer<typeof StringNumber>; // number (infer = output)
```

Common when parsing URL query parameters (all strings) into numbers or booleans.

## Discriminated unions (tagged unions)

Useful for events, messages, and response types.

```ts
const Event = z.discriminatedUnion("type", [
  z.object({ type: z.literal("click"), x: z.number(), y: z.number() }),
  z.object({ type: z.literal("scroll"), top: z.number() }),
  z.object({ type: z.literal("close"), reason: z.string() }),
]);

type Event = z.infer<typeof Event>;

// Type narrowing on the discriminator works
function handle(e: Event) {
  switch (e.type) {
    case "click":  return [e.x, e.y];   // x / y narrow to number
    case "scroll": return e.top;
    case "close":  return e.reason;
  }
}
```

A regular `z.union()` works too, but **`discriminatedUnion` produces clearer error messages and parses faster** when a discriminator is fixed.

## Error handling (safeParse)

```ts
const result = User.safeParse(input);

if (!result.success) {
  for (const issue of result.error.issues) {
    console.error(issue.path.join("."), issue.message);
  }
  return { ok: false, errors: result.error.issues };
}

const user = result.data;  // narrowed to User
```

`safeParse()` returns **`{ success: true, data } | { success: false, error }`** without throwing — safe at any boundary.

## Environment variables schema

```ts
const Env = z.object({
  NODE_ENV: z.enum(["development", "test", "production"]),
  DATABASE_URL: z.string().url(),
  PORT: z.coerce.number().int().min(1).max(65535).default(3000),
  REDIS_URL: z.string().url().optional(),
});

export const env = Env.parse(process.env);
```

`z.coerce.number()` runs a string → number conversion **first**. Env vars arrive as strings, making this useful. Run `Env.parse(process.env)` at app startup to fail-fast.

## Common stumbles

- **`.partial()` is shallow** — for nested objects use `.deepPartial()` or manual rewrites
- **Forgot `.passthrough()`, lost extra keys** — by default Zod strips. Use `.passthrough()` to keep, or `.strict()` to fail on extras
- **`z.coerce.boolean()` treats `"false"` as truthy** (any non-empty string is truthy). Parse boolean strings with `z.enum(["true", "false"]).transform(v => v === "true")` instead
- **Recursive schemas need `z.lazy()`** — for self-references (`children: Tree.array()`), wrap with `z.lazy(() => Tree)`
- **Type inference can get slow** — deeply nested schemas slow down the IDE. **Split into smaller pieces** and combine via `.extend()`

## Performance and applicability

- **API boundaries / forms / env**: Zod fits well. Type inference + runtime checks combined
- **Hot paths over millions of records**: Zod's `parse` can become a bottleneck. Consider sampling validation or AOT-compiled validators (typia, valibot)
- **OpenAPI / JSON Schema generation**: Not native to Zod. Use `zod-to-json-schema`, or pick a JSON-Schema-first library (ajv)

## Where it fits, where it doesn't

- **Fits**: All TypeScript type boundaries, form validation (with react-hook-form), env validation, structured LLM output validation
- **Doesn't fit**: Sub-millisecond hot paths, runtimes other than Node (Deno/Bun work), environments where JSON Schema is canonical

## See also (optional — this skill is self-contained)

This skill is Zod-specific and stands on its own. Adjacent skills if you publish about it:

See `src/content/methodology/01-editorial-principles` in this repo for public editorial conventions.

Japanese translation available as `zod-v4-schema-patterns-ja`.

## References

- Official docs: https://zod.dev
- npm: `zod`
- Major ecosystem: react-hook-form, Astro Content Collection, tRPC, next-safe-action
