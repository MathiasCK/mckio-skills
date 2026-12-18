# A Next.js app, end to end

What `mckio new next` emits, and the shapes to match when extending it. Names like `@scope/web` and the Dashboard/Users examples are placeholders — copy the structure, not the domain.

## Layout

```
apps/web/
├── src/
│   ├── app/              # route tree — page.tsx files are re-exports, nothing else
│   │   ├── layout.tsx
│   │   ├── providers.tsx
│   │   ├── globals.css
│   │   └── api/rpc/[[...rest]]/route.ts   # only with the mrpc data layer
│   ├── components/
│   │   ├── pages/        # the real page components
│   │   └── ui/           # shadcn primitives
│   ├── features/         # one folder per domain slice — where the app actually lives
│   ├── data/             # mrpc — only when the app has a data layer
│   ├── hooks/            # cross-feature useXxx.ts
│   ├── lib/              # env.ts, seo.ts, constants.ts, utils.ts
│   └── styles/
├── next.config.ts
├── postcss.config.ts     # Tailwind only
├── components.json       # shadcn only
├── tsconfig.json
└── package.json
```

`~/*` maps to `./src/*`. **`features/` is where the app lives**: one folder per domain slice holding its own components, `hooks.ts`, `types.ts`, `config.ts` behind an `index.ts` barrel. A feature reaches into `components/`, `lib/` and `hooks/`, never into another feature. `components/` holds only genuinely shared UI. Folder names are kebab-case.

## package.json

```json
{
	"name": "@<scope>/web",
	"private": true,
	"version": "0.0.0",
	"type": "module",
	"description": "<one concrete sentence — it becomes the README's first line>",
	"scripts": {
		"dev": "NODE_TLS_REJECT_UNAUTHORIZED=0 next dev --experimental-https",
		"build": "next build",
		"start": "next start",
		"typecheck": "tsc --noEmit"
	}
}
```

The dev script always runs HTTPS locally, so secure cookies, OAuth callbacks and anything else that behaves differently over TLS match production. `NODE_TLS_REJECT_UNAUTHORIZED=0` is what lets server-side fetches trust the certificate Next generates.

With the mrpc data layer, add the `#rpc` condition — this is what makes the same `import { rpc } from "#rpc"` resolve to an in-process caller on the server and an HTTP client in the browser:

```json
"imports": {
	"#rpc": {
		"types": "./src/data/rpc.client.ts",
		"react-server": "./src/data/rpc.server.ts",
		"import": "./src/data/rpc.client.ts"
	}
}
```

## tsconfig.json

```json
{
	"extends": "../../tsconfig.base.json",
	"compilerOptions": {
		"target": "ES2022",
		"lib": ["dom", "dom.iterable", "ES2022"],
		"allowJs": true,
		"noEmit": true,
		"jsx": "preserve",
		"incremental": true,
		"noUnusedLocals": true,
		"noUnusedParameters": true,
		"noFallthroughCasesInSwitch": true,
		"plugins": [{ "name": "next" }],
		"paths": { "~/*": ["./src/*"] }
	},
	"include": [
		"next-env.d.ts",
		"**/*.ts",
		"**/*.tsx",
		".next/types/**/*.ts",
		".next/dev/types/**/*.ts"
	],
	"exclude": ["node_modules"]
}
```

## next.config.ts

```ts
import { fileURLToPath } from "node:url";
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
	outputFileTracingRoot: fileURLToPath(new URL("../../", import.meta.url)),
};

export default nextConfig;
```

`outputFileTracingRoot` points at the workspace root so tracing picks up the hoisted `node_modules`. Without it a monorepo build ships a broken standalone output.

## page.tsx is a re-export, nothing else

Every route file in `app/` is exactly this, and never more:

```tsx
export {
	DashboardPage as default,
	generateDashboardPageMetadata as generateMetadata,
} from "~/components/pages/dashboard-page";
```

The real component lives in `components/pages/<name>-page.tsx`. That keeps the route tree readable as a map of the app, and makes a page component importable and testable like any other.

## The Unsuspended / Suspense / Skeleton triple

Every page component that awaits anything comes in three parts: the unsuspended body that does the awaiting, a skeleton, and the exported wrapper that ties them together.

```tsx
import { Suspense } from "react";
import { rpc } from "#rpc";
import {
	UsersManager,
	UsersManagerSkeleton,
} from "~/features/users/components/users-manager";
import { seo } from "~/lib/seo";

export const generateDashboardPageMetadata = () =>
	seo.buildMetadata({ title: "Users", locale: "en", pathname: "/dashboard" });

export const DashboardPageSkeleton = () => <UsersManagerSkeleton />;

const UnsuspendedDashboardPage = async () => {
	const users = await rpc.auth.users();

	return <UsersManager users={users} />;
};

export const DashboardPage: typeof UnsuspendedDashboardPage = async () => (
	<Suspense fallback={<DashboardPageSkeleton />}>
		<UnsuspendedDashboardPage />
	</Suspense>
);
```

Three things that are easy to get wrong:

- The exported component is typed `typeof UnsuspendedDashboardPage`, so the wrapper cannot drift from the body's signature.
- The skeleton is **exported**, because a parent page composing this one needs it for its own fallback.
- **Skeletons come in pairs.** A component that can be suspended exports `Thing` and `ThingSkeleton` from the same file, and they are edited together. A skeleton that no longer matches its component is worse than none.

A page with nothing to await skips the triple entirely — export the component and be done.

## lib/env.ts

The only file that reads `process.env`, and it replaces `.env.example` — **do not write one**. Every var gets a `.describe()`; that is the documentation.

