---
name: lesson
description: Record a mistake or a new rule so the core never repeats it.
argument-hint: "<what went wrong, or the rule to add>"
disable-model-invocation: true
---

Lesson to record: $ARGUMENTS

If `.core/` doesn't exist, tell the user to run `/core:init` first and stop.

Append an entry to the top of `.core/lessons.md` (max 5 lines):
- **Date**
- **What happened**
- **Root cause:** missing access / vague goal / no verification / no memory / autonomy / wrong tool
- **New rule:** specific and checkable, written as an instruction

If the rule should apply to every session, propose the exact edit to the workspace `CLAUDE.md` and
wait for approval before changing it.
