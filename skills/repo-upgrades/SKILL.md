---

name: repo-upgrades
description: Modernize an older personal/portfolio repo onto Mathias' current house stack — Turborepo + Bun workspaces (apps/ + packages/), Next.js (App Router) instead of Vite/CRA, Jotai + TanStack Query, @mrpc/core + ofetch for data, @mckio/utils (tryCatch, AsyncReturnType), @mckio/next/seo, Biome instead of Prettier/ESLint, ~/ path alias, thin page.tsx re-exports, .vscode setup and emoji-rich READMEs. Use when the user wants to "freshen up", "modernize", "upgrade", "rewrite" or "migrate" one of their own repos, move an app off Vite to Next, convert a single-package repo into a monorepo, or says a project "is old and needs a refresh".
---

# Repo upgrades — the house stack

A 2–3 year old repo gets rebuilt onto the stack Mathias uses today. The point is a repo that reads as **current work**, not a museum piece: same layout, same tooling, same conventions as `@resume` and `@emeline`, so every repo on the GitHub profile looks like one hand.

Two rules override everything below.

> ### 1. Ask before you assume
> Run the **Questions to ask first** section before touching a file. Some of these are real forks in the road and getting one wrong wastes a day.

> ### 2. Never commit. One step, then stop.
>
> **Do not run `git commit`. Not once, not "just this one".** A commit made from here carries a
> `Co-Authored-By: Claude` trailer and GitHub then shows Claude as a co-author — on public repos
> that are being shown to employers. Mathias runs every commit himself.
>
> So: do **one** self-contained step, `git add` it, then stop and hand him the message:
>
> ```
> Step 3/9 done — Biome replaces Prettier + ESLint.
>
> Commit message:
>
>   Replace Prettier and ESLint with Biome
> ```
>
> Then **wait for him to say it's committed** before starting the next step. Staging is welcome —
> it makes his `git commit -m "…"` one command. A step must leave the repo in a working state
> (`bun run typecheck` and `bun run lint` pass, or the step says explicitly why not yet). Sketch
> the full step list up front so he can see the shape of the work.

## Questions to ask first

Use `AskUserQuestion`. Skip a question only when the repo already answers it unambiguously.

| Ask                                   | Why it matters                                                                                                                                                                                                                                                                                                   |
| ------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Tailwind, or plain CSS?**           | Never assume. Tailwind v4 + shadcn/ui matches `@resume/builder` and `@emeline/dashboard`; plain CSS follows `~/.claude/rules/style.md` (native nesting, mobile-first, neutral palette). Existing Tailwind classes in the old app usually make Tailwind the cheap answer — say so, still ask.                     |
| **A `docs/` app?**                    | `apps/docs` = Astro + Starlight mirroring every workspace README into one searchable site (see `@emeline/docs`), vs. READMEs only. Default to READMEs-only for a single-app repo; always ask.                                                                                                                    |
| **What happens to a non-TS backend?** | A .NET/Go/Python server can be (a) rewritten in TS — Next + mrpc + Drizzle + Neon + Better Auth, (b) kept and wrapped — mrpc handlers call it with `ofetch`, so the client stays end-to-end typed, or (c) kept and version-bumped too. (b) keeps a polyglot story on the profile; (a) gives the cleanest deploy. |
| **Deploy target?**                    | Vercel for Next apps is the default. Ask if anything else (Cloudflare Workers, Azure) is already wired up — old CI workflows usually tell you, and they need updating or deleting.                                                                                                                               |

Then read `references/stack.md` for the canonical shapes before writing code.

## Target stack

