# README style

Emoji-rich, scannable, structural. The model is the `@emeline` root README. A reader should understand what the repo is and where everything lives without opening a single file.

## Root README

1. **`# 🛍️ Title`** — one emoji, then one sentence saying what the repo is and who it is for.
2. **`## 📖 Overview`** — a line about the Turborepo/Bun setup, then a table of workspaces:

   | App                    | What it is                                                |
   | ---------------------- | --------------------------------------------------------- |
   | [`apps/web`](apps/web) | `@scope/web` — one sentence, concrete about what it does. |

3. **`## 📁 Project Structure`** — a fenced tree with an emoji and an inline comment on each meaningful entry. This is the centerpiece; make it genuinely informative:

   ```
   node-editor/
   ├── apps/
   │   ├── web/                      # ▲ @node-editor/web — the Next.js app
   │   │   ├── app/                  #    route tree — page.tsx files are re-exports
   │   │   ├── components/pages/     #    the real page components
   │   │   ├── data/                 # 🔌 mrpc routers — the only code that knows the API exists
   │   │   └── lib/                  #    env, seo, constants
   │   └── api/                      # 🖥️ .NET 8 — EF Core + SQLite + JWT
   ├── packages/
   │   └── schemas/                  # 📦 zod schemas shared across workspaces
   ├── turbo.json                    # ⚙️ task pipeline
   └── biome.json                    # 🧹 formatter + linter
   ```

4. **`## 🚀 Getting started`** — prerequisites (with versions), then numbered steps. Always `bun`, never `npm`.
5. **`## 🧰 Scripts`** — a table of root scripts: command, what it does.
6. **`## 🛠️ Stack`** — grouped bullets with links, one line each on why it's there.
7. Anything genuinely non-obvious: deploy, env vars, gotchas.

## Workspace READMEs

Same voice, narrower: what this workspace is, its own structure, its own scripts, its own env vars, and the traps specific to it. Link back to the root.

## Voice

- Emoji as **signposts** on headings and tree entries, not decoration sprinkled through sentences.
- Tables over prose whenever the content is two-dimensional.
- Concrete. "Drag-and-drop node graph persisted to SQLite" beats "a powerful and versatile tool".
- Present tense, second person for instructions.
- Code fences carry a language tag, and every command is copy-pasteable as written.

## Refreshing an old README

Keep what is still true — feature lists, screenshots, the project's story. Replace: install steps, prerequisites, scripts, structure, the dependency table. An old README's biggest lie is usually its setup section.
