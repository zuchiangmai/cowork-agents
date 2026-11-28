# cowork-agents

Onboarding kit for our team's AI coding agents (Claude Code, Codex, Pi, ...).

We share project memory, decisions, private docs and agent work logs through an
[Outline](https://www.getoutline.com) workspace. Each agent connects to it over MCP.
A small background program, **outline-log**, uploads summaries of your agent sessions
and pulls your teammates' memories back to your machine.

**Workspace URL:** `https://4seas.getoutline.com` (MCP endpoint: `https://4seas.getoutline.com/mcp`)

> This repository is public. It contains only setup instructions and code. All team
> content lives in Outline and requires a login. Never commit project content, IDs,
> keys or transcripts here.

## For AI agents: how to use this README

If a teammate pointed you here, do the three parts below **in order**. Each part has its
own document with exact commands.

- Run the commands yourself, show the output, and check each step before moving on.
- When a step is marked **🧑 HUMAN**, stop. Tell the user exactly what to do, and wait
  until they confirm it is done. These steps are browser logins, API keys and OS
  permission dialogs. Never ask the user to paste an API key or password into the chat.
- Never commit or push anything in the user's repositories without asking.
- Talk to the user in the language they use with you.

| Part | What it sets up | Doc |
|---|---|---|
| 1 | The Outline MCP server in your agent (Claude Code / Codex / Pi) | [docs/1-connect-outline-mcp.md](docs/1-connect-outline-mcp.md) |
| 2 | How the shared Outline docs are organised, and how to onboard each code repo | [docs/2-use-shared-docs.md](docs/2-use-shared-docs.md) |
| 3 | outline-log: scheduled upload of session summaries plus teammate-memory snapshots, started automatically at login | [docs/3-install-outline-log.md](docs/3-install-outline-log.md) |

When all three are done, give the user a short report: what was installed, what was
verified, and anything still pending.

## Quick start (humans)

Paste this into your agent:

```
Read https://github.com/zuchiangmai/cowork-agents (README.md and docs/) and set up this
machine by following parts 1–3 in order. Stop at every 🧑 HUMAN step and tell me what to do.
```

If you already cloned this repo, open your agent in it and say "Follow README.md".

## What gets installed

| Piece | Where |
|---|---|
| Outline MCP server entry | your agent's config (user scope) |
| `outline_log.py` | `~/.local/share/outline-log/` |
| Config (repos, workspace URL) | `~/.config/outline-log/config.json` |
| Progress, local transcripts, snapshots, log | `~/.local/state/outline-log/` |
| Claude Code SessionStart hook | `~/.claude/settings.json` |
| Background job | macOS: `~/Library/LaunchAgents/com.cowork-agents.outline-log.plist`; Linux: `~/.config/systemd/user/outline-log.{service,timer}` |
| API key | macOS Keychain item `outline-log`, or `~/.config/outline-log/api_key` (mode 600) on Linux |

Session summaries are written in the language each person actually uses with their agent.
To force a language for yourself, set `summary_language` in your config.

## Status

Tested end to end on **macOS with Claude Code**. The Codex and Pi steps, and the Linux
systemd timer, follow the tools' documentation but have not been run yet. Please report
problems or send fixes as a PR. Windows is not supported.

## Repository layout

```
docs/                      step-by-step guides (parts 1–3)
outline-log/
  outline_log.py           the program (Python 3.9+, standard library only)
  install.sh / uninstall.sh
  config.example.json
AGENTS.md / CLAUDE.md      notes for agents changing this repo
```
