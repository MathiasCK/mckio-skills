# A workspace README

One per workspace under `apps/` and `packages/`. Every example below is illustrative — a fictional `@scope` repo with a site, a worker and a schemas package.

A workspace README is **not a smaller root README**. The root says what exists and how the pieces fit; this one says how *this* piece works, why it is built the way it is, and what will bite someone changing it. It assumes the reader has already read the root, and it links back rather than repeating.

## Title and opening

```md
# ⚡ `@scope/worker`

The revalidation hub. The CMS says *what* changed; this Worker knows *who*
renders it and keeps telling them until they have heard.
```

Emoji, then the **package name in backticks** — not a prose title. Then one or two sentences that say what it does concretely. This is the one place a little flourish earns its keep: the sentence should make the thing's job obvious to someone who has never seen it.

For a package, say how it is consumed, since that is the first question:

```md
Consumed straight from source — the package's `exports` point at `src/index.ts`, no build step.
```

## Draw the flow when there is one

A workspace that sits between other things gets an ASCII diagram. It is worth more than three paragraphs:

```
@scope/builder             @scope/worker               @scope/site
──────────────             ─────────────               ───────────
save
  └─ drop own caches
  └─ POST /revalidate ───▶ queue a job
                           202 ◀── returns immediately
                             │
                           consumer (batched, retried)
                             └─ GET /api/revalidate?tag=… ───▶ drop cache
```

Name the real workspaces across the top. Show the order of events down the page. Keep it to what actually happens.

## 🤔 The why section

**The signature move, and the one most likely to be skipped.** Every workspace exists in a particular shape because something simpler was tried or considered and did not work. Write that down:

```md
## 🤔 Why a queue, not a direct call

The builder used to call the portfolio itself, once, fire-and-forget. Two
things went wrong with that:

- **A single attempt.** The common failure is a site mid-deploy, which takes
  the better part of a minute — longer than a request can reasonably wait, so
  the revalidation was simply lost and the site stayed stale until the next save.
- **Autosave storms.** The Library editor saves on every pause in typing, so a
  minute of editing fired a fan-out per keystroke-pause.

A queue fixes both. Delivery outlives the request and retries for as long as it
takes, and a batch collapses a hundred "content changed" jobs into one.
```

The shape: the naive approach, the specific things that went wrong with it (named, concrete, bulleted and bolded), then one sentence on what the current design fixes. If you cannot find the why by reading the code and the git history, **ask** — this is the section that cannot be generated.

A package gets the same thing as `## Why a schema package`, answered in terms of what keeping it separate buys: no migration needed to add a field, one definition instead of three, a type error instead of a silent drift.

## What's in it

For a package, the export table — headerless, two columns, every public export named:

```md
| | |
| --- | --- |
| `documentSchema` / `summarySchema` | The two document bodies, as [zod](https://zod.dev) schemas. Every field has a default, so parsing `{}` gives a complete, empty document. |
| `parseContent(kind, content)` | Parses stored JSON against the schema for its `kind`, filling in anything missing. |
| `empty*()` factories | `emptyDocument()`, `emptySection()`, … for new rows in the editor. |
```

For an app, the equivalent is routes, endpoints or features:

```md
| | |
| --- | --- |
| `GET /health` | liveness, no auth |
| `POST /revalidate` | `Authorization: Bearer $WORKER_SECRET`, body `{ "tags": ["content:en"] }` → `202` |
```

Follow a table with any prose it needs. The table says what; a sentence underneath says the thing the table cannot hold ("Both secrets are compared in constant time, hashed first so a difference in length isn't observable either.").

## 🔐 Configuration

Env vars and secrets, as a table of name and what it is — not what type it is. Where they come from locally, and where they come from in production:

```md
| secret | what it is |
| --- | --- |
| `WORKER_SECRET` | what the builder presents to this Worker |
| `REVALIDATE_SECRET` | what this Worker presents to the portfolio — must match the portfolio's own |

```bash
wrangler secret put WORKER_SECRET
```
```

Generate this from `lib/env.ts`, `wrangler.jsonc` or `turbo.json` — and if a var exists in the code but you cannot say what it is for, that is a `.describe()` missing at the source. Fix it there.

## 🧰 Commands

That workspace's own scripts, annotated:

```bash
bun run dev        # wrangler dev
bun run deploy     # wrangler deploy
bun run types      # regenerate worker-configuration.d.ts after a config change
bun run typecheck  # tsc --noEmit
```

Taken from that workspace's `package.json`, not the root's.

## Blockquote the traps

A gotcha someone will otherwise hit goes in a blockquote, right next to the thing it is about:

```md
> `.env`, not `.dev.vars`: Wrangler reads either, but defining `.dev.vars`
> makes it ignore `.env` entirely. One file, matching the other apps.
```

These are the highest-value lines in the whole document. Anything that cost an hour to work out belongs in one.

## 🧭 Extending it

Close with how to do the obvious next thing, if there is one — adding another target, another route, another template. Two sentences naming the files to touch:

```md
One entry in `targetsFor`, one `vars` key for its origin. Anything that
exposes an authenticated `/api/revalidate?tag=` can be a target — the Worker
has no idea it is talking to Next.js.
```

## Link sideways

Reference sibling workspaces by relative path, the way the code does: [`@scope/pdf`](../pdf), [`wrangler.jsonc`](wrangler.jsonc). A reader following a thought should not have to go back to the root to find the next file. Every one of these links is checked by `scripts/check-links.sh` before you hand the work over.
