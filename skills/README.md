# 🧠 Skills

One folder per skill: a `SKILL.md` plus the references, assets and scripts it needs. See [`CLAUDE.md`](../CLAUDE.md) for what to update when you add one.

| Skill | What it does |
| --- | --- |
| [`create-project`](create-project/SKILL.md) | 🌱 Scaffolds a new repo from nothing: grills you about the shape (monorepo, which apps, Tailwind, `@mrpc/core`, bindings), then builds it — Turborepo + Bun root, Next apps, Cloudflare Workers, shared packages |
| [`readmes`](readmes/SKILL.md) | 📝 Writes or refreshes a repo's README set — the root one with its overview table, annotated tree and stack list, plus one per workspace — then checks every link, command and path against the repo |
| [`repo-upgrades`](repo-upgrades/SKILL.md) | 🏗️ Rebuilds an older repo onto the current house stack: monorepo layout, Vite/CRA → Next App Router, Zustand/Context → Jotai, an `@mrpc/core` data layer, Prettier/ESLint → Biome, a dead-weight pass, and emoji-rich READMEs |
