---
name: create-project
description: Scaffold a brand-new repo on the house stack — Turborepo + Bun workspaces (apps/ + packages/), Next.js App Router apps, Cloudflare Workers, Hono APIs and shared packages, with Biome, zod, ~/ imports, @mrpc/core, @mckio/utils, @mckio/next/seo and emoji-rich READMEs. Grills you about the shape first, then builds it one commit at a time. Use when starting something from nothing — "new project", "new repo", "scaffold", "set up a monorepo", "create a next app", "spin up a worker", "bootstrap", "a pnpm monorepo" — or when an existing empty directory needs a stack.
---

# Create project — a new repo on the house stack

The sibling of `repo-upgrades`. That one rebuilds something old; this one starts from nothing, and the stack it lands on is identical, so the two produce repos that read as one hand.

Two rules override everything below.

> ### 1. Grill first. Build second.
> **Do not create a single file until the shape is settled.** The interview is the skill — scaffolding is mechanical once the answers exist, and a wrong answer at round 1 (monorepo or not, Tailwind or not) costs a rewrite rather than an edit. Run the rounds in **Grilling the shape**. Never infer an answer from a hunch; infer it only from an empty directory that already has files in it, and say what you inferred.

> ### 2. Never commit. One step, then stop.
> **Do not run `git commit`. Not once, not "just this one".** A commit made from here carries a
> `Co-Authored-By: Claude` trailer and GitHub then shows Claude as a co-author — on public repos
> that are being shown to employers. The author runs every commit themselves.
>
> So: do **one** self-contained step, `git add` it, then stop and hand over the message:
>
> ```
> Step 2/7 done — apps/web scaffolded, dev server boots.
>
> Commit message:
>
>   Add the web app
> ```
>
> Then **wait to be told it's committed** before starting the next step. A step must leave the
> repo in a working state (the repo's own `typecheck` and `lint` scripts pass), and `git init` plus the
> first commit belongs to the user too — scaffold into the directory, stage, hand it over.

## Grilling the shape

Borrowed from `grilling`, and the format is not optional. Work the decision tree in **rounds**. The **frontier** is every question whose prerequisites are already settled — ask that whole frontier in one round, numbered, each with your recommended answer, then stop and wait. A question that depends on an answer you haven't heard yet belongs in a later round.

```
❓ **Q1** - **<question title>**: <body, including the options>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <body>

➡️ <your recommended answer>
```

Word every question so that **"yes" accepts your recommendation**. A whole round should be answerable with "yes, yes, 2, yes".

**Finding facts is your job, never the user's.** Anything the filesystem can answer — is this directory empty, is there a git remote, which Next version is current, what did the last repo pin — you look up before asking. The *decisions* are theirs; the *facts* are yours.

The session is done when the frontier is empty. Then write the plan as a numbered step list, and only start building once it is confirmed.

### Round 1 — the repo

Always asked, always first.

| # | Question | Recommend | Why it is a fork and not an assumption |
|---|---|---|---|
| 1 | **Monorepo, or single package?** | Monorepo | `apps/*` + `packages/*` even for one app, because the second workspace always arrives and retrofitting the layout is a day. A published library (`@mckio/*` style, one package, `src/` + `scripts/release.ts`) is the real exception — ask which it is. |
| 2 | **Package manager?** | Bun | `bun@1.2.16`, text `bun.lock`, `bunfig.toml`. pnpm is a real answer when something in the stack needs it — a Node runtime that chokes on Bun's hoisting, a deploy target that only accepts `pnpm-lock.yaml`, a repo someone else will run. npm and yarn are not answers. **A non-Bun answer changes the root scaffold, the CI and the scripts** — see *If not Bun* in `references/monorepo.md` before writing anything. |
| 3 | **`apps/` + `packages/`, or different names?** | `apps/` + `packages/` | Every repo on this stack uses exactly these two. Offer the alternative, expect "yes". |
| 4 | **Scope name?** | `@<repo-name>` | Workspaces are `@<scope>/web`, `@<scope>/worker`. Root `package.json` is `"name": "@<scope>"`, private, no version. |
| 5 | **Which workspaces, to start?** | Ask, don't guess | The answer drives every later round. "A Next app and a worker" is a complete answer; so is "just a Next app". |
| 6 | **Biome?** | Yes | Tabs, double quotes, replaces Prettier and ESLint. There is no second option in this house, but ask once so a deliberate no is possible. |
| 7 | **CI?** | Yes, `assets/ci.yml` | Build + typecheck + lint on push and PR. Drop the Lint step if Q6 was no, and swap the setup action if Q2 was not Bun. |
| 8 | **Licence and visibility?** | MIT, public | `assets/LICENSE` with the current year and the repo owner's name, taken from the root `package.json` `author` or the git config. Private repo means no licence file and a shorter README. |
| 9 | **READMEs?** | Yes, root + one per workspace | Written **last**, once the structure stops moving, by the `readmes` skill. |

Do not ask about Turborepo, TypeScript, `~/` aliases, kebab-case files, named exports or zod. Those are not decisions.

### Round 2 — each app, one block per app

Unlocked by Q5. If two apps were named, ask both blocks in the same round.

**For a Next.js app:**

| # | Question | Recommend |
|---|---|---|
| a | **Tailwind v4 + shadcn/ui, or plain CSS?** | Tailwind, unless it's a tiny app | Never assume this one. Plain CSS follows `~/.claude/rules/style.md` — native nesting, mobile-first, neutral palette. |
| b | **Does it need the `@mrpc/core` data layer?** | Ask | A `data/` folder with `routes/*.router.ts`, `rpc.client.ts`, `rpc.server.ts` and the `#rpc` import condition is the right call the moment the app talks to anything — its own handlers, a database, an upstream API. An app that only renders static content should not have one, and adding it later is cheap. **Never scaffold it unasked.** |
| c | **What is it talking to?** | Ask | Only if (b) was yes. Its own handlers, a separate app in this repo, or an upstream service wrapped with `ofetch` inside the handler. |
| d | **Auth?** | Better Auth, if any | Shapes `layout.tsx`, `providers.tsx`, `lib/session.ts` and whether procedures get an `authedProcedure`. |
| e | **Localized?** | No | Yes adds `i18n/`, a `[locale]` segment, and `locales` in `createSeo()`. |
| f | **Public or private site?** | Ask | `createSeo({ index })` defaults to **false**. A dashboard stays `noindex`; a public site opts in explicitly, and then also gets `sitemap.ts` and `robots.ts`. |
| g | **Deploy target?** | Vercel | Anything else (Cloudflare via vinext, a container) changes `next.config.ts` and the CI. |

**For a Cloudflare Worker:**

| # | Question | Recommend |
|---|---|---|
| a | **What does it do?** | Ask | One sentence. It becomes the `description` and the README's first line. |
| b | **Hono, or a bare `fetch` handler?** | Hono | Bare `fetch` only for a Worker with literally one route and no middleware. |
| c | **Which bindings?** | Ask | Queues, KV, D1, R2, Durable Objects, secrets, plain vars. Each one is a `wrangler.jsonc` entry plus a line in the secrets comment block. |
| d | **Scheduled, queued, or request-driven?** | Ask | Decides whether it exports `scheduled`, `queue`, `fetch`, or several. |

**For a Hono API app (`apps/api`):** ask first whether it should exist at all. The house default is **Hono mounted inside the Next app** at `app/api/[[...route]]/route.ts` via `hono/vercel`. A standalone `apps/api` earns its place only when something genuinely cannot live in the Next app — a long-running process, a separate deploy, a different runtime. Never Express, never Fastify.

**For a shared package:** `packages/<name>` exports raw `.ts` with no build step, `"exports": { ".": { "types": "./src/index.ts", "default": "./src/index.ts" } }`, `private: true`, and a `typecheck` script. Ask what goes in it. Do not pre-create `packages/utils` or `packages/schemas` on spec — a package with nothing in it is noise. The moment a *second* workspace needs a type, it earns its package.

### Round 3 — whatever rounds 1 and 2 opened

Database and ORM (Drizzle + Neon is the default when one is needed), secrets (Doppler via `mckio env:pull`), a `docs/` app (Astro + Starlight — default no for a single-app repo), analytics, anything mentioned in passing. Keep going until the frontier is empty.

## House packages

Reach for these before a third-party equivalent. They are published on npm — **read the package's own README or source** when an API question comes up rather than guessing.

| Package | Pin | What it gives you |
|---|---|---|
| `@mrpc/core` | `0.5.0` | End-to-end typed RPC, zero dependencies. `init()` and `RPCError` from the root, plus `/client` and `/server` subpaths |
| `@mckio/utils` | `0.4.0` | `tryCatch` and `AsyncReturnType` from the root; `createLogger` behind `@mckio/utils/logger`, so importing the logger doesn't drag it into a bundle that only wanted `tryCatch` |
| `@mckio/next` | `0.2.0` | `createSeo()` at `@mckio/next/seo` — canonical + hreflang alternates, OG/Twitter metadata, localized sitemap and robots, JSON-LD builders |
| `@mckio/cli` | `0.1.0` | `mckio env:pull` — a Doppler config into a local env file, atomically and `0600` |

Runtimes pin to **Bun `1.2.16`** (unless round 1 said otherwise), **Biome `2.6.11`**, **Turborepo `^2.11`**. Check npm for the current Next, React and Wrangler rather than copying a version out of this file.

## Build order

One commit per step. Every step ends green.

1. **Root scaffold** — `package.json` (workspaces + turbo scripts), `turbo.json`, `tsconfig.base.json`, `bunfig.toml`, `biome.json`, `.gitignore`, `.vscode/`, `LICENSE`. Install once to produce the lockfile. Hand it over before touching an app.
2. **First app** — scaffolded to a booting dev server and nothing more. No features yet.
3. **Its data layer** — only if round 2 said yes: `data/`, the `#rpc` condition, `lib/env.ts`.
4. **Remaining apps** — one commit each, same treatment.
5. **Shared packages** — only the ones a second workspace actually needs now.
6. **CI** — `.github/workflows/ci.yml`.
7. **READMEs** — root plus one per workspace, last. **Run the `readmes` skill**; it owns the style and the checks.

Shapes for every file in steps 1–5 are in `references/`. Read the one you need before writing:

| File | Covers |
|---|---|
| `references/monorepo.md` | The root: `package.json`, `turbo.json`, the `env` arrays, workspace naming, package shape |
| `references/next-app.md` | A Next app end to end: `package.json`, `tsconfig.json`, `next.config.ts`, `layout.tsx`, `providers.tsx`, the `page.tsx` re-export, the Unsuspended/Suspense/Skeleton triple, `lib/env.ts`, `lib/seo.ts`, the mrpc `data/` folder, Tailwind v4 |
| `references/worker.md` | A Cloudflare Worker: `wrangler.jsonc`, `tsconfig.json`, the Hono entry point, bindings, secrets, `wrangler types` |

Copy-ready files are in `assets/`. Three are renamed on the way in:

| Asset | Copy to |
|---|---|
| `biome.root.json` | `biome.json` |
| `gitignore` | `.gitignore` |
| `ci.yml` | `.github/workflows/ci.yml` |
| `vscode-settings.json` | `.vscode/settings.json` |
| `vscode-extensions.json` | `.vscode/extensions.json` |
| `tsconfig.base.json`, `bunfig.toml`, `LICENSE` | same name, repo root |

## Code conventions

`~/.claude/rules/typescript.md` and `~/.claude/rules/style.md` apply to every line: arrow functions, `const` by default, named exports, kebab-case filenames, `~/*` over any relative import, no `any`, no comments on ordinary functions. `repo-upgrades`' `references/stack.md` carries the same shapes written from the other direction (converting old code rather than writing new) — worth reading when a question here is answered there.
