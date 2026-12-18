# A Cloudflare Worker

What `mckio new worker` emits, and the shapes to match when extending it. A Worker on this stack is a small, single-purpose service: a webhook receiver, a queue consumer, a scheduled job, a proxy. Anything that wants a page belongs in the Next app.

## Layout

```
apps/worker/
├── src/index.ts
├── wrangler.jsonc
├── tsconfig.json
├── worker-configuration.d.ts   # generated — `bun run types`
├── package.json
└── README.md
```

## package.json

```json
{
	"name": "@<scope>/worker",
	"private": true,
	"version": "0.1.0",
	"description": "<one sentence — what it does and who calls it>",
	"keywords": ["<scope>", "cloudflare", "workers", "wrangler", "hono"],
	"scripts": {
		"dev": "wrangler dev",
		"deploy": "wrangler deploy",
		"typecheck": "tsc --noEmit",
		"types": "wrangler types"
	},
	"dependencies": {
		"@mckio/utils": "^0.4.0",
		"hono": "^4.6.14",
		"ofetch": "^1.4.1"
	},
	"devDependencies": {
		"typescript": "^5",
		"wrangler": "^4.42.0"
	}
}
```

`bun run types` regenerates `worker-configuration.d.ts` from the bindings in `wrangler.jsonc`. **Re-run it every time a binding changes**, or `Env` lies and `typecheck` passes against a shape the runtime will not provide. The generated file is committed, and Biome ignores it (`"!**/worker-configuration.d.ts"` in `files.includes`).

## wrangler.jsonc

JSONC, not TOML — the comments are how secrets get documented.

```jsonc
{
	"$schema": "../../node_modules/wrangler/config-schema.json",
	"name": "<scope>-worker",
	"main": "src/index.ts",
	"compatibility_date": "<today>",
	"compatibility_flags": ["nodejs_compat"],
	"observability": {
		"enabled": true,
		"head_sampling_rate": 1
	},
	"vars": {
		"UPSTREAM_URL": "https://example.com"
	}
	// Secrets — `wrangler secret put <NAME>`:
	//   WORKER_SECRET      what the caller presents to this Worker
	//   UPSTREAM_SECRET    what this Worker presents upstream
}
```

- `$schema` points into the hoisted `node_modules`, so the editor validates against the installed Wrangler.
- `compatibility_date` is **today's date at scaffold time**, never copied from another repo.
- `observability` on from the start, so the first production problem has logs to look at.
- `vars` are public configuration and live in the file. **Secrets never do** — they go in via `wrangler secret put`, and the comment block is the only record of which ones exist.

Bindings each add a block: `queues.producers` / `queues.consumers`, `kv_namespaces`, `d1_databases`, `r2_buckets`, `durable_objects.bindings`. A queue consumer always sets `max_retries` and a `dead_letter_queue` — a poison message that retries forever is how a queue silently stops.

## tsconfig.json

```json
{
	"extends": "../../tsconfig.base.json",
	"compilerOptions": {
		"target": "ES2022",
		"lib": ["ES2022"],
		"noEmit": true,
		"jsx": "react-jsx",
		"jsxImportSource": "hono/jsx",
		"types": ["./worker-configuration.d.ts"]
	},
	"include": ["src/**/*.ts", "worker-configuration.d.ts"],
	"exclude": ["node_modules"]
}
```

`lib` is `["ES2022"]` with no `dom` — a Worker has no DOM, and including it hides real errors behind globals that will not exist at runtime. The `jsx` lines only matter if the Worker renders anything; drop them if it does not.

## src/index.ts

Hono, unless the Worker has exactly one route and no middleware.

```ts
import { tryCatch } from "@mckio/utils";
import { Hono } from "hono";
import { ofetch } from "ofetch";

const app = new Hono<{ Bindings: Env }>();

app.post("/webhook", async (c) => {
	const [result, error] = await tryCatch(handle(c.env, await c.req.json()));

	if (error) {
		console.error(JSON.stringify({ message: "webhook failed", error: String(error) }));

		return c.json({ ok: false }, 500);
	}

	return c.json({ ok: true, result });
});

export default app;
```

A Worker with more than one trigger exports an object instead:

```ts
export default {
	fetch: app.fetch,
	queue: handleQueue,
	scheduled: handleScheduled,
} satisfies ExportedHandler<Env>;
```

`Env` is the generated type — do not hand-write it.

## Things that bite

- **Logging is `console` plus JSON, not a logger import.** `@mckio/utils/logger` is built for Node and Next; in a Worker, one `console.log(JSON.stringify(data))` helper is enough and keeps the bundle empty. Cloudflare's dashboard parses the JSON.
- **Comparing secrets with `===` leaks timing.** Hash both sides first, then `crypto.subtle.timingSafeEqual` — comparing raw strings of different lengths is observable.
- **`nodejs_compat` is not free.** Add it when something genuinely needs a Node built-in; a Worker that only uses `fetch` and Web Crypto should not carry the flag.
- **The dead-letter queue has to exist before the consumer references it.** Create it with `wrangler queues create <name>-dlq`, or the first deploy fails.
- **Workers do not read `.env`.** Local values come from `.dev.vars`, which is gitignored; production values come from `wrangler secret put`.
