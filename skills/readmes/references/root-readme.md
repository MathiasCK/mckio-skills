# The root README

A reader should understand what the repo is and where everything lives without opening a single file.

Sections in this order. Drop any that has nothing true to say — an empty section is worse than a missing one.

## 1. Title and the one-liner

```md
# 🛍️ Storefront

Monorepo for [example.com](https://example.com) — a custom storefront plus the in-house tooling and apps that support it.
```

One emoji, the repo's name, then one sentence saying what it is and who it is for. Link the live site if there is one. No tagline, no "welcome to".

## 2. 📖 Overview

A line about the setup, then the workspace table. The table is the repo's map and every row links to the workspace:

```md
A [Turborepo](https://turbo.build/repo) monorepo on [Bun](https://bun.sh/) workspaces. Apps live in `apps/`, shared packages in `packages/`, and tasks run through Turbo from the repo root:

| App | What it is |
| --- | --- |
| [`apps/web`](apps/web) | `@scope/web` — one sentence, concrete about what it does. |
```

Each row is the workspace path linked, then the package name and a concrete sentence. Take the sentence from that workspace's `package.json` `description` if it has a good one, and fix the description if it does not.

## 3. 📁 Project Structure

**The centerpiece.** A fenced tree with an emoji and an inline comment on every meaningful entry. Make it genuinely informative — this is the section people read instead of exploring.

```
<repo>/
├── apps/
│   ├── web/                      # ▲ @scope/web — the Next.js app
│   │   ├── app/                  #    route tree — page.tsx files are re-exports
│   │   ├── components/pages/     #    the real page components
│   │   ├── features/             #    one folder per domain slice
│   │   ├── data/                 # 🔌 mrpc routers — the only code that knows the API exists
│   │   └── lib/                  #    env, seo, constants
│   └── api/                      # 🖥️ the backend this app talks to
├── packages/
│   └── schemas/                  # 📦 zod schemas shared across workspaces
├── turbo.json                    # ⚙️ task pipeline
└── biome.json                    # 🧹 formatter + linter
```

Rules that keep it readable:

- Emoji on the entries that matter, plain spaces on the children beneath them. A tree where every line has an emoji is a tree where none of them mean anything.
- Comments are aligned into a column.
- A deep workspace is summarised with `# … see apps/web/README.md` rather than expanded. The root tree shows shape; the workspace README shows detail.
- **Every path in it must exist.** Generate it from the filesystem, not from the template.

A `### Shared config` subsection underneath earns its place when root config needs explaining: what `tsconfig.base.json` holds versus what each workspace adds, what Biome skips and why, which package is the design system.

## 4. 🚀 Technology Stack

Grouped bullets, each with a link, one line on why it is there. Group by concern, not alphabetically:

```md
- **Runtime / package manager**: [Bun](https://bun.sh/) ⚡
- **Language**: TypeScript 💙
- **Error handling**: [`@mckio/utils`](https://www.npmjs.com/package/@mckio/utils) — `tryCatch` (tuple-style) + `AsyncReturnType`, used across every app and package
- **Data / auth**: [mrpc](https://www.npmjs.com/package/@mrpc/core) type-safe RPC (own package) · [Better Auth](https://better-auth.com) · [Drizzle ORM](https://orm.drizzle.team) + [Neon](https://neon.tech) Postgres
```

Separate related items within a bullet with ` · `. Mark the author's own packages as theirs — "(own package)" is the whole point of a portfolio repo. Generate this from the actual `package.json` dependencies; a stack list that mentions something the repo no longer imports is the easiest lie to catch and the most embarrassing.

## 5. 📋 Prerequisites

What a fresh machine needs, with links, then the install command. Mark the optional ones optional.

```md
- [Bun](https://bun.sh/)
- [mkcert](https://github.com/FiloSottile/mkcert) for local HTTPS (optional)

Install everything from the repo root — Bun links all workspaces into a single hoisted `node_modules`:

```bash
bun install
```
```

## 6. 🧰 Scripts

The root scripts, annotated with what they actually fan out to:

```bash
bun run build      # turbo run build      → every workspace that defines it
bun run dev        # turbo run dev        → all dev servers (persistent)
bun run typecheck  # turbo run typecheck
bun run lint       # biome check .        → whole repo, not via turbo
```

Then the per-app shortcuts and the raw filter form, so a reader can do something the shortcuts do not cover:

```bash
bun run web        # the web dev server only

bunx turbo run build --filter=@scope/web
```

**Every line here must exist in the root `package.json`.** Check, do not assume.

## 7. 📚 Per-app docs

The handoff to the workspace READMEs. A headerless two-column table, each row naming what that README covers so a reader knows which one to open:

```md
| | |
| --- | --- |
| [`apps/web/README.md`](apps/web/README.md) | Routes, the mrpc data layer, env vars, i18n. |
| [`apps/worker/README.md`](apps/worker/README.md) | What the Worker does, its bindings and secrets, first-deploy order. |
```

Only list READMEs that exist. This table and the files it points at are written in the same pass.

## 8. 🚀 Deployment

Per workspace: where it deploys, what has to be set there, and anything that has to happen in a particular order. If a deploy has a prerequisite that bites once (queues existing before the Worker that binds them), it goes here or in that workspace's README, never nowhere.

## 9. Notes and License

Notes is for the handful of facts that do not fit anywhere else and would otherwise be learned the hard way: which files are generated and committed, what is gitignored repo-wide. Keep it short — a Notes section doing real work means a section is missing above it.

License is one line naming the licence, matching the `LICENSE` file.

## For a public portfolio repo

Question 2 in the skill asks who is reading. If the answer is "anyone browsing the GitHub profile":

- A **screenshot or short demo gif** directly under the one-liner does more than any paragraph.
- A **live link** in the first sentence.
- The **stack list earns its place** — it is the section a recruiter skims, so it is worth making complete and linked.
- Prerequisites and scripts still go in, but further down. Nobody evaluating the repo is going to run it.