| Concern         | Choice                                       | Notes                                                                                                                                                                                                                                                                        |
| --------------- | -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Monorepo        | **Turborepo + Bun workspaces**               | `apps/*` + `packages/*`, always both — even one app gets the layout                                                                                                                                                                                                          |
| Package manager | **Bun**                                      | `packageManager: "bun@1.2.16"`, `bun.lock` committed, never npm/pnpm/yarn                                                                                                                                                                                                    |
| Framework       | **Next.js (App Router)**                     | latest stable; never Vite/CRA for an app                                                                                                                                                                                                                                     |
| HTTP layer      | **Hono**                                     | mounted inside Next at `app/api/[[...route]]/route.ts` via `hono/vercel` — Mathias wants Hono, not bare route handlers. A standalone server (`apps/api`, Hono on Bun or a Cloudflare Worker) only when something genuinely can't live in the Next app; never Express/Fastify |
| Lint + format   | **Biome**                                    | tabs, double quotes — deletes Prettier _and_ ESLint                                                                                                                                                                                                                          |
| State           | **Jotai**                                    | module-level `atom` + a tiny `useX` hook — replaces Zustand/Redux/Context                                                                                                                                                                                                    |
| Rendering       | **Server-first**                             | render on the server unless interactivity forces a client component; `Unsuspended`/`Suspense`/`Skeleton` triple around every await                                                                                                                                           |
| Server state    | **TanStack Query**                           | mutations + genuinely client-side data only — not a home for every fetch; keys from `lib/constants.ts`                                                                                                                                                                       |
| RPC             | **`@mrpc/core`**                             | `data/routes/*.router.ts`, procedures built on a shared `authedProcedure`                                                                                                                                                                                                    |
| HTTP            | **`ofetch`**                                 | never bare `fetch`                                                                                                                                                                                                                                                           |
| Helpers         | **`@mckio/utils`**                           | `tryCatch` at every fallible boundary, `AsyncReturnType`                                                                                                                                                                                                                     |
| Logging         | **`@mckio/utils/logger`**                    | one `createLogger({ service })` per app in `lib/logger.ts` — never a bare `console.log` in server code                                                                                                                                                                       |
| SEO             | **`@mckio/next/seo`**                        | one `createSeo()` in `lib/seo.ts`                                                                                                                                                                                                                                            |
| Validation      | **zod** (v4)                                 | shared schemas live in `packages/schemas`; also how untrusted data gets a type — **never `any`**                                                                                                                                                                             |
| Styling         | Tailwind v4 + shadcn/ui, **or** plain CSS    | **ask**                                                                                                                                                                                                                                                                      |
| Env             | **`@t3-oss/env-core` + zod** in `lib/env.ts` | always add one; never `process.env` outside it; every var `.describe()`d and listed in `turbo.json`                                                                                                                                                                          |
| Secrets         | **Doppler, pulled by `@mckio/cli`**          | an `env:pull` script per workspace — no secret is ever committed, and no `.env.example` is ever written                                                                                                                                                                      |
| TS              | `~/*` path alias                             | **never** `@/`, never _any_ parent-relative import                                                                                                                                                                                                                           |
| Naming          | kebab-case files, named exports              | `Edges.tsx` → `edges.tsx`; default export only where a framework forces one                                                                                                                                                                                                  |
| Props           | a named `XProps` type                        | never `FC<…>`; `PropsWithChildren` for children; `PageProps`/`LayoutProps`/`RouteContext` for route files                                                                                                                                                                    |

### House packages

These are Mathias' own packages, and they live in `~/Documents` as well as on npm. **Read the source there when an API question comes up** — it is the current answer, the published README may lag. Install the pinned version unless a newer one is out.

| Package        | Pin     | Source                    | What it gives you                                                                                                                                                              |
| -------------- | ------- | ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `@mrpc/core`   | `0.5.0` | `~/Documents/mrpc`        | End-to-end typed RPC, zero dependencies. `init()` and `RPCError` from the root, plus `/client` and `/server` subpaths                                                          |
| `@mckio/utils` | `0.4.0` | `~/Documents/mckio-utils` | `tryCatch` and `AsyncReturnType` from the root; `createLogger` behind `@mckio/utils/logger`, so importing the logger doesn't drag it into a bundle that only wanted `tryCatch` |
| `@mckio/next`  | `0.2.0` | `~/Documents/mckio-next`  | `createSeo()` at `@mckio/next/seo` — canonical + hreflang alternates, OG/Twitter metadata, localized sitemap and robots, JSON-LD builders                                      |
| `@mckio/cli`   | `0.1.0` | `~/Documents/mckio-cli`   | `mckio env:pull` — a Doppler config into a local env file, atomically and `0600`                                                                                               |

