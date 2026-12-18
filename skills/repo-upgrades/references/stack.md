# The shapes

Canonical file shapes, lifted from `@resume/builder` and `@emeline/dashboard`. Match these exactly — the value is that every repo looks the same.

## Pages — `page.tsx` is a re-export, nothing else

The route file carries routing concerns only (metadata, `params`); the component lives in `components/pages/`.

```tsx
// app/(app)/nodes/page.tsx
import type { Metadata } from "next";

export const metadata: Metadata = { title: "Nodes" };

export { NodesPage as default } from "~/components/pages/nodes-page";
```

With no metadata it collapses to one line:

```tsx
export { DashboardPage as default } from "~/components/pages/dashboard-page";
```

File names are kebab-case and **the export name is the filename in PascalCase** — `dashboard-page.tsx` exports `DashboardPage`, `node-graph.tsx` exports `NodeGraph`. A file called `*-page.tsx` whose export is `Dashboard` is wrong; so is `page.tsx` content living in a file named after the old router. `layout.tsx`, `loading.tsx` and `error.tsx` follow the same rule when they hold real markup.

## Imports — `~/` always

`tsconfig.json` sets `"paths": { "~/*": ["./*"] }`. Never `@/`, and **never a parent-relative import** — not `../../lib/x`, not a single `../ui/card`. Cross-workspace imports use the package name (`@scope/schemas`).

Don't leave this to review; make Biome enforce it as soon as the alias exists:

```json
"style": {
  "noRestrictedImports": {
    "level": "error",
    "options": {
      "patterns": [
        {
          "group": ["../**"],
          "message": "Use the ~/ alias instead of a parent-relative import."
        }
      ]
    }
  }
}
```

(Verified on Biome 2.6.9: flags `../lib/a` and `../../deep/b`, leaves `~/lib/c` and `./sibling` alone.)

## mrpc data layer

```
data/
├── index.ts           # init<Context>() + the shared procedures
├── routes/
│   ├── index.ts       # appRouter — "server-only" at the top
│   └── *.router.ts
├── rpc.client.ts      # createClient — browser
└── rpc.server.ts      # createCaller — server components
```

`data/index.ts` — the guard is the floor, not an opt-in:

```ts
import type { AsyncReturnType } from "@mckio/utils";
import { init, RPCError } from "@mrpc/core";
import type { auth } from "~/lib/auth";

type Session = AsyncReturnType<typeof auth.api.getSession>;

export type Context = { session: Session };

const base = init<Context>();

export const authedProcedure = base.use(({ context, next }) => {
	if (!context.session) throw new RPCError("UNAUTHORIZED");

	return next();
});
```

A router — `.input()` with zod, handler returns plain data:

```ts
import { z } from "zod";
import { authedProcedure } from "~/data";

export const nodesRouter = {
	list: authedProcedure.handler(({ context }) => api.nodes.list(context)),
	create: authedProcedure
		.input(z.object({ label: z.string().min(1) }))
		.handler(({ input }) => api.nodes.create(input)),
};
```

`routes/index.ts` exports `appRouter`, `AppRouter` and `RouterOutputs` (`InferRouterOutputs<AppRouter>`) — components type their props off `RouterOutputs`, never a hand-written duplicate.

Both clients are annotated `RouterClient<typeof appRouter>`, which is what stops the two transports drifting. The app's `package.json` maps a `#rpc` import so call sites don't pick the wrong one:

```json
"imports": {
  "#rpc": {
    "types": "./data/rpc.client.ts",
    "react-server": "./data/rpc.server.ts",
    "import": "./data/rpc.client.ts"
  }
}
```

Served from `app/api/rpc/[[...rest]]/route.ts` via `createFetchHandler(appRouter, { prefix: "/api/rpc", context, onError })`.

### Wrapping an existing non-TS backend

The mrpc handler is the only place that knows the upstream exists. One `ofetch` instance, created once:

