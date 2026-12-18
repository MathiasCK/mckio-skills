# 🧠 mckio-skills

Agent skills for [Claude Code](https://claude.com/claude-code) — the house stack written down, so every repo gets built the same way by hand or by agent.

## 📖 Overview

One folder per skill under [`skills/`](skills), each a `SKILL.md` plus whatever references, assets and scripts it needs. They install two ways: as a plugin, or as symlinks straight out of this repo.

| Skill                                            | What it does                                                                                                                                                                     |
| ------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`repo-upgrades`](skills/repo-upgrades/SKILL.md) | 🏗️ Rebuild an older repo onto the current house stack — Turborepo + Bun workspaces, Next App Router, Jotai + TanStack Query, `@mrpc/core`, Biome, `~/` alias, emoji-rich READMEs |

## 📁 Project structure

```
mckio-skills/
├── skills/
│   └── repo-upgrades/            # 🏗️ the house-stack rebuild
│       ├── SKILL.md              #    the instructions the agent loads
│       ├── references/           #    stack.md (concrete file shapes), readme-style.md
│       └── assets/               #    copy-ready biome.json, tsconfig.base.json, .vscode
├── scripts/
│   └── link-skills.sh            # 🔗 symlinks every skill into ~/.claude/skills
├── .claude-plugin/
│   ├── plugin.json               # 📦 the plugin manifest — lists the shipped skills
│   └── marketplace.json          # 🏪 this repo as its own marketplace
├── CLAUDE.md                     # 🤖 conventions for working in here
└── biome.json                    # 🧹 formatter + linter
```

## 🚀 Getting started

Prerequisites: [Bun](https://bun.sh) `1.2.16+`.

**As symlinks** — the way to use these while you're still editing them. Each skill in `~/.claude/skills` becomes a link into this repo, so a `git pull` updates what the agent loads:

```bash
git clone https://github.com/MathiasCK/mckio-skills.git
cd mckio-skills
bun install
bun run link
```

**As a plugin** — the way to install them somewhere you won't be editing:

```bash
/plugin marketplace add MathiasCK/mckio-skills
/plugin install mckio-skills@mckio
```

## 🧰 Scripts

| Command          | What it does                                                                      |
| ---------------- | --------------------------------------------------------------------------------- |
| `bun run link`   | Symlink every skill into `~/.claude/skills` (re-run after adding or renaming one) |
| `bun run format` | Biome, writing fixes                                                              |
| `bun run lint`   | Biome check, no writes                                                            |

## 🏠 House packages

The skills here assume Mathias' own packages, and reach for them before anything off npm:

| Package                                                   | What it gives you                                                          |
| --------------------------------------------------------- | -------------------------------------------------------------------------- |
| [`@mrpc/core`](https://github.com/MathiasCK/mrpc)         | End-to-end typed RPC, zero dependencies                                    |
| [`@mckio/utils`](https://github.com/MathiasCK/mcko-utils) | `tryCatch`, `AsyncReturnType`, and a structured JSON logger                |
| [`@mckio/next`](https://github.com/MathiasCK/mcko-next)   | `createSeo()` — canonical + hreflang, OG/Twitter, sitemap, robots, JSON-LD |
| [`@mckio/cli`](https://github.com/MathiasCK/mckio-cli)    | `mckio env:pull` — a Doppler config onto disk, atomically                  |

## 🙏 Credits

The repo shape — flat skills, a plugin manifest, a link script, conventions in `CLAUDE.md` — follows [Matt Pocock's skills repo](https://github.com/mattpocock/skills). The skills themselves are their own thing.
