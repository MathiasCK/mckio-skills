# The root

What `mckio new repo` emits, and what to write by hand if the CLI is unavailable. Read it to understand the generated repo before extending it.

## Layout

```
<repo>/
├── apps/
├── packages/
├── .github/workflows/ci.yml
├── .vscode/{settings,extensions}.json
├── biome.json
├── bunfig.toml
├── package.json
├── tsconfig.base.json
├── turbo.json
├── bun.lock
├── LICENSE
└── README.md
```

Both `apps/` and `packages/` exist from the start, even with one app in one and nothing in the other. Retrofitting the layout later means touching every import path in the repo.

That tree assumes Bun. On pnpm, `bunfig.toml` is gone, `bun.lock` becomes `pnpm-lock.yaml`, and a `pnpm-workspace.yaml` joins them — see *If not Bun* below.

## package.json

Private, unversioned, no dependencies of its own beyond the toolchain:

```json
{
	"name": "@<scope>",
	"private": true,
	"description": "<one sentence — what the repo is>",
	"keywords": ["<scope>", "monorepo", "turborepo", "bun", "workspaces", "nextjs", "typescript"],
	"license": "MIT",
	"author": "<author>",
	"workspaces": ["apps/*", "packages/*"],
	"packageManager": "bun@1.2.16",
	"scripts": {
		"build": "turbo run build",
		"dev": "turbo run dev",
		"typecheck": "turbo run typecheck",
		"test": "turbo run test",
		"web": "bun run dev --filter=@<scope>/web",
		"lint": "biome check .",
		"format": "biome check --write ."
	},
	"devDependencies": {
		"@biomejs/biome": "2.6.11",
		"turbo": "^2.11.13"
	}
}
```

Each app gets a shortcut script named after it (`"web"`, `"worker"`, `"api"`) so a single workspace can be started without remembering the filter syntax.

`lint` and `format` call Biome directly rather than going through Turbo: Biome is fast enough that the task graph buys nothing, and a repo-wide format wants to be one process.

## bunfig.toml

```toml
[install]
saveTextLockfile = true
```

Without it Bun may write the binary `bun.lockb`. The house stack commits the **text** lockfile, so this file goes in before the first `bun install`. If a binary lockfile already exists, delete it and reinstall.

## If not Bun

Round 1 Q2 can come back pnpm. `mckio new repo --pm=pnpm` does all of this for you — the table is here so you can read the generated repo, and so the by-hand path has a checklist. It is not a one-line swap: six things move, and missing one leaves a repo that works locally and breaks in CI.

| | Bun | pnpm |
|---|---|---|
| Workspace declaration | `"workspaces": ["apps/*", "packages/*"]` in `package.json` | `pnpm-workspace.yaml` with `packages:` — **and the `workspaces` key comes out of `package.json`**, pnpm ignores it |
| `packageManager` | `bun@1.2.16` | `pnpm@<current>` |
| Lockfile | `bun.lock` (text, via `bunfig.toml`) | `pnpm-lock.yaml` |
| `bunfig.toml` | Required, for the text lockfile | **Delete it.** It is Bun-only and silently does nothing |
| Root scripts | `bun run dev --filter=@scope/web` | `pnpm dev --filter=@scope/web` |
| CI setup | `oven-sh/setup-bun@v2` with `bun-version-file: package.json` | `pnpm/action-setup@v4` **then** `actions/setup-node@v4` with `cache: pnpm` |

The CI swap is two steps, not one, and the order matters — `setup-node`'s pnpm cache needs pnpm already on the PATH:

```yaml
      - uses: pnpm/action-setup@v4

      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: pnpm

      - name: Install
        run: pnpm install --frozen-lockfile
```

`workspace:^` for internal dependencies works identically in both, so nothing in `packages/` changes.

Two behavioural differences worth saying out loud before the choice is made:

