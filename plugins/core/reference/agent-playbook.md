# Agent playbook

How `/core:run` decides how many agents to use, what each one is told, and how to keep the cost down.
Read this at the start of the Design phase (the agent plan) and again before the Implementation phase.

## The roster
| Agent | Use for | Can change files? |
|---|---|---|
| `core:researcher` | Questions that need real, sourced answers | No |
| `core:architect` | Code, infrastructure, data, integrations (branches and dev only) | Yes |
| `core:creative-director` | Brand, copy, content, design direction | Yes (drafts) |
| `core:verifier` | Independent check of a finished deliverable | No |
| `core:specialist` | Anything else; its role comes entirely from its brief | Yes (T0/T1 only) |

These are starting points, not a ceiling. Core starts as many agents as the task needs, and any of
them can be started several times with different briefs. Claude Code loads agent definitions when a
session starts, so Core does not write new agent files mid-run. It creates a new kind of worker by
giving `core:specialist` a purpose-built brief. If the same kind of worker keeps being needed,
`/core:evolve` proposes turning it into a named agent.

## How many agents
Start from the sub-task tree (step 2), not from the roster.

1. List the work items. Tag each with the files, sources or systems it touches.
2. **Merge** items that share a role and share inputs into one agent with one brief and a numbered
   list of questions or tasks. One agent reading the same documents once costs less than three reading
   them three times.
3. **Split** items only when they are independent (so they can run in parallel), touch different
   files, need different skills, or would make one brief too large for one agent to hold.
4. **Don't start an agent** for a job of one or two tool calls. Do it yourself.
5. Run independent agents in parallel, by default at most 5 at once. Go above that only if the items
   are truly independent, and say why in the agent plan.
6. Verification is separate. Use at least one `core:verifier`, never the builder, and one per
   independent deliverable when the deliverables don't share a check.

## Keeping cost down
These rules cut waste. They don't guarantee a limit, and Core must not invent token numbers: the
agent plan gives a size class (S, M or L) per agent, not a count.

- **Shared context file.** Write `.core/work/<slug>/context.md` once: goal, success criteria,
  constraints, tier limits, and the few lines of workspace rules that matter here. Every brief says
  "Read context.md" plus only what is specific to that agent. Never paste the chat or whole files into briefs.
- **Pass paths, not contents.** Name the files and links an agent should open.
- **Right-size the model and effort per agent.** Use the fastest, cheapest option that can do the job
  reliably for lookups, formatting and mechanical edits. Use the strongest available for architecture,
  security-sensitive work, ambiguous judgement and the final verification. Write the choice and the
  reason in the agent plan.
- **Give every agent a stop condition and a budget:** a definition of done, plus a limit such as
  "at most 8 searches" or "only these 5 files".
- **Cap the reports.** About 300 words plus file paths. Agents that can write (`core:architect`,
  `core:creative-director`, `core:specialist`) put long material into a file under
  `.core/work/<slug>/` and return the path. `core:researcher` and `core:verifier` are read-only and
  can't write files, so they return their report in the reply and you save it to
  `.core/work/<slug>/` yourself.
- **Reuse before respawn.** If the next step needs the same context, continue the same agent with
  SendMessage instead of starting a new one.
- **Don't research twice.** Check `.core/decisions.md` and earlier `.core/work/*` folders before
  starting new research.

## The brief template
```
Role: <one line, what kind of worker you are>
Read first: .core/work/<slug>/context.md  (+ <specific files or links>)
Tasks: 1. … 2. … (merged items go here, numbered)
Definition of done: <checkable>
Budget / stop condition: <limit>
Tier limits: T0/T1 only; branch core/<slug>; no push to main, deploy, publish, send, spend or delete
Write long output to: .core/work/<slug>/<file>   (writers only; read-only agents reply in full)
Report: result, evidence, changed, not done, needs from the user (under ~300 words)
```
The verifier's brief is different on purpose: success criteria and where the outputs are, nothing about
how they were built.

## The agent plan (shown at the Design gate)
| Agent | Role | Tasks (merged) | Model / effort and why | Size | Parallel with |
|---|---|---|---|---|---|

Add one line on what was merged and what was kept separate, and why. The user can change the plan at
the gate.

## Collecting results
Read each report and reconcile conflicts between agents. Save reports from read-only agents to
`.core/work/<slug>/`. Tick `plan.md`. If an agent returns an Access
Request, add it to the plan and keep every unblocked task moving. An agent's "done" is a claim, not
evidence. The Verification phase is where it gets checked.
