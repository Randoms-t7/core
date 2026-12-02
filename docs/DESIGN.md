# Core — design notes

## The problem
A project run mostly by Claude didn't work well. The usual causes, which Core is built to remove:

| Failure | What it looks like | Core's answer |
|---|---|---|
| Missing access | Claude improvises, mocks, or claims it did something it couldn't | Capability audit + **Access Request** with exact setup and a fallback ladder |
| Vague goal | Output is plausible but not what was wanted | Frame step: success criteria a stranger could check |
| No verification | The builder says "done" and nobody checks | Separate read-only **verifier** agent that never sees the builder's reasoning |
| No memory | The same mistake twice | `.core/lessons.md`, read before planning; `/core:lesson`; `/core:evolve` |
| Wrong autonomy | Either asks about everything or acts on production unasked | **Approval tiers** T0–T3, backed by permission rules, plus a decision brief with a Go gate |
| Wrong tool | First idea wins | Compare 2–3 options, search for existing solutions before building |

## Principles
1. **Called, not ambient.** Pipeline skills set `disable-model-invocation`, so they run only when you
   type them. The plugin adds roughly 500 tokens to a session (command and agent descriptions); the
   full instructions load only when used. The short workspace `CLAUDE.md` is the only always-on text.
2. **Engine ≠ state ≠ guardrails.** Updates replace the plugin cache, and a plugin can't ship
   permissions, so state lives in `.core/` and guardrails in the workspace settings.
3. **"No limits" means no capability gaps, not no approvals.** Claude may ask for any tool it needs;
   it may not act beyond its tier without a Go.
4. **Gates, not vibes.** The decision brief waits for approval. The riskiest commands (push, deploy,
   migrations, `rm -rf`) also prompt via permission rules.
5. **The builder never grades its own work.**
6. **Pausable.** `plan.md` records state, so a pause for a key or an approval resumes with
   `/core:run resume`, even in a new session.
7. **Boring distribution.** Plugin from a git marketplace, semver, one update command.

## The pipeline (`/core:run`)
```
Phase 1 Requirements    0 load workspace → 1 frame                              ─ report, wait
Phase 2 Design          2 break down → 3 capability audit (Access Requests)
                        → 4 research & compare → 5 agent plan + decision brief  ─ GATE: "Go"
Phase 3 Implementation  6 execute (agents, parallel), task by task              ─ checkpoints, report, wait
Phase 4 Verification    7 independent verify (≤2 fix loops)                     ─ report, wait
Phase 5 Close-out       8 close out & log; deploying is a separate T2 "Go"
```

### Why a strict waterfall
The first version ran from a goal to a result with one approval in the middle. For high-stakes work
that is too coarse: the user couldn't see what was happening or redirect before the next phase began.
A waterfall fits because Core is only used when being right matters more than being fast, and
because each phase produces something a person can judge (requirements, a design, a build, a test
result) before more work depends on it.

- **Stop after every phase** with a fixed report: done, found, plan status, next, needs you.
- **Change requests, not drift.** If later work invalidates an earlier phase, Core stops and says which
  phase reopens.
- **Modes, like permission modes.** `gated` (default), `phase`, `auto`. The user has to ask for the
  looser modes in words; Core never infers them. They are switchable mid-run.
- **Hard stops in every mode:** T2/T3 actions, a blocking Access Request, a change request, a failed
  verification after two loops, anything irreversible. `auto` removes routine pauses, not approvals.

### Dynamic agents
One agent per role is the wrong unit. The unit is the work item. Core builds the agent plan from the
sub-task tree: merge items that share a role and inputs, split items that are independent, skip agents
for one-or-two-call jobs, run independent agents in parallel (default cap 5). Cost control comes from a
shared `context.md`, briefs that pass paths and not contents, the cheapest model that is reliable for
each job, stop conditions, and capped reports. Claude Code loads agent files at session start, so Core
doesn't write new agent files mid-run; it creates new kinds of worker by briefing `core:specialist`,
and `/core:evolve` promotes recurring ones to named agents. Details in
`plugins/core/reference/agent-playbook.md`.

## Public engine, private workspace
The engine is generic and public. Everything specific to a business lives in a private workspace
repo that registers the plugin (see `PRIVATE-WORKSPACE.md`). Updates flow one way: the engine
improves, workspaces pick it up with `/plugin marketplace update core-kit`. A lesson learned in a
workspace that would help everyone is turned into a proposal by `/core:evolve`, rewritten without
the private specifics, and merged into the engine. `scripts/check.sh` (JSON, frontmatter, secrets,
optional private-term guard) runs locally and in CI so nothing private reaches the public repo.

## Why not one big always-on CLAUDE.md
A common first attempt puts the whole "brain" in a root `CLAUDE.md`. It works, but:

| Single-file approach | Core |
|---|---|
| Loaded on every message, so quick questions pay for the full protocol | Pipeline skills run only when typed; only a short `CLAUDE.md` is always on |
| A hand-written tool list goes stale and Claude trusts it | `/core:audit` and step 3 of `/core:run` check what is connected right now |
| Delegation with no independent check | A read-only verifier that never sees the builder's reasoning |
| Copied between projects by hand | Plugin + marketplace + semver; one update command |
| Hard-coded tool recipes (for example the original npm GitHub MCP server, which has since been deprecated in favour of GitHub's own) | Recipes live in `tool-catalog.md` and are re-checked against vendor docs at run time |

## Honest limits
- Permission "ask" rules match common command forms (`git push …`); they are a guard, not a
  security boundary. Use scoped tokens and read-only database servers as the real boundary.
- A plugin can't add to `CLAUDE.md` or ship permissions; `/core:init` writes them once per workspace.
- Cloud sessions (claude.ai/code) don't load plugins from local settings.
- Prompted discipline isn't guaranteed. Gates and independent verification reduce the failure rate;
  they don't make it zero. `/core:lesson` and `/core:evolve` are how it gets better.
- Tool URLs in `reference/tool-catalog.md` go stale; the pipeline re-checks them against vendor docs.

## Roadmap
- **0.1** — run, init, audit, lesson, evolve; four agents; tool catalog.
- **0.2** — this release: strict waterfall pacing with run modes; dynamic agent plan and `specialist` agent.
- **0.3** — eval scenarios (Claude Code has a plugin-evals feature) so every release is tested
  against past failures, including whether the phase stops are honoured; named agents promoted from
  recurring specialist briefs (ops, SEO, legal-check).
- **0.4** — optional hooks (e.g. block secrets in commits) once they can be made cross-platform.
- **0.5** — workspace presets per venture; an MCP server of our own for tools no vendor ships.
- Always — `/core:evolve` feeds the next release from real lessons.
