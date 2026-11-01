#!/bin/bash
# Created by 11Hopem
# Copyright (c) 2026 11Hopem. All rights reserved.
# Licensed under 11Hopem Proprietary License.

set -euo pipefail

echo "=== Completely Uninstalling 11Hopem AI Sleep Guard ==="

# 1. Unload and remove LaunchAgent
PLIST_DST="${HOME}/Library/LaunchAgents/com.11hopem.ai-sleep-guard.plist"
if [ -f "${PLIST_DST}" ]; then
    launchctl bootout "gui/$(id -u)/com.11hopem.ai-sleep-guard" 2>/dev/null || launchctl unload "${PLIST_DST}" 2>/dev/null || true
    rm -f "${PLIST_DST}"
    echo "✓ Removed LaunchAgent"
fi

# 2. Terminate background processes
pkill -9 -f "ai-sleep-guard" 2>/dev/null || true
pkill -9 -f "caffeinate -d -i" 2>/dev/null || true
echo "✓ Terminated all sleep guard and caffeinate processes"

# 3. Restore macOS native power settings
if command -v pmset >/dev/null 2>&1; then
    sudo -n /usr/bin/pmset -a disablesleep 0 2>/dev/null || /usr/bin/pmset -a disablesleep 0 2>/dev/null || true
    echo "✓ Restored macOS default sleep settings (disablesleep 0)"
fi

# 4. Remove CLI symlink and state directories
rm -f "${HOME}/.local/bin/ai-sleep-guard"
rm -rf "${HOME}/.local/state/ai_sleep_guard"
rm -rf /tmp/ai_sleep_guard
echo "✓ Removed CLI executable and runtime state directories"

# 5. Clean Claude Code hooks
CLAUDE_SETTINGS="${HOME}/.claude/settings.json"
if [ -f "${CLAUDE_SETTINGS}" ]; then
    /usr/bin/python3 -c "
import json
path = '${CLAUDE_SETTINGS}'
try:
    with open(path, 'r', encoding='utf-8') as f:
        data = json.load(f)
    hooks = data.get('hooks', {})
    def filter_hooks(hook_list):
        new_list = []
        for item in hook_list:
            sub = item.get('hooks', [])
            new_sub = [h for h in sub if 'ai-sleep-guard' not in h.get('command', '')]
            if new_sub:
                c = dict(item)
                c['hooks'] = new_sub
                new_list.append(c)
        return new_list
    for evt in ['UserPromptSubmit', 'PreToolUse', 'SubagentStart', 'Stop', 'SessionEnd']:
        if evt in hooks:
            flt = filter_hooks(hooks[evt])
            if flt:
                hooks[evt] = flt
            else:
                del hooks[evt]
    data['hooks'] = hooks
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=2)
    print('✓ Removed ai-sleep-guard hooks from ~/.claude/settings.json')
except Exception as e:
    pass
"
fi

# 6. Clean Codex config notify
CODEX_CONFIG="${HOME}/.codex/config.toml"
if [ -f "${CODEX_CONFIG}" ]; then
    /usr/bin/python3 -c "
path = '${CODEX_CONFIG}'
try:
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    import re
    # If wrapped with codex_notify.sh, remove wrapper
    content = content.replace(', \"--previous-notify\", \"[\\\"\\\\/Users\\\\/umut\\\\/mycodespaces\\\\/mac-anti-sleep\\\\/scripts\\\\/codex_notify.sh\\\",\\\"turn-ended\\\"]\"', '')
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    print('✓ Removed ai-sleep-guard hook from ~/.codex/config.toml')
except Exception as e:
    pass
"
fi

# 7. Remove sudoers rule if present and writable
if [ -f "/etc/sudoers.d/ai-sleep-guard" ]; then
    sudo -n rm -f /etc/sudoers.d/ai-sleep-guard 2>/dev/null || echo "ℹ️ Note: /etc/sudoers.d/ai-sleep-guard can be manually removed with sudo rm -f"
fi

echo "=== 11Hopem AI Sleep Guard successfully uninstalled! System sleep restored. ==="
