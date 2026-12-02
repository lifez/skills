# Scalability checklist

Ask: what happens at 10x the rows, requests, users, or concurrent workers? Estimate realistic sizes from the codebase (table, payload, traffic) before flagging. A scalability issue is a `blocker` only when current or near-term load hits it; otherwise `should-fix` with the threshold where it breaks.

## Database
- N+1 queries: a query inside a loop, or lazy-loaded relations in a list.
- Queries filtering or sorting on columns without an index; new query patterns needing a new index.
- Unbounded `SELECT` with no `LIMIT` / pagination; `OFFSET` pagination on large tables.
- Loading whole tables or large result sets into memory.
- Long transactions or locks held across network calls.
- Migrations that rewrite or lock large tables during deploy.

## Algorithmic
- Nested loops over collections that grow with data (O(n²) lookups that a map/set would fix).
- Repeated work in a loop that could be hoisted or cached.
- Sorting or serialising large structures on every request.

## I/O and network
- Sequential remote calls that could run concurrently or be batched.
- Calls to external services without timeout, retry with backoff, or circuit breaking.
- Chatty APIs: many small requests where one batched request would do.
- Large payloads returned without pagination, field selection, or compression.

## Resources
- Unbounded in-memory caches, queues, or buffers.
- Connections, file handles, or goroutines/threads/promises created per item without a pool or concurrency limit.
- Memory leaks: listeners, intervals, subscriptions never cleaned up.

## Concurrency and multiple instances
- In-process state (memory cache, local file, singleton counter) that breaks when the service runs on more than one instance.
- Cron/scheduled jobs that run on every instance instead of once.
- Hot keys or hot rows that every request contends on.

## Frontend
- Rendering large lists without virtualisation; re-renders on every keystroke; large bundles added for a small feature.

## Observability
- New hot path or background job with no metric, log, or trace to tell when it degrades.
