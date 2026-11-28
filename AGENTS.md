# Notes for agents working on this repository

- If you were asked to **set up a machine**, follow [README.md](README.md). This file is
  only about changing the repository itself.
- **This repository is public.** Never add team content: no Outline document IDs, project
  or repo names, internal hostnames, people's names or e-mail addresses, transcripts, or
  keys. The only workspace-specific value allowed is the Outline workspace URL (in the
  README and in copy-paste commands in docs/).
- `outline-log/outline_log.py` must stay **standard-library only** and run on **Python 3.9**
  (`/usr/bin/python3` on macOS). Test with that interpreter: `python3 -m py_compile` at the
  very least, plus `check` and `run --dry-run --force` on a real setup.
- The strings in the "Outline workspace conventions" block of `outline_log.py` must match
  the live document titles and the `AGENTS.md` block markers. Change them only together
  with the workspace.
- Code, comments, docs and log messages are in English.
- Commit messages: English, imperative mood. Do not push without the user's approval.
