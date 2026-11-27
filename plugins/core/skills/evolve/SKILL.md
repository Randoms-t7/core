---
name: evolve
description: Improve Core itself. Reviews lessons and decisions for repeating patterns, checks what Claude Code has added since the engine was written, and writes concrete proposed edits for the Core repo. Proposes only; never edits the engine.
argument-hint: "[focus area]"
disable-model-invocation: true
effort: high
---

# Evolve the core

Focus (optional): $ARGUMENTS

Proposals only. The installed plugin lives in a cache that is replaced on every update, so never
edit files under `${CLAUDE_PLUGIN_ROOT}`. Improvements are made in the Core repository and released.

## 1. Find the patterns
Read `.core/lessons.md` and `.core/decisions.md` in full. Group entries by root cause. A pattern is
two or more entries with the same cause, or one severe failure.

## 2. Read the engine as installed
Run `claude plugin list` for the installed version. Read the skill and agent files a fix would touch
from `${CLAUDE_PLUGIN_ROOT}`.

## 3. Platform check
Open the Claude Code docs index (https://code.claude.com/docs/llms.txt) and the changelog it links.
List capabilities added or changed since this engine's version that would make Core better — new
skill or agent fields, hooks, plugin features, permission rules. Cite only pages you opened.

## 4. Write the proposals
Save `.core/evolution/<YYYY-MM-DD>.md`. For each proposal:
- **Problem** — with the lesson dates that show it
- **Change** — exact file, before and after text
- **Risk** — what could get worse
- **Test** — a `/core:run` scenario that failed before and should pass now
- **Release** — patch, minor or major

## 5. Hand off
Tell the user how to apply them: in the Core repo, branch `next`, make the edits, run
`claude --plugin-dir ./plugins/core` in a scratch workspace to test, merge to `main`, bump `version`
in `plugins/core/.claude-plugin/plugin.json`, then `/plugin marketplace update core-kit`.
