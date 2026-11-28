# Part 2 — Use the shared Outline docs

The rules for reading and writing the shared docs live **inside Outline**, in a protocol
document, so the whole team always sees the same version. This page only tells you how
to find it. Do not copy rules from Outline into this public repo.

## How the workspace is organised

- **One collection per project.** Each sub-project (one code repo) is a subtree inside
  that collection.
- **🧑 HUMAN:** ask the user which collection, or collections, they work in. If they do not
  know, list the collections with the MCP tool `list_collections` and let them choose.

Each project collection has these documents at its root. The titles are in Chinese
because the team writes in Chinese; search for them by title.

| Title | What it is |
|---|---|
| `Agent 協作規約` | **Agent collaboration protocol.** Read it before any work: the reading order, where to write memory, decisions and logs, and the privacy rules. |
| ↳ `Repo 接入指南` | **Repo onboarding guide** (child of the protocol). Writes the Outline block into a repo's `AGENTS.md` and `CLAUDE.md`. |
| `項目總覽` | Project overview and the sub-project index (repo URL → document IDs). |
| `項目 Memory` | Project-level memory. Contains one `Memory · <name>` document per person, plus `共識 Memory` (consensus). |
| `項目決策日誌` | Cross-project decision log (ADRs). |
| `子項目 · <repo>（…）` | One per sub-project. Contains `· Memory`, `· 決策日誌` (decisions), `· Docs` and `· Agent Logs`. |
| `模板` | Templates for ADRs, memory, logs, handoffs and sub-project READMEs. |

## Steps

1. Find the protocol. Use `list_documents` with the query `Agent 協作規約`, limited to the
   collection the user chose. Read it with `fetch`.
2. Onboard each code repo the user works in. Ask the user which local clones they use.
   For each clone, follow `Repo 接入指南` with that repo as the working directory. You can
   do it from the current session by `cd`-ing into the repo for every command. It adds an
   Outline block to `AGENTS.md`, adds `@AGENTS.md` to `CLAUDE.md`, and asks before committing.
   Do this before Part 3, because outline-log finds repos through that block.
   **🧑 HUMAN (afterwards):** to confirm it works, the user opens a new agent session inside
   one onboarded repo and asks "Which project is this repo part of, and what should you read
   first?"
3. Make sure every onboarded repo ignores `.specstory/`. Add it to the repo's `.gitignore`
   if it is missing. outline-log refuses to work in repos that do not ignore it.
   **Public repos need special care**: the onboarding guide covers them.

## Daily use

You do not need to do anything special. When a session starts in an onboarded repo,
`AGENTS.md` sends the agent to the protocol, and the protocol tells it what to read and
where to write.

Two notes once Part 3 is installed:

- **Agent Logs are written automatically** by outline-log. Agents should not also
  hand-write session logs, or every session appears twice. Memory, decisions and docs are
  still written by the agent, following the protocol.
- **Teammates' memories arrive automatically** as a local snapshot file at session start,
  so the agent does not need to read every `Memory · *` document through MCP each time.

## Hand-off prompt

To bring another agent up to speed in an already onboarded repo, paste this:

```
This repo belongs to a project in our Outline workspace (see AGENTS.md). Use the outline
MCP tools: read the collection's "Agent 協作規約" document and follow it. If AGENTS.md has no
"<!-- outline:begin -->" block yet, follow "Repo 接入指南" first and show me the diff before
committing anything. Then summarise what you learned and wait for my task.
```

Next: [Part 3 — Install outline-log](3-install-outline-log.md).
