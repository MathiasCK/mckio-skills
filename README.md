# 🧠 mckio-skills

Agent skills for [Claude Code](https://claude.com/claude-code) — my house stack and workflows written down, so the work comes out the same whether I do it or an agent does.

Each one encodes a decision I'd otherwise re-explain every time: what stack a new repo gets, how a migration is sequenced, how a support ticket gets broken down, what a good README looks like. The ones that write TypeScript reach for my own packages ([`@mrpc/core`](https://github.com/MathiasCK/mrpc), [`@mckio/utils`](https://github.com/MathiasCK/mcko-utils), [`@mckio/next`](https://github.com/MathiasCK/mcko-next), [`@mckio/cli`](https://github.com/MathiasCK/mckio-cli)) and my defaults: Turborepo + Bun workspaces, Next.js App Router, Biome, zod, `~/` imports. That is the point — opinionated skills produce consistent work. Fork them and swap the opinions for your own.

## 🛠️ Skills

| Skill | What it does |
| --- | --- |
| [`create-project`](skills/create-project/SKILL.md) | 🌱 Scaffolds a new repo from nothing: grills you about the shape (monorepo, which apps, Tailwind, `@mrpc/core`, bindings), then builds it — Turborepo + Bun root, Next apps with the `page.tsx` re-export and Unsuspended/Suspense/Skeleton triple, Cloudflare Workers, shared packages. |
| [`readmes`](skills/readmes/SKILL.md) | 📝 Writes or refreshes a repo's README set — the root one with its overview table, annotated tree and stack list, plus one per workspace — then checks every link, command and path against the repo |
| [`repo-upgrades`](skills/repo-upgrades/SKILL.md) | 🏗️ Rebuilds an older repo onto the current house stack: monorepo layout, Vite/CRA → Next App Router, Zustand/Context → Jotai, an `@mrpc/core` data layer, Prettier/ESLint → Biome, a deliberate dead-weight pass, and emoji-rich READMEs. One commit per step, and it stops for you to run each one. |

## 📦 Install

Two routes. **Pick one per machine** — install both and every skill loads twice.

<details>
<summary><strong>As a plugin</strong> — for using the skills</summary>

```bash
claude plugin marketplace add MathiasCK/mckio-skills
claude plugin install mckio-skills@mckio
```

Updates when the plugin's `version` is bumped. The skills are read-only here, which is what you want unless you're editing them.

</details>

<details>
<summary><strong>As symlinks</strong> — for editing the skills</summary>

```bash
git clone https://github.com/MathiasCK/mckio-skills.git
cd mckio-skills
bun install
bun run link
```

Every skill in `~/.claude/skills` becomes a link into the clone, so there is one copy, you edit it in place, and `git pull` updates what the agent loads. Re-run `bun run link` after adding or renaming a skill.

</details>

## 🙏 Credits

The repo shape — flat skills, a plugin manifest, a link script, conventions in [`CLAUDE.md`](CLAUDE.md) — follows [Matt Pocock's skills repo](https://github.com/mattpocock/skills), which is worth your time. The skills themselves are their own thing.
