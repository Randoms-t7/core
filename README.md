# Core

A deliberate pipeline for Claude Code. When you call it, Claude frames the goal, breaks it down,
audits which tools are really connected, researches and compares options, asks you for anything
missing, waits for your Go, delegates to specialist agents, has a separate agent verify the result,
and logs what it learned. When you don't call it, Claude behaves normally.

Use it for work where being right matters more than being fast: a launch, a migration, a vendor
choice, an audit. It is not for quick questions.

It ships as a Claude Code **plugin** from a **marketplace**: one command to install, one to update.

## Install

```
/plugin marketplace add Randoms-t7/core
/plugin install core@core-kit
```

Then, in the folder where you want to work:

```
/core:init My Project
```

## Use

| Command | What it does |
|---|---|
| `/core:init [name]` | Sets up a workspace in the current folder: `.core/` memory files, a short `CLAUDE.md`, permission guardrails, optional MCP wiring. Safe to re-run. |
| `/core:run [--gated\|--phase\|--auto] <goal>` | The full pipeline, paced phase by phase. `/core:run resume` continues the last plan after a pause. |
| `/core:audit` | Read-only health check: what is really connected, what is really live, what is broken. |
| `/core:lesson <text>` | Teaches the core a rule so it doesn't repeat a mistake. |
| `/core:evolve` | Reviews lessons and new Claude Code features and writes proposed improvements to Core itself. |

Type `/core` and the menu lists them all.

## The pipeline

A strict waterfall: five phases in order, and a stop after each one.

```
1 Requirements   load workspace → frame
2 Design         break down → capability audit → research & compare → agent plan + decision brief ── GATE: "Go"
3 Implementation execute (agents, parallel), task by task
4 Verification   independent verify
5 Close-out      report, log, hand over (deploying is a separate approval)
```

After every phase Core tells you what it did, what it found and what comes next, then waits for your
"Continue". A later discovery that breaks an earlier phase is a change request: Core stops and asks.

**Run modes.** `gated` (default) stops after every phase and every build task. `phase` stops after
every phase only. `auto` runs straight through. Ask for them in plain words or with a flag:
`/core:run --auto <goal>`. Set a default in `.core/status.md`. Even in `auto`, Core still stops for
any T2/T3 action, a blocking Access Request, a change request, a failed verification after two fix
loops, and anything that can't be undone.

**Agents.** Core isn't limited to one agent per role. It plans the work, then starts as many agents as
that work needs, merging tasks that share inputs, sizing each agent to its job, and showing you the
agent plan at the gate. See [the agent playbook](plugins/core/reference/agent-playbook.md).

The rule that matters most: **a missing tool is never faked.** If a step needs a key, account or MCP
server that isn't connected, Core writes an *Access Request* (what, why, the exact setup, the
narrowest permission, and a fallback ladder) and keeps working on everything that isn't blocked.

## How it is organised

Three layers, kept apart on purpose:

| Layer | Lives in | Why |
|---|---|---|
| **Engine** — skills, agents, tool catalog | this repo (the plugin) | Generic and versioned. Replaced on every update, so it holds no state. |
| **Workspace** — your rules, status, lessons, decisions | a folder per project, in `.core/` | Your data. Survives engine updates. One engine serves many projects. |
| **Guardrails** — permission rules, approval tiers | the workspace's `.claude/settings.json` and `CLAUDE.md` | A plugin can't ship permission rules, so `/core:init` writes them into the workspace. |

```
.claude-plugin/marketplace.json     the catalog (marketplace name: core-kit)
plugins/core/
  .claude-plugin/plugin.json        name, version
  skills/{run,init,audit,lesson,evolve}/SKILL.md
  skills/init/templates/            what /core:init copies into a workspace
  agents/{researcher,architect,creative-director,verifier,specialist}.md
  reference/tool-catalog.md         how to connect each known tool
  reference/agent-playbook.md       how many agents, how to brief them, how to keep cost down
docs/DESIGN.md                      why it is built this way, and the roadmap
docs/PRIVATE-WORKSPACE.md           how to keep your own data in a private repo beside this engine
scripts/check.sh                    JSON, frontmatter, secret and private-term checks (also run in CI)
```

## Make it yours

Keep this repo generic. Put anything specific to your business in a **private workspace repo** that
registers this plugin. See [docs/PRIVATE-WORKSPACE.md](docs/PRIVATE-WORKSPACE.md).

## Develop and release

1. Branch from `main`: `git switch -c next` (or a feature branch).
2. Edit under `plugins/core/`. Try it without installing:
   `claude --plugin-dir ./plugins/core` in a scratch workspace (a folder where you ran `/core:init`).
   Run `/reload-plugins` after edits.
3. Check: `bash scripts/check.sh`, then `claude plugin validate .` and `claude plugin validate ./plugins/core`.
4. Merge to `main`, bump `version` in `plugins/core/.claude-plugin/plugin.json`
   (users only receive a new copy when that string changes), tag it `v0.x.y`.
5. Users update with `/plugin marketplace update core-kit`.

To follow the development branch on a test machine: `/plugin marketplace add Randoms-t7/core#next`
(remove the stable one first — a marketplace name can be registered only once).

## Status

v0.2.1 — waterfall pacing and dynamic agents. See [docs/DESIGN.md](docs/DESIGN.md) for the design and roadmap.

MIT licensed.
