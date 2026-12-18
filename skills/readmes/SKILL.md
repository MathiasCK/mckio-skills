---
name: readmes
description: Write or refresh the README files in a repo — the root one with its overview table, annotated project tree and stack list, plus one per workspace under apps/ and packages/, in the emoji-rich house style. Use when asked to "write a README", "update the README", "add READMEs", "document this repo", "the README is out of date", when a new workspace has no README, or as the last step of create-project and repo-upgrades.
---

# READMEs

Never one file. A repo's documentation is the root README plus one per workspace, and they are written as a set because they divide the work between them: the root says what exists and how it fits, each workspace says how its own part works. A fact in both is a fact that will disagree with itself within a month.

> ### Write them last
> A README written while the structure is still moving is a README that documents a structure that no longer exists. In `create-project` and `repo-upgrades` this is the final step, after everything else is green. If asked to write one mid-rebuild, say so and offer to do it at the end.

> ### Never commit
> **Do not run `git commit`.** A commit from here carries a `Co-Authored-By: Claude` trailer, and these are public repos shown to employers. Stage the work and hand over the message. READMEs are one commit for the set, not one per file.

## Ask first

Three questions, in one round, each with a recommendation. Format them the way `grilling` does: numbered, recommended answer below each, worded so "yes" accepts it. Everything else you find out yourself by reading the repo.

| # | Question | Recommend |
|---|---|---|
| 1 | **Root only, or the whole set?** | The whole set — root plus every workspace under `apps/` and `packages/` | List the workspaces you found so any can be struck off. A workspace with nothing to explain beyond its name is a fair thing to skip. |
| 2 | **Who is reading it?** | Ask | A public portfolio repo gets screenshots, a live link and a stack list a recruiter can skim. An internal repo gets setup steps and gotchas and skips the sales pitch. This changes the root README more than anything else. |
| 3 | **Anything in the existing README worth keeping?** | Ask, only if one exists | Feature lists, screenshots, the project's story and any hard-won gotcha are usually still true and were expensive to write. Setup steps, prerequisites, scripts, structure and dependency tables are usually lies. See **Refreshing** below. |

Then **read the repo before writing a word**: root `package.json` scripts, `turbo.json`, every workspace `package.json` (name, description, scripts, dependencies), `lib/env.ts` for env vars, `wrangler.jsonc` for bindings and secrets, and the actual directory tree. Every table in a README is generated from something real. Nothing in a README should come from memory or from another repo.

## The two shapes

| | Covers |
|---|---|
| `references/root-readme.md` | The root: title, overview table, the annotated project tree, stack, prerequisites, scripts, the per-app docs table, deployment |
| `references/workspace-readme.md` | One workspace: what it is, why it is built the way it is, its own commands, env and traps — and the voice moves that make these readable rather than generated |

Read the one you are writing. Do not write a workspace README from the root template; they are different documents with different jobs.

## Voice

- **Emoji are signposts on headings and tree entries**, never sprinkled through sentences. One per heading.
- **Tables wherever the content is two-dimensional.** The headerless two-column table (`| | |`) is the house idiom for a list of named things: endpoints, exports, secrets, per-app links.
- **Concrete over adjectival.** "Drag-and-drop node graph persisted to SQLite" beats "a powerful and versatile tool". If a sentence would survive being moved to another repo, it is not saying anything.
- **Explain the why, not just the what.** The best sections in these repos are the ones titled like `## 🤔 Why a queue, not a direct call` — a decision, the two things that went wrong without it, and what the decision fixed. Every workspace has at least one of these in it; find it and write it down.
- **Present tense, second person** for instructions.
- **Every command copy-pasteable as written**, with a language tag on the fence. Always `bun` (or whatever the repo's package manager actually is), never `npm` unless that is genuinely what the repo uses.
- **Blockquote the traps.** `> `.env`, not `.dev.vars`: Wrangler reads either, but defining `.dev.vars` makes it ignore `.env` entirely.`
- No em-dash rationing and no hedging. These are written by someone who knows the repo.

## Refreshing an existing README

An old README is not rewritten from scratch, it is audited. The split is reliable:

| Usually still true — keep it | Usually a lie — regenerate it |
|---|---|
| Feature lists, screenshots, the project's story | Install steps and prerequisites |
| Hard-won gotchas and "why we do it this way" | Scripts tables, and every command in a fence |
| Architecture rationale | The project structure tree |
| Links to external docs | Dependency and stack lists |
| | Env var tables |
| | Deploy instructions |

**A README's biggest lie is its setup section**, because it was written once and never run again. Check every command against the `package.json` it claims to come from. Check every path in the tree against the filesystem. Check every env var against `lib/env.ts` or `wrangler.jsonc`.

Keep the voice of whatever is already there if it is close to the house style — a wholesale rewrite of prose that was fine is churn that buries the real corrections in the diff.

## Finish with the checks

A README whose links 404 is worse than no README. Before handing it over:

```bash
bash scripts/check-links.sh <repo-root>
```

It resolves every relative markdown link in every README and reports the ones that point at nothing. Then by hand:

- **Every command in a fence exists** in the `package.json` it belongs to. A `bun run codegen` that no longer exists is the most common stale line in these files.
- **Every workspace in the root's overview table exists**, and every workspace that exists is in the table.
- **Every path in the project tree exists.** The tree is the centerpiece of the root README and the first thing a reader tests against reality.
- **Every env var listed** appears in that workspace's `lib/env.ts`, `wrangler.jsonc` or `turbo.json`.
- **The per-app docs table links every workspace README you wrote**, and none that you did not.

Report what you checked. "Links resolve, scripts match package.json, tree matches the filesystem" is the sentence that ends this skill.
