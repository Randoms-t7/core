# Tool catalog

Known ways to give Core a capability it lacks. This is a starting point, not a source of truth:
**confirm every URL and command against the vendor's current docs before giving it to the user**,
because these change. Anything not listed is still fair game — search for an official MCP server,
connector or CLI first, and propose something custom only if none exists.

Tier = the highest approval tier the capability can reach (see the workspace `CLAUDE.md`).

| Capability | How to connect | Tier | Notes |
|---|---|---|---|
| GitHub (branches, PRs, issues) | `claude mcp add --transport http github https://api.githubcopilot.com/mcp/ --header "Authorization: Bearer $GITHUB_PAT"` | T1 | Fine-grained token limited to the needed repos; Contents + Pull requests only. |
| Supabase (database) | `claude mcp add --scope project --transport http supabase "https://mcp.supabase.com/mcp?project_ref=<REF>&read_only=true"`, then `/mcp` → authenticate | T0 read-only, T1 on a dev project | One project per server. Prefer a read-only production server plus a writable dev one. |
| Browser testing and research | `claude mcp add --scope project playwright -- npx -y @playwright/mcp@latest` | T0 | May download a browser on first use. |
| Your own logged-in Chrome | Claude in Chrome extension (Chrome Web Store) | T1–T2 | Acts with your real sign-ins; keep a human in the loop for anything that publishes or pays. |
| Vercel (deploys, logs) | `claude mcp add --transport http vercel https://mcp.vercel.com` | T2 for production | Preview deploys are T1. |
| Cloudflare (DNS, Workers, R2, D1) | `claude mcp add --transport http cloudflare https://mcp.cloudflare.com/mcp` | T2 | DNS changes are T2. |
| Notion | `claude mcp add --transport http notion https://mcp.notion.com/mcp` | T1 | |
| Sentry (errors) | `claude mcp add --transport http sentry https://mcp.sentry.dev/mcp` | T0 | |
| Figma (design files) | `claude mcp add --transport http figma https://mcp.figma.com/mcp` | T0–T1 | Confirm the URL in Figma's docs. |
| Payments (Stripe) | `claude mcp add --transport http stripe https://mcp.stripe.com` | **T3** | Never connect without legal and business readiness recorded in `.core/business-rules.md`. |
| claude.ai connectors (Google Drive, Microsoft 365, Metricool, …) | Connect at claude.ai → Settings → Connectors. They then appear in `/mcp` when signed in with the same account | T1–T2 | Sending or publishing through them is T2. |
| Image generation | No default. Compare current options with `core:researcher` first | T1 | Label AI imagery as the workspace rules require. |

## Adding a server
- Project scope (shared, committed): `claude mcp add --scope project …` writes to `.mcp.json`.
- Secrets: reference `${ENV_VAR}` in `.mcp.json`; never write the value into a file.
- After adding: `claude mcp list`, authenticate in `/mcp` if asked, then record the result in `.core/tool-registry.md`.
