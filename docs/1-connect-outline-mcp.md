# Part 1 — Connect your agent to the Outline MCP server

Outline runs an MCP server at `<workspace URL>/mcp` (the workspace URL is in the
[README](../README.md)). It uses the **Streamable HTTP** transport and logs you in with
**OAuth** in the browser. Do the section for each agent the user has installed.

Before you start, check that the user has an Outline account. They should be able to open
the workspace URL in a browser and see the team's collections.
**🧑 HUMAN:** if not, they must ask the workspace admin for an invite first.

## Claude Code (tested)

1. Check whether it is already configured: `claude mcp list`. If `outline` is listed at
   user scope with this URL, skip to step 2. If it exists at another scope or with another
   URL, remove it first, for example `claude mcp remove outline -s local`.
2. Add the server at **user** scope, so it works in every folder:

   ```bash
   claude mcp add --transport http -s user outline https://4seas.getoutline.com/mcp
   ```

3. **🧑 HUMAN:** restart Claude Code, because a running session does not load new MCP
   servers. Then run `/mcp`, select `outline`, and choose **Authenticate**. A browser window
   opens; approve the `read` and `write` permissions. You (the agent) cannot do this, so
   tell the user these exact steps and then continue in the new session.
4. Verify in the new session: call the `outline` tool `list_collections`. It should list
   the team's collections.

## Codex CLI (not yet tested)

1. Add the server. The CLI and the IDE extension share this config.

   ```bash
   codex mcp add outline --url "https://4seas.getoutline.com/mcp"
   ```

2. **🧑 HUMAN:** restart Codex, then complete the OAuth login in the browser when Codex
   asks for it. If it does not open a browser on its own, try `codex mcp login outline`.
3. Verify in the new session: ask it to list the Outline collections.

## Pi (not yet tested)

Pi does not have MCP support built in. Two options:

- **Read side, no setup:** after Part 3, outline-log writes a teammate-memory snapshot
  file that Pi reads at session start, because the repo's `AGENTS.md` tells it to. outline-log
  also uploads Pi's session summaries. For most daily work this is enough.
- **Full access:** install an MCP extension for Pi, then point it at the URL above. A
  client that only supports stdio can use a bridge:
  `npx -y mcp-remote https://4seas.getoutline.com/mcp`. Neither has been tested by the team.

## Other MCP clients

Any client that supports Streamable HTTP can use the URL above with OAuth. Clients that
only support stdio can use `npx -y mcp-remote <URL>`.

## Troubleshooting

- **401 / "authentication required":** the OAuth login is missing or has expired. Run the
  login step again.
- **Connection refused, or "MCP disabled":** a workspace admin can turn MCP off under
  Settings → Workspace → AI. Ask them.

Next: [Part 2 — Use the shared docs](2-use-shared-docs.md).