Runtimes pin to **Bun `1.2.16`** and **Biome `2.6.11`**; bump `biome.json`'s `$schema` to whatever actually installed. `assets/biome.json` uses `linter.rules.preset`, which **needs Biome 2.6 or newer** — on 2.0.x it fails to deserialize and nothing runs, so a repo pinned to an older Biome gets the bump in the same step that takes the config.

**Logging.** `@mckio/utils/logger` writes one JSON object per line on `console` — no transport, nothing to flush, and the shape Better Stack and Datadog already parse. One logger per app in `lib/logger.ts`, `child()` for per-request bindings:

```ts
import { createLogger } from "@mckio/utils/logger";

export const logger = createLogger({ service: "web" });
```

Level comes from `LOG_LEVEL`, falling back to `NODE_ENV` (`info` in production, `debug` otherwise), so there is nothing to configure per environment. Pair it with `tryCatch`: the tuple hands you the error as a value, the logger is what you do with it.

**Secrets.** Doppler is the source of truth and `@mckio/cli` is how it reaches disk. Each workspace that needs secrets gets the script, and the environment is a bare flag at the call site:

```json
"env:pull": "mckio env:pull --doppler-project=<project> --out .env.local"
```

`bun run env:pull` takes `prd`, `bun run env:pull --dev` takes `dev`. It needs the Doppler CLI on `PATH` (`brew install dopplerhq/cli/doppler`); CI hands it `DOPPLER_TOKEN` instead of logging in. An old repo usually has a committed `.env`, a `.env.example`, or both — both go in the dead-weight pass, and the `.env` needs `git rm --cached` plus a rotation of anything it leaked.

## Layout

```
<repo>/
├── apps/
│   └── web/               # @<scope>/web — the Next app
│       └── src/
│           ├── app/       # route tree: thin page.tsx re-exports only
│           ├── components/
│           │   ├── pages/ # the real page components
│           │   └── ui/    # shadcn primitives
│           ├── features/  # one folder per domain slice — see below
│           ├── data/      # mrpc: index.ts, routes/, rpc.client.ts, rpc.server.ts
│           ├── hooks/     # cross-feature useXxx.ts
│           ├── i18n/      # only when the app is localized
│           ├── lib/       # env.ts, seo.ts, constants.ts, utils.ts
│           └── styles/
├── packages/
│   ├── schemas/           # zod schemas + inferred types shared across workspaces
│   ├── ui/                # shared Tailwind v4 @theme tokens (if Tailwind)
│   └── utils/             # repo-local helpers (@mckio/utils stays external)
├── .vscode/               # settings.json + extensions.json
├── biome.json  turbo.json  tsconfig.base.json  package.json  bun.lock
└── README.md
```

`~/*` maps to `./src/*`. **`features/` is where the app actually lives**: one folder per domain slice, holding everything that belongs to it — components, its own `hooks.ts`, `types.ts`, `config.ts` — behind an `index.ts` barrel, nested as deep as the feature needs. The siblings are deliberately narrow by comparison:

| Folder              | Holds                                                                                                       |
| ------------------- | ----------------------------------------------------------------------------------------------------------- |
| `features/<slice>/` | Everything for one domain slice. Reaches into `components/`, `lib/`, `hooks/` — never into another feature. |
| `components/`       | Only genuinely shared UI — `ui/` primitives, layout chrome, and `pages/`. Nothing domain-specific.          |
| `hooks/`            | Hooks used across features. A hook used by one feature lives in that feature.                               |
| `lib/`              | Framework-agnostic helpers and config: `env.ts`, `seo.ts`, `constants.ts`, `utils.ts`.                      |

