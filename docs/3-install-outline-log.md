# Part 3 — Install outline-log

outline-log runs in the background at fixed hours. It also starts at every login. Each
run does two things:

1. **Upload.** It exports new agent sessions with [SpecStory](https://github.com/specstoryai/getspecstory)
   (Claude Code, Codex, Pi, ...) and summarises each one with a sandboxed `claude -p`: no
   tools, no MCP, nothing saved. It then removes e-mail addresses and tokens, and appends the
   summary to the repo's `Agent Logs` in Outline, under
   `YYYY-MM` → `YYYY-MM-DD · <name> · <tool>`. Raw transcripts never leave the machine.
2. **Pull.** It fetches the project's consensus memory, teammates' `Memory · *` documents
   (not your own) and the decision-log indexes. It writes them to
   `~/.local/state/outline-log/digest/<sub-project>.md`.
   - Claude Code loads this file at session start through a hook.
   - Codex and Pi read it because the repo's `AGENTS.md` tells them to.

Summaries are written in the language you actually use with your agent. To force one
language for yourself, set `summary_language`, for example `"English"`.

Part 2 must be done first, because repos are found through their `AGENTS.md` Outline block.

## 0. Prerequisites

You need macOS or Linux, Python 3.9+, git, Claude Code (the default summariser) and the
SpecStory CLI. Check what is already there:

```bash
xcode-select -p; command -v git python3 claude brew specstory
```

- **macOS, Command Line Tools missing** (`xcode-select -p` fails): **🧑 HUMAN** runs
  `xcode-select --install` and clicks through the dialog. Running `git` or
  `/usr/bin/python3` also opens this dialog. Wait for the user to confirm.
- **macOS, Homebrew missing:** `install.sh` uses Homebrew to install SpecStory.
  **🧑 HUMAN** installs Homebrew from https://brew.sh (it asks for the user's password), or
  installs SpecStory another way (next bullet).
- **Linux, or no Homebrew:** install SpecStory with its official installer, documented at
  https://docs.specstory.com/integrations/terminal-coding-agents. It installs to `~/.local/bin`.
  Show the user the command and get approval before running a downloaded script.

Then set `PY` in the shell you run the commands in; every command below uses it:

```bash
PY=/usr/bin/python3        # macOS
PY=python3                 # Linux
```

## 1. Run the installer

```bash
git clone https://github.com/zuchiangmai/cowork-agents.git ~/cowork-agents   # if not cloned yet
cd ~/cowork-agents/outline-log
./install.sh --outline-url https://4seas.getoutline.com
```

The installer is safe to run again. It never overwrites an existing config, and it adds
the Claude Code hook and the global `.specstory/` gitignore entry only if they are missing.
It does **not** enable the schedule; that is step 6.

## 2. 🧑 HUMAN: create and store an API key

The agent must not see the key. The user does all of this themselves.

1. In Outline, open **Settings → API Keys → New API key**. Name it `outline-log`.
   Limit it to the scopes `documents:read`, `documents:write` and `auth.info` (read and
   write access to documents, plus reading your own user info). No other scopes are needed.
   The key starts with `ol_api_` and is shown only once.
2. Store it in the user's **own terminal**, not in the agent:
   - **macOS** (Keychain). The command prompts for the key:
     ```bash
     security add-generic-password -U -s outline-log -a outline -w
     ```
   - **Linux** (file readable only by the user):
     ```bash
     install -m 600 /dev/null ~/.config/outline-log/api_key && nano ~/.config/outline-log/api_key
     ```
3. Optional self-check. It prints only the prefix and length, which should be `ol_api_ 45`:
   ```bash
   k=$(security find-generic-password -s outline-log -a outline -w); echo "${k:0:7} ${#k}"   # macOS
   k=$(cat ~/.config/outline-log/api_key); echo "${k:0:7} ${#k}"                             # Linux
   ```

Wait until the user says the key is stored.

## 3. Register the repos

Ask the user which folder or folders hold their code repos, for example `~/code` or
`~/Documents/GitHub`. Then run:

```bash
$PY ~/.local/share/outline-log/outline_log.py discover ~/path/to/your/code
```

This scans the folder's direct subfolders for an `AGENTS.md` that contains an Outline
block, and adds those repos to `~/.config/outline-log/config.json`. Run it again for each
folder that holds repos. You can also edit `repos` in the config by hand.

## 4. Check

```bash
$PY ~/.local/share/outline-log/outline_log.py check
```

Every line should start with `OK`. Common fixes:

| Message | Fix |
|---|---|
| `no Agent Logs ID` | The repo's `AGENTS.md` block is a short version without the ID table. Look up the sub-project's `· Agent Logs` document ID in the collection's `項目總覽` index and add `"agent_logs_id": "<id>"` to that repo entry. |
| `.specstory/ is not git-ignored` | Add `.specstory/` to that repo's `.gitignore`. |
| `cannot read your name via auth.info` | Add the `auth.info` scope to the key, or set `"display_name"` in the config. |
| `HTTP 401` | Wrong key. Redo step 2. |

## 5. Preview (nothing is uploaded)

```bash
$PY ~/.local/share/outline-log/outline_log.py run --dry-run --force
```

This prints the summaries it would upload for the last `first_run_days` days. It costs a
few summariser calls.
**🧑 HUMAN:** read the preview. Is anything there that should not be shared? If so, fix it
before step 6.

## 6. 🧑 HUMAN approves, then enable the schedule

Ask the user: "Shall I enable the background job? From then on, session summaries are
uploaded to Outline automatically." Run the commands below **only after an explicit yes**.
The first scheduled run starts immediately and uploads the last `first_run_days` days.

```bash
$PY ~/.local/share/outline-log/outline_log.py schedule enable
$PY ~/.local/share/outline-log/outline_log.py schedule status
```

- **macOS:** a LaunchAgent that runs at `schedule_hours` (default 10, 12, 14, 16, 18)
  and once at every login.
- **Linux:** a `systemd --user` timer with the same hours, plus a run 5 minutes after
  startup. To also run without logging in, use `loginctl enable-linger $USER`.
- `active_hours` (default `[10, 18]`) is enforced inside the program too. Catch-up runs
  after the computer wakes up outside that window are skipped. Conversations from outside
  the window are uploaded on the next run, so nothing is lost.

### macOS: repos in ~/Documents, ~/Desktop or ~/Downloads

macOS does not let background jobs read these folders. The log (see below) then shows
`Operation not permitted`.

1. Find the real Python binary that the job runs. `schedule enable` prints it as
   `python = ...`. You can also run:
   ```bash
   /usr/bin/python3 -c 'import time; time.sleep(3)' & sleep 1; ps -o comm= -p $!
   ```
   On macOS this is usually a path ending in `.../Python.app/Contents/MacOS/Python`.
2. **🧑 HUMAN:** open **System Settings → Privacy & Security → Full Disk Access**, click **+**,
   and press **⌘⇧G**. Paste the path of the `Python.app` folder (the part up to and
   including `Python.app`) and add it. Make sure its switch is on.
   This command opens the settings page:
   `open "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"`
3. Run the job once and read the log:
   ```bash
   launchctl kickstart -k gui/$(id -u)/com.cowork-agents.outline-log
   tail -30 ~/.local/state/outline-log/outline-log.log
   ```

Granting Full Disk Access to Python means *any* script run by that Python gets it. If you
prefer not to, keep your repos outside those three folders, for example in `~/code`.

## 7. Verify

- `tail -50 ~/.local/state/outline-log/outline-log.log` shows `uploaded to ...` or
  `no new conversation`, and `snapshot ...: updated` or `unchanged`.
- In Outline, the sub-project's `Agent Logs` gains a `YYYY-MM` / `YYYY-MM-DD · <name> · <tool>` document.
- Start a new Claude Code session inside an onboarded repo and ask: "What do my teammates'
  memory snapshot and the decision index say?" It should answer from the snapshot.

## Everyday commands

```bash
S=~/.local/share/outline-log/outline_log.py
$PY $S run --force                 # run now, ignoring active_hours
$PY $S pull --force                # only refresh the teammate snapshots
$PY $S schedule status            # inspect the background job
$PY $S schedule disable           # stop it
tail -f ~/.local/state/outline-log/outline-log.log
```

## Update and uninstall

- **Update:** `git pull` in this repo, then run `./install.sh` again. Your config and
  progress are kept. If `schedule_hours` changed, run `schedule enable` again.
- **Uninstall:** `./uninstall.sh` removes the job, the hook and the program. Add `--purge`
  to also delete the config, progress and local transcripts. The API key is not removed.

## Config reference (`~/.config/outline-log/config.json`)

| Key | Default | Meaning |
|---|---|---|
| `outline_url` | — | Workspace URL |
| `api_key_command` | Keychain / file | Command that prints the API key. The `OUTLINE_API_KEY` environment variable wins over it. |
| `display_name` | from `auth.info` | Name used in log titles. Must match your `Memory · <name>` document. |
| `specstory_path`, `summarizer_cmd` | absolute paths | Use absolute paths: background jobs have a minimal `PATH`. Keep the summariser sandboxed (no tools, no MCP). |
| `summary_language` | `""` = your own language | Force the output language, for example `"English"`. |
| `summary_headings` | built-in, translated | Custom section headings, used verbatim. |
| `first_run_days` | 3 | How far back the first run looks. |
| `min_chars` | 300 | Shorter fragments wait until more content accumulates. |
| `active_hours` | `[10, 18]` | Local-time window in which runs are allowed. |
| `schedule_hours` | `[10,12,14,16,18]` | When the background job fires. Re-run `schedule enable` after changing it. |
| `digest_max_chars` | 12000 | Snapshots larger than this are compressed by the summariser. |
| `repos[]` | — | `{"path": ...}` plus optional `"agent_logs_id"`, `"subproject"`. |

## Privacy notes

- Raw transcripts stay in `~/.local/state/outline-log/history/`. Only summaries are
  uploaded, after a regex pass removes e-mail addresses, API keys, tokens and private keys.
- The summariser is told not to include personal or health data, but this is a
  model-based safeguard, not a guarantee. Skim your Agent Logs now and then.
- Snapshots live outside every repo, so they can never be committed.
