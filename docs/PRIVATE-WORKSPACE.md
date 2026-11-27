# Keeping your own data beside a public engine

Core is built as two repositories so the reusable part can be public and the specific part can stay
private.

| | Public engine (this repo) | Your private workspace |
|---|---|---|
| Holds | Skills, agents, templates, tool catalog | Brand and business rules, status, lessons, decisions, MCP wiring, permission rules, your own extra commands |
| Changes when | The method improves | Your business changes |
| Visibility | Public, MIT | Private |
| Never contains | Names, clients, keys, project IDs, anything from your business | Copies of the engine |

## Create a workspace

1. Make a new **private** repository and clone it.
2. In it, run `/core:init <name>` after installing the plugin. This creates `.core/`, a short
   `CLAUDE.md`, `.claude/settings.json` guardrails and (optionally) `.mcp.json`.
3. Register the plugin for everyone who clones the workspace by adding this to `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "core-kit": { "source": { "source": "github", "repo": "Randoms-t7/core" } }
  },
  "enabledPlugins": { "core@core-kit": true }
}
```

4. Commit `.core/`, `CLAUDE.md`, `.claude/settings.json`, `.mcp.json` and `.env.example`. Never commit
   real secrets; `.mcp.json` should only reference `${ENV_VAR}` names.

## Add commands and agents that only your workspace needs

Claude Code loads project-level skills and agents without a plugin:

- `.claude/skills/<name>/SKILL.md` → a slash command just for this workspace (for example `/drop`)
- `.claude/agents/<name>.md` → a specialist agent just for this workspace

Anything that would be useful to other people belongs in the public engine instead, without the
private specifics. If you are unsure, ask: "would this still make sense with every name removed?"

## Follow the development branch

To test engine changes against real work before they ship, point the workspace at the `next` branch
on a test machine:

```
/plugin marketplace remove core-kit
/plugin marketplace add Randoms-t7/core#next
```

Switch back to the stable marketplace when you are done.

## Before you push the engine

Run `bash scripts/check.sh` with your private terms so nothing leaks:

```
BANNED_TERMS="your brand,your client,your domain" bash scripts/check.sh
```

You can also add `BANNED_TERMS` as a repository secret so CI runs the same guard.