```ts
import { createEnv } from "@t3-oss/env-core";
import { z } from "zod";

export const env = createEnv({
	server: {
		API_URL: z.string().min(1).describe("Origin of the API this app talks to"),
	},
	clientPrefix: "NEXT_PUBLIC_",
	client: {
		NEXT_PUBLIC_SITE_URL: z
			.string()
			.url()
			.default("http://localhost:3000")
			.describe("Public origin of this app, used to build canonical URLs"),
	},
	runtimeEnv: {
		API_URL: process.env.API_URL,
		NEXT_PUBLIC_SITE_URL: process.env.NEXT_PUBLIC_SITE_URL,
	},
	emptyStringAsUndefined: true,
});
```

Next does not expose `process.env` wholesale to the client, so `runtimeEnv` lists each var by name rather than passing `process.env`. Every var must also appear in that app's `env` array in `turbo.json`, for both `build` and `dev`, or Turbo caches a build without it.

Values come from Doppler, never from a committed file:

```json
"env:pull": "mckio env:pull --doppler-project=<project> --out .env.local"
```

## lib/seo.ts

```ts
import { createSeo } from "@mckio/next/seo";
import { env } from "~/lib/env";

export const seo = createSeo({
	baseUrl: env.NEXT_PUBLIC_SITE_URL,
	siteName: "<Site>",
	locales: ["en"],
	defaultLocale: "en",
	titleTemplate: "%s · <Site>",
	index: false,
});
```

`index` defaults to **false** — a private dashboard stays `noindex`, a public site opts in explicitly. `seo.buildMetadata()` feeds `generateMetadata`, `seo.buildSitemap()` feeds `app/sitemap.ts`, `seo.buildRobots()` feeds `app/robots.ts`. Only add the latter two for a public site.

## layout.tsx and providers.tsx

The layout is a server component. It reads the session, and hands it to the client provider tree:

```tsx
import "~/app/globals.css";
import { Toaster } from "sonner";
import { Providers } from "~/app/providers";
import { getSession } from "~/lib/session";

const RootLayout = async ({ children }: LayoutProps<"/">) => {
	const session = await getSession();

	return (
		<html lang="en" suppressHydrationWarning>
			<body>
				<Providers user={session?.user ?? null}>{children}</Providers>
				<Toaster richColors position="top-center" />
			</body>
		</html>
	);
};

export default RootLayout;
```

`LayoutProps<"/">` is a generated global — no import, and renaming a folder becomes a type error. Same for `PageProps<"/nodes/[id]">` and `RouteContext<"/api/rpc">`.

`providers.tsx` is the one `"use client"` boundary near the root: TanStack Query, `next-themes`, the Jotai store, and any atom hydration.

```tsx
"use client";

export const Providers = ({ user, children }: PropsWithChildren<ProvidersProps>) => {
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
			<ThemeProvider attribute="class" defaultTheme="dark" enableSystem>
				<Provider store={store}>{children}</Provider>
			</ThemeProvider>
		</QueryClientProvider>
	);
};
```

`new QueryClient()` goes inside `useState` so it is created once per client, not once per render.

## The mrpc data layer

Only when round 2 said yes. Four files:

```
src/data/
├── index.ts            # the appRouter
├── routes/
│   ├── index.ts
│   └── <slice>.router.ts
├── rpc.client.ts       # HTTP client, for client components
└── rpc.server.ts       # in-process caller, for server components
```

```ts
// data/rpc.server.ts
import type { RouterClient } from "@mrpc/core";
import { createCaller } from "@mrpc/core/server";
import { appRouter } from "~/data/routes";
import { getSession } from "~/lib/session";

export const rpc: RouterClient<typeof appRouter> = createCaller(appRouter, {
	context: async () => ({ session: await getSession() }),
});
```

Call sites never pick a side: `import { rpc } from "#rpc"` resolves through the `imports` condition in `package.json`. A server component gets the in-process caller with no HTTP hop; a client component gets the fetch client.

The route handler mounts the router at `app/api/rpc/[[...rest]]/route.ts`. Procedures build on a shared `authedProcedure` when the app has auth, take a zod input schema, and use `tryCatch` at every fallible boundary — a handler that calls an upstream service is the only code that knows that service exists, and it reaches it with `ofetch`, never bare `fetch`.

## Tailwind v4

No `tailwind.config.ts` — v4 configures in CSS. `app/globals.css`:

```css
@import "tailwindcss";
@import "tw-animate-css";

@custom-variant dark (&:where(.dark, .dark *));

@theme {
  --color-brand: #5f5fff;
  --font-mono: Consolas, Monaco, monospace;
}
```

Three traps:

- **Biome cannot parse v4 directives out of the box.** `@theme`, `@source`, `@utility`, `@variant` and `@apply` all fail with *"Enable `tailwindDirectives` in the css parser options"*, and the formatter then aborts on that file. Add `"css": { "parser": { "tailwindDirectives": true } }` to `biome.json` in the same step that introduces Tailwind.
- **v4 tree-shakes unused `@theme` tokens.** A token referenced by no utility and no `var()` will not appear in the built CSS. That is correct behaviour, not a broken import.
- **Classes built by string concatenation never generate.** Tailwind scans source text, so `bg-${color}-500` produces nothing. List them with `@source inline(...)` or write the full class names out.

Plain CSS instead of Tailwind follows `~/.claude/rules/style.md`: native nesting, mobile-first `@media (min-width: …)` nested inside each selector, neutral palette, 2-space indent.
