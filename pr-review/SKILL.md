---
name: pr-review
description: "Review a pull request, branch, or local diff for correctness, security, design, readability, and scalability, and return severity-labelled, ready-to-post comments with a merge verdict. Use when the user asks to review a PR or branch, wants a self-review before requesting reviewers, or wants a first pass to unblock a waiting PR."
---

# PR Review

The goal is a fast, trustworthy review: every comment the author reads should be worth acting on, and the author should know in one glance what blocks merge. A false positive costs a round-trip; a missed blocker costs an incident. Optimise for both, in that order of visibility.

Read-only. Never push, approve, request changes, or post comments without explicit user authorization for that PR.

## 1. Pin the change

- Resolve what to review: a PR number (`gh pr diff <n>`, `gh pr view <n>`), a branch or ref (`git diff <base>...HEAD`), or uncommitted work (`git diff HEAD`). With nothing given, use the current branch's PR base, else the merge-base with the default branch. State the choice.
- Fail fast on a bad ref or empty diff.
- Collect the intent: PR description, linked issue or Jira ticket, commit messages. This is the spec for the Correctness lens. If none exists, say so; don't invent one.
- Collect the standards: `CONTRIBUTING.md`, `AGENTS.md`/`CLAUDE.md`, lint and formatter configs. Anything tooling enforces is out of scope for comments.
- **Size gate.** Judge review effort, not raw line count: count distinct behaviours, files, and code paths touched. Repetitive or table-driven code (test case tables, generated code, mechanical renames) is cheap to review even when long; a short diff touching several subsystems is not. If the change is too much to hold in one review or mixes unrelated concerns, make "split this PR" the first finding with a proposed split. Keep reviewing, but say coverage is lower.

## 2. Review through five lenses

Each lens has a checklist under `references/`. Read the matching file before reviewing that lens.

| Lens | Question | Checklist |
|---|---|---|
| Correctness | Does it do what the intent says, for every input and state it will meet? | [correctness](references/correctness.md) |
| Security | Can an attacker or a mistake turn this into data loss, leak, or privilege gain? | [security](references/security.md) |
| Design | Is the change in the right place, with the right boundaries, for the next change too? | [design](references/design.md) |
| Readability | Can the next reader understand it without the author? | [readability](references/readability.md) |
| Scalability | What happens at 10x data, traffic, or concurrency? | [scalability](references/scalability.md) |

**Pick the lenses that apply.** Skip a lens when the change cannot touch its concern, and record the reason under "Not reviewed" (e.g. a test-only PR that calls no production I/O → Security and Scalability skipped). Never skip Correctness.

**How to run them:**

- **Low review effort** (one concern, few code paths, or long but repetitive): review inline, one lens at a time, writing each lens's findings before starting the next so one doesn't anchor the other.
- **High review effort, sub-agents available:** spawn the applicable lenses in parallel with fresh context, one Agent call each, in a single message. Group to save cost: `Correctness`, `Security`, `Scalability`, `Design + Readability`. Give each the diff command, the intent text, the standards files, its checklist path, and the finding format below. Cap each report at ~400 words.

Every lens reads surrounding code (callers, callees, schemas, tests) before flagging; the diff alone is not enough context.

## 3. Verify before reporting

For every candidate finding, try to disprove it: read the code path, check whether a guard exists elsewhere, check whether a test covers it. Then:

- **Keep** findings with a concrete failure scenario (input/state → wrong result) or a cited rule.
- **Downgrade** plausible-but-unproven findings to `question:`.
- **Drop** style preferences with no rule behind them, anything a linter or formatter enforces, and anything in lines the PR didn't touch unless the change makes it worse.

## 4. Label each finding

| Label | Meaning | Blocks merge? |
|---|---|---|
| `blocker` | Bug, security hole, data loss, broken contract, or missing requirement. | Yes |
| `should-fix` | Real cost (design debt, missing test for a risky path, perf cliff) but safe to ship. Fix now or file a follow-up. | No, author decides |
| `question` | Reviewer can't tell if it's right; author must answer. | Until answered |
| `nit` | Small readability polish. Max 5; drop the rest. | No |
| `praise` | Something worth repeating. At most 1–2, only when specific. | No |

Severity comes from impact, not lens. A readability issue is never a blocker; a scalability issue is a blocker only when realistic current load hits it.

Finding format (one per comment, ready to paste into GitHub):

```
**<label>** (<lens>) `path/to/file.ts:42`
<What is wrong, in one sentence.>
<Failure scenario or cited rule.>
<Suggested fix: a code snippet or one concrete instruction.>
```

## 5. Report

```
Reviewed: <PR #/ref> · <N> files · <+a/-b> · intent: <source or "none found">
Verdict: approve | approve with comments | request changes — <one-line reason>

## Blockers
## Should-fix
## Questions
## Nits
## Not reviewed
<generated files, areas skipped, lenses with low confidence, tools not run>
```

Verdict rule: any `blocker` → request changes. Unanswered `question` on a risky path → request changes. Otherwise approve, with comments if anything remains.

If the user authorizes posting, use the installed **gh-axi** skill to post findings as inline review comments on the exact lines, and the verdict as the review body. Post `nit`s in one batched comment, not one per line.
