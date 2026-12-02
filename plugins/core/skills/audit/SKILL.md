---
name: audit
description: Read-only health check of a Core workspace. Inventories the tools that are really connected, inspects the live sites, repos and databases named in stack-and-infra.md against what the docs claim, diagnoses why earlier work underperformed, and lists every gap with Access Requests.
disable-model-invocation: true
effort: high
---

# Core audit

Everything here is T0: read and report, change nothing outside `.core/`.
If `.core/` doesn't exist, tell the user to run `/core:init` first and stop.

## Pacing
Same waterfall rules as `/core:run`: steps 1 to 4 below are four phases in order. By default
(`gated`), finish a phase, give a short report (done, found, next, needs you) and wait for the user's
"Continue" before starting the next. If the user asks in plain words to run straight through
("auto"), do all four and report once at the end. Step 3 needs the user's answers, so it always
waits for them. For large audits, follow `${CLAUDE_PLUGIN_ROOT}/reference/agent-playbook.md` and
start as many `core:researcher` or `core:specialist` agents as the surfaces need, merged where they
share inputs.

## 1. Inventory capabilities
Check what is actually connected: `/mcp` or `claude mcp list`, environment variable NAMES only
(never values), `which` for CLIs, `claude plugin list`. Rewrite `.core/tool-registry.md` with today's
date and evidence for each status.

## 2. Inspect reality against the docs
Work through every surface listed in `.core/stack-and-infra.md` that you can reach:
- **Live sites:** load every page you can reach (Playwright MCP, Claude in Chrome, or WebFetch). Check
  broken links, forms, mobile layout, the policy pages required by `.core/business-rules.md`,
  accessibility basics (alt text, contrast), language mixing, and anything that claims more than is true.
- **Repos:** structure, build and typecheck status, how env vars are handled, secrets in files or history.
- **Databases:** tables, access rules (RLS or equivalent), security and performance advisors, read-only.
- **Hosting, DNS, accounts:** where things actually run, and who can reach them.
Correct `.core/stack-and-infra.md` wherever it is wrong, and say what you changed.

## 3. Diagnose why earlier work underperformed
Ask the user for 2–3 concrete moments where earlier work failed or disappointed: what was asked, what
happened, what they expected. Classify each root cause:
(a) missing access or tool, (b) vague goal, (c) no verification, (d) no memory between sessions,
(e) too much or too little autonomy, (f) wrong tool for the job.
Write each as an entry in `.core/lessons.md`.

## 4. Report
- What is solid
- What is broken or still manual, ranked by impact versus effort
- Access Requests (format in `/core:run`, step 3)
- The first three `/core:run` missions worth doing, in order