```ts
// lib/api.ts
import { ofetch } from "ofetch";
import { env } from "~/lib/env";

export const api = ofetch.create({
	baseURL: env.API_URL,
	retry: 1,
});
```

Per-call auth goes through `headers`, and every call is wrapped so a 500 upstream becomes a typed `RPCError`, never a leaked stack trace.

## tryCatch — the tuple, at every boundary

```ts
import { tryCatch } from "@mckio/utils";

const [data, error] = await tryCatch(api("/nodes"));

if (error) throw new RPCError("INTERNAL_SERVER_ERROR");
```

Fallible boundaries: network, DB, `JSON.parse`, file I/O, anything third-party. `AsyncReturnType<typeof fn>` instead of `Awaited<ReturnType<typeof fn>>`.

## Server-first — the default is a server component

**Anything that can render on the server does.** An old client-side app turns every fetch into a hook; that is the thing being migrated away from, not a shape to preserve. Porting a `useEffect` fetch or a `useQuery` into a Next app usually means **deleting** it and `await`ing the data in the component instead.

A client component is justified by **interactivity**, not by data: event handlers, form state, a chart that needs the DOM, anything touching `window`. When one is needed, push `"use client"` as far down the tree as it goes — a leaf button, not the page.

So TanStack Query is for the narrow case that is left: **mutations**, and data that genuinely lives client-side (polling, optimistic UI, infinite scroll). After a mutation against a server-rendered list, call `router.refresh()` rather than keeping a parallel client cache of data the server already owns.

Fetches inside one server component run in **parallel**, never as sequential awaits:

```ts
const [nodes, edges] = await Promise.all([rpc.nodes.list(), rpc.edges.list()]);
```

## Unsuspended / Suspense / Skeleton

The house pattern for every server component that awaits. It keeps the loading state **next to the thing that loads**, so a slow query degrades into a placeholder of exactly the right shape instead of blocking the page.

Three exports from one file, and the naming is load-bearing:

```tsx
// components/pages/nodes-page.tsx
import { Suspense } from "react";
import { rpc } from "#rpc";
import { PageHeader, PageHeaderSkeleton } from "~/components/ui/page-header";
import { NodeGraph, NodeGraphSkeleton } from "~/components/node-graph";

export const NodesPageSkeleton = () => (
	<main className="space-y-6">
		<PageHeaderSkeleton title="Nodes" description="Every node in the graph." />
		<NodeGraphSkeleton />
	</main>
);

const UnsuspendedNodesPage = async () => {
	const [nodes, edges] = await Promise.all([
		rpc.nodes.list(),
		rpc.edges.list(),
	]);

	return (
		<main className="space-y-6">
			<PageHeader title="Nodes" description="Every node in the graph." />
			<NodeGraph nodes={nodes} edges={edges} />
		</main>
	);
};

export const NodesPage: typeof UnsuspendedNodesPage = () => (
	<Suspense fallback={<NodesPageSkeleton />}>
		<UnsuspendedNodesPage />
	</Suspense>
);
```

- `UnsuspendedXPage` is **private** — it does the awaiting and is never imported elsewhere.
- `XPage` is the export, and annotating it `typeof UnsuspendedXPage` means the wrapper's props can never drift from the component it wraps. Don't retype the props by hand.
- `XPageSkeleton` is **exported**, so a parent route or a sibling can reuse it.
- Metadata rides along as `generateXPageMetadata`, and `page.tsx` re-exports both:

  ```tsx
  export {
    NodesPage as default,
    generateNodesPageMetadata as generateMetadata,
  } from "~/components/pages/nodes-page";
  ```

The same triple applies to **any** awaiting server component, not just pages — see `sign-out-button.tsx` in the dashboard.

### Skeletons come in pairs

A component that fetches exports `X` and `XSkeleton` **from the same file**, so they can't fall out of sync. The `Skeleton` primitive renders the real children _invisibly_ (`*:invisible` plus `aria-hidden`) and pulses over them, which means the placeholder inherits the exact dimensions of the content it stands in for — no guessed heights:

