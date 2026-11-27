---
name: init
description: Set up a Core workspace in the current folder. Creates the .core/ memory files, a short CLAUDE.md with the always-on rules, permission guardrails, and optional MCP wiring. Safe to re-run; never overwrites existing files.
argument-hint: "[project or company name]"
disable-model-invocation: true
---

# Set up a Core workspace

Project name (optional): $ARGUMENTS

Templates live in `${CLAUDE_SKILL_DIR}/templates/`. This skill is safe to re-run: create what is
missing, never overwrite or delete what exists, and show the user a diff before changing any file
they might have edited.

## 1. Look first
Check the current folder for `.core/`, `CLAUDE.md`, `.claude/settings.json`, `.mcp.json` and
`.gitignore`. List what exists and what will be created.

## 2. Ask (one AskUserQuestion call, max 4 questions)
Skip any the user already answered in the arguments.
1. Project or company name (free text via Other).
2. Region and languages the work operates in (affects research, legal checks and copy).
3. Starting mode: **On hold** (audits, research and drafts only; no publishing, outreach or
   production changes) or **Active**.
4. Integrations to wire now, multi-select: GitHub, Supabase, Playwright browser, none. The rest can
   be added later through Access Requests.

## 3. Create files (only the missing ones)
Replace `{{PROJECT}}`, `{{REGION}}`, `{{MODE}}` and `{{DATE}}` as you copy.
- `templates/CLAUDE.template.md` → `./CLAUDE.md`. If one exists, show a proposed `## Core` section to append
  instead of replacing anything.
- `templates/core/*.md` → `./.core/` (status, business-rules, brand-identity, stack-and-infra,
  tool-registry, decisions, lessons).
- `templates/settings.json` → merge into `./.claude/settings.json`: add the deny and ask rules that
  aren't already there, keep every other key and rule untouched.
- `templates/gitignore.txt` → append any missing lines to `./.gitignore`.
- `./work/` for drafts and deliverables that aren't part of a repo.

## 4. Wire integrations
For each integration chosen, add its entry to `./.mcp.json` using the config in
`${CLAUDE_PLUGIN_ROOT}/reference/tool-catalog.md`. Prefer read-only and single-project scopes. Use
`${ENV_VAR}` references for anything secret and list the variable names for the user to set —
never write a secret value into a file. Confirm each URL against the vendor's current docs first.

## 5. Report
- What was created and what was skipped
- The TODOs the user must fill (name each file and what's missing)
- Next step: run `/core:audit`
