---
name: run
description: The full Core pipeline for important or unfamiliar work. Frames the goal, breaks it down, audits which tools are really connected, researches and compares options, asks for anything missing, waits for a Go, delegates to specialist agents, verifies independently, and logs what it learned.
argument-hint: "<goal in plain words> | resume"
disable-model-invocation: true
effort: high
---

# Core pipeline

Goal: $ARGUMENTS

Accuracy beats speed here. Take the time each step needs. Don't skip a step; if one truly doesn't
apply, write "n/a because …". The always-on rules in the workspace `CLAUDE.md` (never fake it, facts
from sources, secrets, approval tiers) apply to every step.

## 0. Load the workspace
- If `.core/` doesn't exist in the current folder, stop and tell the user to run `/core:init` first.
- If the goal is `resume` or empty, find the newest `.core/work/*/plan.md`, read it, say which plan
  you resumed, and continue from its first unchecked step.
- Otherwise read `.core/status.md` (what is on hold), `.core/lessons.md`, `.core/tool-registry.md`
  and `.core/business-rules.md`. Also read `.core/brand-identity.md` if the goal touches design or
  content, and `.core/stack-and-infra.md` if it touches code, data or hosting. Plan around anything
  status.md puts on hold.
- Create `.core/work/<YYYY-MM-DD>-<slug>/plan.md` and keep it current: goal, success criteria, the
  step checklist, open Access Requests, decisions. This file lets the work pause for a key or an
  approval and resume in a later session.

## 1. Frame
- Restate the goal in one sentence.
- Write success criteria as a checklist a stranger could verify ("done means …").
- List constraints, assumptions, unknowns, and the highest approval tier any step will need.
- Ask questions only when the answer would change the plan (max 3, with AskUserQuestion). Otherwise
  proceed and state your assumptions.

## 2. Break down
Produce a tree of sub-tasks tagged [Research] [Design] [Build] [Ops] [Verify], with dependencies,
and mark which can run in parallel.

## 3. Capability audit (never skip)
For each sub-task, name the capability it needs, then check for real:
- What is connected now: `/mcp` or `claude mcp list`; environment variable NAMES only
  (`env | cut -d= -f1`, never print values); `which <tool>`; `claude plugin list`; `.core/tool-registry.md`.
- What is known to exist: `${CLAUDE_PLUGIN_ROOT}/reference/tool-catalog.md`.
- What else exists: before calling anything unavailable or proposing something custom, search for an
  existing solution — an official MCP server or connector, a plugin in a marketplace, a CLI, a
  library. Open the vendor's current docs and confirm any command or URL before giving it to the user.

Output a table: Capability | Needed for | `[CONNECTED]` or `[MISSING]` | Evidence.

For every needed `[MISSING]` capability, write an **Access Request**:
- **Need:** what is missing
- **Why this route:** why it beats the alternatives
- **How to connect (exact):** the command, config line, key name or account step
- **Least privilege:** the narrowest scope that works (read-only, one project, one repo)
- **Fallback ladder if not granted:** (1) official MCP/connector → (2) API or CLI with a scoped key →
  (3) browser automation (Playwright MCP or Claude in Chrome) → (4) a staged deliverable the user applies by hand

Never mock, simulate or pretend. While waiting on access, keep doing every sub-task that isn't blocked.

## 4. Research and compare
Unless the path is truly singular (say why), compare 2–3 approaches. Launch `core:researcher`
agents in parallel, one per question. Judge options on the constraints in `.core/business-rules.md`
plus: total cost, time, reversibility, maintenance burden for a small team, compliance risk, and
lock-in. Every fact gets a source link.

## 5. Decision brief → GATE
One screen:
- Recommended path and why; rejected options and why
- Access needed (open Access Requests)
- Cost and time
- **Pre-mortem:** the three most likely ways this fails, and how each is guarded
- Which T2/T3 actions will need approval
- Exactly what will be delivered

**Stop and wait for "Go".** Skip the wait only if every action is T0/T1 and the user said to run
it straight through.

## 6. Execute
Delegate with self-contained briefs (agents can't see this chat): goal, success criteria,
constraints, files and links, tier limits, definition of done, report format. Run independent work
in parallel. Use `core:architect` for code, infra and data, `core:creative-director` for brand and
content, `core:researcher` for facts. Do small things yourself. Tick the plan.md checklist as steps
finish.

## 7. Verify independently
Spawn `core:verifier` with ONLY the success criteria and where the outputs are — not your
reasoning. It tries to break the work. Fix what fails and re-verify. After two loops, stop and
report honestly what still fails.

## 8. Close out
Report: the result; the evidence (what was run or seen); what changed (files, links); open items;
what you need from the user next. Then update `.core/decisions.md` (decision, why, date),
`.core/tool-registry.md` (new or changed access) and `.core/lessons.md` (anything that went wrong or
surprised you).