```tsx
<Skeleton fitContent>
	<h1 className="text-2xl font-semibold tracking-tight">{title}</h1>
</Skeleton>;
```

`fitContent` hugs the content; otherwise it fills the width. Pass `className="h-64 w-full"` for a block with no text to measure. Copy the primitive from `@emeline/dashboard` (`components/ui/skeleton.tsx`) — it is ~40 lines and takes `height`, `width`, `absolute`, `fitContent` and `as`.

## Queries and mutations

Hooks live in `hooks/useXxx.ts`, are `"use client"`, and wrap `useQuery`/`useMutation` around `rpc.*`. Keys come from `lib/constants.ts`:

```ts
"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { rpc } from "#rpc";
import { NODES_QUERY_KEY } from "~/lib/constants";

export const useCreateNode = () => {
	const queryClient = useQueryClient();

	return useMutation({
		mutationFn: (input: { label: string }) => rpc.nodes.create(input),
		onSuccess: () =>
			queryClient.invalidateQueries({ queryKey: [NODES_QUERY_KEY] }),
		onError: () => toast.error("Could not create the node"),
	});
};
```

When the list is rendered by a server component, `router.refresh()` replaces the invalidation — don't keep a parallel client cache for data the server already owns.

## Jotai

Module-level atom plus a thin hook. No store object, no slices, no `create()`.

```ts
import { atom, useAtom } from "jotai";

const sidebarAtom = atom<string | null>(null);

export const useSidebar = () => {
	const [openId, setOpenId] = useAtom(sidebarAtom);

	return { openId, setOpenId };
};
```

`<Provider>` from jotai goes in `app/providers.tsx`, inside `QueryClientProvider`:

```tsx
"use client";

export const Providers = ({ children }: PropsWithChildren) => {
	const [queryClient] = useState(
		() =>
			new QueryClient({
				defaultOptions: {
					queries: { staleTime: 30_000, refetchOnWindowFocus: false },
				},
			}),
	);

	return (
		<QueryClientProvider client={queryClient}>
			<ThemeProvider attribute="class" defaultTheme="system" enableSystem>
				<Provider>{children}</Provider>
			</ThemeProvider>
		</QueryClientProvider>
	);
};
```

## env

`lib/env.ts` is the only file that reads `process.env`, and it replaces `.env.example` — **don't write one**. The zod schema plus `.describe()` on every var already documents what the app needs, and a separate example file is a second copy that drifts. Every var gets a `.describe()` — it is the documentation.

```ts
import { createEnv } from "@t3-oss/env-core";
import { z } from "zod";

export const env = createEnv({
	server: {
		API_URL: z.url().describe("Origin of the API this app talks to"),
	},
	runtimeEnv: process.env,
	emptyStringAsUndefined: true,
});
```

Every var must also be listed in that app's `env` array in `turbo.json`, for both `build` and `dev`, or Turbo caches a build without it.

The values come from Doppler, never from a committed file. Each workspace that needs secrets carries the script:

```json
"env:pull": "mckio env:pull --doppler-project=<project> --out .env.local"
```

`bun run env:pull` pulls `prd`; a bare flag picks another config (`--dev`, `--stg`). The write is atomic and `0600`, so a failed pull leaves the existing file alone.

## Logging

One logger per app, in `lib/logger.ts`:

```ts
import { createLogger } from "@mckio/utils/logger";

export const logger = createLogger({ service: "web" });
```

```ts
import { logger } from "~/lib/logger";

const [user, error] = await tryCatch(getUser(id));

if (error) {
	logger.error("failed to load user", { id, error });
	throw new RPCError("INTERNAL_SERVER_ERROR", "Could not load user");
}
```

`createLogger` emits one JSON object per line on `console` — `{"level","message","time",…context}` — which is what a collector parses and what stays readable in a terminal. It is a separate entry point (`@mckio/utils/logger`, not the root) so a client bundle importing `tryCatch` never picks it up.

