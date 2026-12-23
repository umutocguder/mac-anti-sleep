<!-- Created by 11Hopem -->
# mac-anti-sleep (`ai-sleep-guard`)

Keeps the Mac awake while Antigravity, Claude Code or Codex is working, even with the lid closed. Sleep goes back to normal 45 seconds after the last prompt ends. If macOS reports serious thermal pressure, it stops the running prompts and lets the Mac sleep.

macOS only, Python 3 standard library.

## Install

```bash
bash scripts/install.sh
ai-sleep-guard setup-sudo   # once, needed for lid-closed mode
```

`setup-sudo` allows only `pmset -a disablesleep` and `pmset sleepnow` without a password. Remove everything with `bash scripts/uninstall.sh`.

## Use

```bash
ai-sleep-guard status
ai-sleep-guard thermal
ai-sleep-guard on                   # force awake
ai-sleep-guard off                  # normal sleep
ai-sleep-guard wrap npm run build   # awake while a command runs
python3 -m unittest discover -s tests
```

## How it detects work

- **Antigravity:** reads `~/.gemini/antigravity/conversation_summaries.db` (read-only).
- **Claude Code:** hooks in `~/.claude/settings.json`.
- **Codex:** `notify` in `~/.codex/config.toml` and its SQLite files (read-only).

Logs: `data/telemetry_logs.jsonl` and `~/Library/Logs/mac-anti-sleep/`. The service is `com.11hopem.ai-sleep-guard`.

---
Created by [11Hopem](https://11hopem.com) · Copyright (c) 2026 11Hopem. All rights reserved.
