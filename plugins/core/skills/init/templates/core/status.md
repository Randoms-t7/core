# Operating status

Last updated: {{DATE}}. The user edits this file; the core reads it first every session.

## Mode: {{MODE}}

If the mode is ON HOLD:
**Not allowed until the user lifts the hold for a specific action:**
- Publishing, scheduling or changing anything public
- Outreach, emails or DMs to anyone
- Production deploys or live-site content changes

**Allowed:**
- Audits, research, planning, comparisons (T0)
- Drafts in `work/`
- Work on git branches and dev environments (T1)

## How to lift the hold
Change the lines above, or say in plain words: "lift the hold for <specific action>".
The core records any lift in `.core/decisions.md`.

## Default run mode: gated
How `/core:run` is paced when you give no flag. `gated` stops after every phase and every build
task and waits for your "Continue". `phase` stops after every phase only. `auto` runs straight
through. T2/T3 approvals and the other hard stops apply in every mode. You can also say it per run:
`/core:run --auto <goal>`.

## Current focus
(Write the one or two things that matter most right now.)