Folder names are kebab-case like every other file. (The TRY repos this layout comes from use `PascalCase` feature folders — don't copy that part.)

Shared code goes in a **package** the moment a second workspace needs it — types and zod schemas first. A package exports raw `.ts` with no build step (`"exports": { ".": "./src/index.ts" }`) unless it ships CSS.

Copy-ready configs are in `assets/`. Three are renamed on the way in, so they don't go live inside this repo:

| Asset                    | Copy to                   |
| ------------------------ | ------------------------- |
| `biome.root.json`        | `biome.json`              |
| `gitignore`              | `.gitignore`              |
| `vscode-settings.json`   | `.vscode/settings.json`   |
| `vscode-extensions.json` | `.vscode/extensions.json` |
| `tsconfig.base.json`     | `tsconfig.base.json`      |

Bump the Biome `$schema` version to the one actually installed.

## Suggested step order

Each line is one commit. Adjust to the repo, keep the granularity.

1. **Scaffold the monorepo** — root `package.json` (workspaces + turbo scripts), `turbo.json`, `tsconfig.base.json`, `.gitignore`. Old app still builds where it stands.
2. **Move the app** into `apps/web` with `git mv` so history follows. Nothing else changes.
3. **Bun + Biome** — delete `package-lock.json`, `.prettierrc`, `.eslintrc*`; `bun install`; `bun run format` once as its own commit so the reformat noise is isolated.
4. **`.vscode/`** — settings + extension recommendations, Prettier/ESLint in `unwantedRecommendations`.
5. **Next skeleton** — `next.config.ts`, `app/layout.tsx`, `app/providers.tsx`, `tsconfig.json` with `~/*`, globals.
6. **Route tree** — old router (react-router, a page enum, whatever) → `app/**/page.tsx` re-exports + `components/pages/*`, each page as the `Unsuspended`/`Suspense`/`Skeleton` triple.
7. **Data layer** — `data/` mrpc router replacing the old `api/` folder; `ofetch` inside handlers; `tryCatch` at every boundary.
8. **State + queries** — Zustand/Context → Jotai atoms; client fetches → `await` in a server component, with `hooks/useXxx.ts` kept for mutations and genuinely client-side data.
9. **Rename pass** — `PascalCase.tsx` → `kebab-case.tsx` via `git mv` (one commit, no content changes), then turn on Biome's `useFilenamingConvention` and `noRestrictedImports`.
10. **Styling** — Tailwind v3 → v4 `@theme` (or the plain-CSS rewrite); drop styled-components.
11. **SEO + metadata** — `lib/seo.ts`, `generateMetadata`, `sitemap.ts`, `robots.ts`.
12. **Shared packages** — extract schemas/types once two workspaces want them.
13. **CI** — refresh or delete stale workflows; add typecheck + lint.
14. **Dead weight** — see below.
15. **READMEs** — root + one per workspace, last, when the structure has stopped moving.

## Dead weight

Always do a deliberate removal pass — an old repo carries more cruft than it looks like, and leaving it in undercuts the point of the refresh. Obvious stale config goes early (it is usually part of whatever step replaces it); the real sweep goes **late**, once the rewrites have orphaned things.

- **Files nothing imports.** Check before deleting — a reverse grep for the basename across the repo, and remember entry points, route files and anything loaded by convention are referenced by the framework, not by an import.
- **Scaffolding from a generator** that was never used — default `wwwroot`/`public` assets, sample components, starter CSS, `App.test.tsx`, vendored jQuery/Bootstrap in a project that uses neither.
- **Config for tools that are gone** — `.eslintrc*`, `.prettierrc`, `postcss.config.js` and `tailwind.config.ts` once Tailwind v4 lands, `vite.config.ts` after the Next migration, old lockfiles, `.nvmrc` if nothing needs Node.
- **Dependencies nothing imports.** `grep` each one in `package.json`; a dead dep is a dead `bun.lock` entry and a supply-chain surface for nothing.
- **Committed build output and local databases** that should have been ignored all along — delete _and_ `git rm --cached`, or the ignore rule does nothing.
- **`.gitignore`**: rewrite it to match what the repo actually produces now, instead of accumulating. One root file beats one per workspace. Verify with `git status --ignored --short` that nothing tracked is now ignored and nothing generated is still tracked.
- **Commented-out code and TODOs** that the rewrite answered.

Deletions are cheap to review and easy to revert, so give them their **own commit** — never bury a delete inside a feature step.

### Legacy runtimes — none of these survive the refresh

An old Node repo is usually built on a stack that has simply aged out. **None of the left column ever ships in the finished repo.** If a step leaves one in place, it is an interim carry-over and the step list must say which later step deletes it.

| Aged out                                                            | Replaced by                                                                                                                                                                                                                                                                                                                                                                                                                                                                    |
| ------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Express**                                                         | **Hono mounted in Next**, at `app/api/[[...route]]/route.ts`. Ask once whether he wants a standalone service instead (`apps/api` on Bun, or a Cloudflare Worker like his other apps) — but the default is Hono inside the Next app, and it is never Express or Fastify. Verified working on Next 16.4 + Hono 4.13: one `new Hono().basePath("/api")`, `export const GET = handle(app)` / `POST` from `hono/vercel`. Better Auth and mrpc both mount onto it as fetch handlers. |
| **EJS**, Handlebars, Pug, Mustache                                  | React server components. Server-rendered templates map onto the App Router almost directly — the view becomes `components/pages/*`, the Express route becomes a thin `page.tsx` re-export.                                                                                                                                                                                                                                                                                     |
| **nodemon**, `ts-node`, `tsx`                                       | `next dev` for an app, `bun --watch` / `bun --hot` for a standalone server. Bun runs TypeScript directly, so the whole transpile-and-watch layer disappears.                                                                                                                                                                                                                                                                                                                   |
| **npm**, yarn, pnpm                                                 | Bun. Delete the old lockfile in the same commit that adds `bun.lock`.                                                                                                                                                                                                                                                                                                                                                                                                          |
| `body-parser`, `cors`, `cookie-parser`, `express-session`, `dotenv` | Gone entirely — Next and Bun cover all of it natively. `dotenv` in particular is never needed; `lib/env.ts` plus the runtime's own `.env` loading replaces it.                                                                                                                                                                                                                                                                                                                 |
| **Passport**, `passport-*`, hand-rolled `openid-client` wiring      | Better Auth. The OIDC-specific bits (`acr_values`, extra authorize params) go in `genericOAuth`'s `authorizationUrlParams`.                                                                                                                                                                                                                                                                                                                                                    |

Watch for **phantom dependencies** while you're in there — an old app often imports from a package it never declared (`import { NextFunction } from "connect"` in an Express app that only lists `express`). They break the moment the tree is reinstalled.

## Gotchas worth knowing up front

- **`ts-node` cannot load TypeScript 7.** The Go-based compiler drops the JS compiler API, so `ts-node` dies with `Cannot read properties of undefined (reading 'fileExists')`. If a legacy entry point must keep running mid-migration, pin `typescript` to `5.9.x` in that workspace's own `package.json` while the root goes to 7 — and delete the pin with `ts-node` later. Next 16.4+ supports TS 7 by default (it shells out to the project-local `tsc` CLI).
- **TypeScript's no-config defaults changed.** A repo whose `tsconfig.json` was never actually being read (wrong filename, wrong directory) can stop booting under a newer TS, because the default `module` now resolves as ESM — `ERR_UNSUPPORTED_DIR_IMPORT` on a folder import is the tell. Fix it by giving the workspace a real `tsconfig.json`, not by downgrading.
- **Bun may write `bun.lockb`, not `bun.lock`.** The house stack commits the **text** lockfile. Add `bunfig.toml` with `[install] saveTextLockfile = true`, delete the binary one, and reinstall.
- **Biome can't parse Tailwind v4 CSS out of the box.** `@theme`, `@source`, `@utility`, `@variant` and `@apply` all fail with _"Enable `tailwindDirectives` in the css parser options"_, and the formatter then aborts on that file. Add `"css": { "parser": { "tailwindDirectives": true } }` to `biome.json` in the same step that introduces Tailwind.
- **Tailwind v4 tree-shakes unused `@theme` tokens.** A token defined in the theme but referenced by no utility and no `var()` simply won't appear in the built CSS. That's correct behaviour — don't go hunting for a broken import when a colour is "missing" from the output.
- **Biome's `linter.rules.recommended` is deprecated** — it's `"preset": "recommended"` from 2.6 on, and the old spelling emits a DEPRECATED diagnostic on every run. `assets/biome.json` is already fixed; bump its `$schema` to the installed version each time.

## READMEs

Emoji-rich, in the `@emeline` house style — see `references/readme-style.md`. Every workspace gets one; the root one carries the overview table and the annotated project-structure tree.

## Code conventions

`~/.claude/rules/typescript.md` and `~/.claude/rules/style.md` always apply: arrow functions, `const` by default, path aliases over relative paths; CSS with native nesting, mobile-first, 2-space indent. `references/stack.md` has the concrete file shapes — read it before writing the data layer, a page, or an env module.