`child()` carries bindings down a request, so each line already says which request it came from:

```ts
const log = logger.child({ requestId });
```

The level resolves from `LOG_LEVEL`, then `NODE_ENV` — `info` in production, `debug` everywhere else. Nothing to configure per environment.

Server code only. A client component logs nothing: the browser console is not a collector, and `console.log` left in a client component is dead weight the removal pass deletes.

## SEO

```ts
// lib/seo.ts
import { createSeo } from "@mckio/next/seo";

export const seo = createSeo({
	baseUrl: getBaseUrl(),
	siteName: "Node Editor",
	locales: ["en"],
	defaultLocale: "en",
	titleTemplate: "%s · Node Editor",
	index: true,
});
```

`index` defaults to **false** — a private dashboard stays `noindex`; a public site must opt in explicitly. `seo.buildMetadata()` feeds `generateMetadata`, `seo.buildSitemap()` feeds `app/sitemap.ts`, `seo.buildRobots()` feeds `app/robots.ts`.

## Scripts

The dev script always runs HTTPS locally:

```json
"dev": "NODE_TLS_REJECT_UNAUTHORIZED=0 next dev --experimental-https"
```

Secure cookies, OAuth callbacks and anything else that behaves differently over TLS then match production. The `NODE_TLS_REJECT_UNAUTHORIZED=0` is what lets server-side fetches trust the self-signed certificate Next generates.

## next.config.ts

```ts
import { fileURLToPath } from "node:url";
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
	// The workspace root, so tracing picks up the hoisted node_modules.
	outputFileTracingRoot: fileURLToPath(new URL("../../", import.meta.url)),
};

export default nextConfig;
```

`outputFileTracingRoot` is not optional in a monorepo — without it Vercel ships a build missing the workspace packages.

## Tailwind v4 (when chosen)

Tokens live in `packages/ui/src/tokens.css` as a `@theme` block so every app imports the same ones. v4 is CSS-first: no `tailwind.config.ts`, no `postcss.config.js` content array. Three traps, all silent:

- `w-[--x]` is v3 syntax — v4 wants `w-(--x)`.
- `text-[var(--x)]` compiles as a _color_; a size needs `text-[length:var(--x)]`.
- If the `@theme` wipes a scale (`--color-*: initial`), Tailwind's own names stop generating — `bg-red-500` produces nothing at all.

## tryCatch returns a Promise — always

`tryCatch` is typed `(promiseOrFn) => Promise<readonly [T, null] | readonly [null, E]>`, so it needs an `await` **even when the thing it wraps is synchronous**:

```ts
const [claims, error] = await tryCatch(() => JSON.parse(raw));
```

Without the `await` the destructure fails with `Type 'Promise<...>' must have a '[Symbol.iterator]()' method`, which reads like a tuple problem and isn't.

## The mrpc wire format

The HTTP client posts to `${url}/${path.join("/")}` — so `rpc.auth.login(input)` is `POST /api/rpc/auth/login` — and the body is the input wrapped by `encode()`, i.e. `{"json": { … }}`, not the bare object. Worth knowing when testing a procedure with curl:

```bash
curl -X POST http://localhost:3000/api/rpc/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"json":{"username":"admin","password":"admin"}}'
```

A bare `{…}` body comes back as a zod `Required` error on an empty path, which looks like a schema bug rather than an envelope problem.

## Comments — don't

**Mathias does not want comments in his code.** The philosophy is that readable code doesn't need them: if a block needs explaining, the fix is a clearer name or a smaller function, not a sentence above it. Default to **zero** comments — no file headers, no section banners, no JSDoc on ordinary functions, no "// the guard is the floor" asides.

That includes the explanatory kind that feels helpful. A rationale comment is still a comment; put the reasoning in the commit message or the README, where it doesn't rot next to the code.

The only comments that survive: a genuine `// biome-ignore` / `@ts-expect-error` directive, or a `/** … */` block on a **published package's** public API where it becomes editor hover docs.