- **pnpm's `node_modules` is symlinked and strict; Bun's is hoisted.** A package that imports something it never declared works under Bun and fails under pnpm. That is pnpm being right, but it means a dependency the house stack usually gets away with may need declaring.
- **pnpm has no runtime.** `bun --watch`, `bun --hot` and running a `.ts` entry point directly all disappear; a standalone server needs `tsx` or `node --watch` with a build. Next apps and Workers are unaffected, since `next dev` and `wrangler dev` bring their own.

Everything else in this file — `turbo.json`, `tsconfig.base.json`, the package shape, Biome — is identical either way.

## turbo.json

```json
{
	"$schema": "https://turbo.build/schema.json",
	"ui": "tui",
	"globalDependencies": ["tsconfig.base.json"],
	"tasks": {
		"build": {
			"dependsOn": ["^build"],
			"outputs": [".next/**", "!.next/cache/**", "dist/**"]
		},
		"dev": {
			"cache": false,
			"persistent": true
		},
		"typecheck": {
			"dependsOn": ["^build"],
			"inputs": ["$TURBO_DEFAULT$", "!**/*.tsbuildinfo"]
		},
		"test": {
			"dependsOn": ["^build"]
		}
	}
}
```

Then one override per app that reads environment variables, for **both** `build` and `dev`:

```json
"@<scope>/web#build": {
	"dependsOn": ["^build"],
	"outputs": [".next/**", "!.next/cache/**"],
	"env": ["API_URL", "NEXT_PUBLIC_SITE_URL"]
},
"@<scope>/web#dev": {
	"cache": false,
	"persistent": true,
	"env": ["API_URL", "NEXT_PUBLIC_SITE_URL"]
}
```

**A var missing from the `env` array is the classic Turbo bug**: the build is cached against inputs that do not include it, so changing the value replays a stale build and nothing you do appears to take effect. Every var in `lib/env.ts` goes in both arrays.

`globalDependencies` on `tsconfig.base.json` busts every cache when the shared compiler options change. `"ui": "tui"` gives the per-task panes.

## tsconfig.base.json

Shared compiler options only — no `paths`, no `include`. Each workspace extends it and adds its own `~/*` mapping, because the alias points at that workspace's `src/`.

```json
{
	"$schema": "https://json.schemastore.org/tsconfig",
	"compilerOptions": {
		"strict": true,
		"esModuleInterop": true,
		"skipLibCheck": true,
		"forceConsistentCasingInFileNames": true,
		"module": "ESNext",
		"moduleResolution": "bundler",
		"resolveJsonModule": true,
		"isolatedModules": true
	}
}
```

## A shared package

Raw `.ts`, no build step, no `dist/`. The consumer's bundler compiles it.

```json
{
	"name": "@<scope>/schemas",
	"version": "1.0.0",
	"private": true,
	"description": "<what is shared, concretely>",
	"main": "./src/index.ts",
	"types": "./src/index.ts",
	"module": "./src/index.ts",
	"exports": {
		".": {
			"types": "./src/index.ts",
			"default": "./src/index.ts"
		}
	},
	"scripts": { "typecheck": "tsc --noEmit" },
	"dependencies": { "zod": "^4.4.3" },
	"devDependencies": { "typescript": "^5" }
}
```

Consumers depend on it with `"@<scope>/schemas": "workspace:^"`. A package that ships CSS, or that is published rather than internal, is the one case that earns a build step.

**Do not create packages on spec.** `packages/utils` with three helpers in it, imported by one app, is worse than those helpers living in that app's `lib/`. Shared code earns a package the moment a *second* workspace imports it — types and zod schemas first, since those are what drift hardest when copied.

## Biome and Tailwind together

`assets/biome.root.json` uses `linter.rules.preset`, which needs **Biome 2.6 or newer**. On 2.0.x it fails to deserialize and nothing runs.

If any workspace uses Tailwind v4, the root `biome.json` also needs:

```json
"css": { "parser": { "tailwindDirectives": true } }
```

## .gitignore

One root file, not one per workspace. `assets/gitignore` covers `node_modules`, `.next`, `.turbo`, `.env*`, `.vercel` and `*.tsbuildinfo`. After any later change, verify with `git status --ignored --short` that nothing tracked is now ignored and nothing generated is still tracked.
