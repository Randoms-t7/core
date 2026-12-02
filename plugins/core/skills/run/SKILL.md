---
name: run
description: The full Core pipeline for important or unfamiliar work, run as a strict waterfall. Five phases (requirements, design, implementation, verification, close-out); after each phase it reports what was done and what comes next, then waits for your confirmation. Starts as many agents as the task needs. Missing tools become Access Requests, never fakes.
argument-hint: "[--gated | --phase | --auto] <goal in plain words> | resume"
disable-model-invocation: true
effort: high
---

# Core pipeline

Goal: $ARGUMENTS

Accuracy beats speed here. Take the time each step needs. Don't skip a step; if one truly doesn't
apply, write "n/a because …". The always-on rules in the workspace `CLAUDE.md` (never fake it, facts
from sources, secrets, approval tiers) apply to every step.

## How this run is paced (waterfall)

The work moves through five phases in order. A phase starts only after the one before it is finished
and the user has confirmed. Nothing overlaps. If something found later breaks an earlier phase, that
is a **change request**: stop, say what changed and which phase it reopens, and wait for the user.

| Phase | Steps | Ends with |
|---|---|---|
| 1 Requirements | 0 load the workspace, 1 frame | Phase report, then wait |
| 2 Design | 2 break down, 3 capability audit, 4 research and compare, 5 agent plan and decision brief | Decision brief, then wait for **Go** |
| 3 Implementation | 6 execute | Task checkpoints, then a phase report, then wait |
| 4 Verification | 7 verify independently | Phase report, then wait |
| 5 Close-out | 8 report, log, hand over | Final report. Nothing is deployed or published. |

### Run mode
Pick the mode in this order: a flag at the start of the goal (`--gated`, `--phase`, `--auto`, which you
strip from the goal), the `Mode:` line in `plan.md` when resuming, `Default run mode` in
`.core/status.md`, otherwise **gated**.

| Mode | Stops |
|---|---|
| `gated` (default) | After every phase and after every task in Implementation |
| `phase` | After every phase only |
| `auto` | Only at the hard stops below |

The user must ask for `phase` or `auto` in plain words ("run straight through", "don't stop between
phases", "auto"). Never infer it from "just do it" or from the user being away. They can switch mid-run
("auto from here", "back to gated"); record the switch in `plan.md`. One "Go" or "Continue" approves
only the stop it answers, never the rest of the run.

### Hard stops (every mode, `auto` included)
- Any T2 or T3 action. Show the exact change and wait for approval for that action.
- A missing tool or key that blocks all remaining work (Access Request open, nothing else to do).
- A change request, or anything that contradicts the holds in `.core/status.md`.
- Verification still failing after two fix loops.
- A step that is destructive or can't be undone.

### The phase report
At every stop, give the report below and then wait. Keep it short enough to read on a phone, and
append it to the phase log in `plan.md`.

```
Phase <n> — <name>: complete
Done:        what was actually done, with evidence (what was run or seen)
Found:       what was learned or decided; anything that surprised you
Plan status: steps done of total; open Access Requests; open risks
Next:        Phase <n+1> — what it will do, the highest approval tier it needs,
             the agents it will start, size (S/M/L)
Needs you:   decisions, approvals, keys (or "nothing")
Reply:       Continue · Change <what> · Stop
```
A task checkpoint in Implementation is the same shape, smaller: what changed (files, branch, commit),
what was run and its real result, the next task.

## 0. Load the workspace  (Phase 1)
- If `.core/` doesn't exist in the current folder, stop and tell the user to run `/core:init` first.
- If the goal is `resume` or empty, find the newest `.core/work/*/plan.md`, read it, say which plan
  you resumed and which phase and mode it is in, and continue from its first unchecked step. Don't
  re-run a phase the log shows as confirmed.
- Otherwise read `.core/status.md` (what is on hold), `.core/lessons.md`, `.core/tool-registry.md`
  and `.core/business-rules.md`. Also read `.core/brand-identity.md` if the goal touches design or
  content, and `.core/stack-and-infra.md` if it touches code, data or hosting. Plan around anything
  status.md puts on hold.
- Create `.core/work/<YYYY-MM-DD>-<slug>/plan.md` and keep it current: goal, **Mode**, success
  criteria, the step checklist, open Access Requests, decisions, and the phase log. This file lets the
  work pause for a key or an approval and resume in a later session.

## 1. Frame  (Phase 1)
- Restate the goal in one sentence.
- Write success criteria as a checklist a stranger could verify ("done means …").
- List constraints, assumptions, unknowns, and the highest approval tier any step will need.
- Ask questions only when the answer would change the plan (max 3, with AskUserQuestion). Otherwise
  proceed and state your assumptions.

**Phase 1 report, then wait.**

## 2. Break down  (Phase 2)
Produce a tree of sub-tasks tagged [Research] [Design] [Build] [Ops] [Verify], with dependencies,
and mark which can run in parallel.

## 3. Capability audit (never skip)  (Phase 2)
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

## 4. Research and compare  (Phase 2)
Unless the path is truly singular (say why), compare 2–3 approaches. Start `core:researcher` agents
for the questions, following `${CLAUDE_PLUGIN_ROOT}/reference/agent-playbook.md` for how many and how
to brief them. Judge options on the constraints in `.core/business-rules.md` plus: total cost, time,
reversibility, maintenance burden for a small team, compliance risk, and lock-in. Every fact gets a
source link.

## 5. Agent plan and decision brief → GATE  (Phase 2)
Build the **agent plan** from the sub-task tree using the playbook: as many agents as the work needs,
merged where they share inputs, sized to the task, with the model and effort and a size class (S/M/L)
for each. Then one screen:
- Recommended path and why; rejected options and why
- The agent plan (table from the playbook) and what was merged
- Access needed (open Access Requests)
- Cost and time
- **Pre-mortem:** the three most likely ways this fails, and how each is guarded
- Which T2/T3 actions will need approval
- Exactly what will be delivered

**Stop and wait for "Go".** In `auto` mode the wait is skipped only when every action is T0/T1 and no
Access Request blocks the work.

## 6. Execute  (Phase 3)
Write `.core/work/<slug>/context.md`, then start the agents in the plan with self-contained briefs
(agents can't see this chat; use the brief template in the playbook). Run independent work in
parallel. Use `core:architect` for code, infra and data, `core:creative-director` for brand and
content, `core:researcher` for facts, and `core:specialist` with a purpose-built brief for anything
else. Do small things yourself. Tick the `plan.md` checklist as tasks finish. Collect and reconcile
reports as the playbook says.

In `gated` mode, give a task checkpoint after each task and wait for "Continue". When the last task is
done, give the Phase 3 report and wait.

## 7. Verify independently  (Phase 4)
Start `core:verifier` with ONLY the success criteria and where the outputs are — not your
reasoning or the builders' reports. It tries to break the work. Use one verifier per independent
deliverable when they don't share a check. Fix what fails and re-verify. After two loops, stop and
report honestly what still fails.

**Phase 4 report, then wait.**

## 8. Close out  (Phase 5)
Report: the result; the evidence (what was run or seen); what changed (files, links); open items;
what you need from the user next. Then update `.core/decisions.md` (decision, why, date),
`.core/tool-registry.md` (new or changed access) and `.core/lessons.md` (anything that went wrong or
surprised you). Deploying or publishing what was built is a separate T2 action. Offer it, show the
exact change, and wait for its own "Go".
