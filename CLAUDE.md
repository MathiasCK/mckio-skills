# Working in this repo

Skills live one level deep under `skills/`, one folder per skill, kebab-case, named exactly what the agent invokes. No bucket folders — add them when the count makes a flat list unreadable, not before.

A skill folder is:

```
skills/<name>/
├── SKILL.md       # required — frontmatter `name` + `description`, then the instructions
├── references/    # optional — the long shapes, read on demand
├── assets/        # optional — copy-ready files
└── scripts/       # optional — deterministic logic the agent shells out to
```

`SKILL.md`'s `description` is the only thing the model sees when deciding whether to load the skill. Write it as triggers, not a summary: the phrases the user will actually type, and the situations where the skill applies.

## When a skill is added, renamed or removed

Four things move together. A skill that is in one but not the others is a repo that lies:

1. The folder under `skills/`.
2. Its entry in `.claude-plugin/plugin.json`'s `skills` array.
3. Its row in [`skills/README.md`](./skills/README.md) and in the root [`README.md`](./README.md), with the name linked to its `SKILL.md`.
4. `bun run link` — re-runs [`scripts/link-skills.sh`](./scripts/link-skills.sh), which symlinks every skill into `~/.claude/skills`.

The symlink is why this repo is the single source of truth: `~/.claude/skills/<name>` points in here, so editing a skill means editing it once, and a `git pull` updates what the agent loads. The script backs up a real directory it finds in the way rather than deleting it.

Run `claude plugin validate . --strict` after touching either manifest.

**Bump `version` in `.claude-plugin/plugin.json` whenever a skill changes.** A marketplace install only reinstalls when that field moves, so a skill edited without a bump reaches nobody who installed the plugin. There are no changesets here: it is a hand-bump, and it belongs in the same commit as the change. Keep `package.json`'s `version` in step with it.

## House packages come first

Every skill that writes TypeScript reaches for Mathias' own packages before anything off npm, and they live in `~/Documents` as well as on npm — **read the source there** when an API question comes up, since a published README can lag:

| Package        | Source                    | For                                           |
| -------------- | ------------------------- | --------------------------------------------- |
| `@mrpc/core`   | `~/Documents/mrpc`        | End-to-end typed RPC                          |
| `@mckio/utils` | `~/Documents/mckio-utils` | `tryCatch`, `AsyncReturnType`, `createLogger` |
| `@mckio/next`  | `~/Documents/mckio-next`  | `createSeo()` at `/seo`                       |
| `@mckio/cli`   | `~/Documents/mckio-cli`   | `mckio env:pull` for Doppler secrets          |

A skill that reaches for `neverthrow` where `tryCatch` fits, or hand-rolls metadata where `createSeo()` fits, is wrong even if the code works.

## Conventions

`~/.claude/rules/typescript.md` and `~/.claude/rules/style.md` apply to every line of code a skill writes, and to this repo's own files: arrow functions, `const` by default, named exports, kebab-case filenames, `~/` over relative paths, no `any`, no comments on ordinary functions. CSS uses native nesting, mobile-first, 2-space indent.

Prose in `SKILL.md` and the READMEs is the `@emeline` house voice — see [`skills/repo-upgrades/references/readme-style.md`](./skills/repo-upgrades/references/readme-style.md). Emoji as signposts on headings, tables wherever the content is two-dimensional, concrete over adjectival.

## Never commit

Do not run `git commit` in this repo or any repo a skill touches. A commit made by the agent carries a `Co-Authored-By: Claude` trailer, and these are public repos being shown to employers. Stage the work, hand over the message, and wait.
