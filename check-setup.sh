#!/usr/bin/env bash
# Setup check for the AI agents training. Read-only: it only checks versions and runs the tests.
# Usage: bash check-setup.sh [path-to-your-agent-lab-copy]   (default: ~/agent-lab)
LAB="${1:-$HOME/agent-lab}"
ok=0; bad=0
pass() { printf "  ✅ %s\n" "$1"; ok=$((ok+1)); }
fail() { printf "  ❌ %s\n     → %s\n" "$1" "$2"; bad=$((bad+1)); }
warn() { printf "  ⚠️  %s\n     → %s\n" "$1" "$2"; }

echo ""; echo "AI agents training · setup check"; echo ""

if command -v node >/dev/null 2>&1; then
  major=$(node -p 'process.versions.node.split(".")[0]')
  if [ "$major" -ge 22 ]; then pass "Node.js $(node --version)"; else fail "Node.js $(node --version) is too old" "Install Node 22 LTS from https://nodejs.org"; fi
else fail "Node.js not found" "Install Node 22 LTS from https://nodejs.org"; fi

command -v git >/dev/null 2>&1 && pass "Git $(git --version | awk '{print $3}')" || fail "Git not found" "Install from https://git-scm.com"

if command -v code >/dev/null 2>&1; then
  if code --list-extensions 2>/dev/null | grep -qi "github.copilot"; then pass "VS Code + GitHub Copilot extension"
  else printf "  ℹ️  VS Code found. Copilot may be built in, so it can't be checked from here.\n     → Open VS Code chat (⌃⌘I / Ctrl+Alt+I) and ask \"hello\". If it answers, you're fine.\n"; fi
else warn "'code' command not on PATH (VS Code may still be installed)" "VS Code → Cmd/Ctrl+Shift+P → 'Shell Command: Install code command in PATH'"; fi

command -v copilot >/dev/null 2>&1 && pass "Copilot CLI $(copilot --version 2>/dev/null | head -1)" || fail "Copilot CLI not found" "npm install -g @github/copilot, then run 'copilot' and '/login'"

if npm ping >/dev/null 2>&1; then pass "npm registry reachable"; else fail "Can't reach the npm registry" "Check VPN / proxy settings, or ask IT to allow registry.npmjs.org"; fi

if [ -d "$LAB" ]; then
  if (cd "$LAB" && git rev-parse --is-inside-work-tree >/dev/null 2>&1); then pass "Playground is a Git repo ($LAB)"; else fail "Playground isn't a Git repo" "cd $LAB && git init && git add -A && git commit -m starter"; fi
  out=$(cd "$LAB" && npm test 2>&1)
  if echo "$out" | grep -q "^# fail 1"; then pass "Tests run (1 failing test is expected, that's Lab 2)"
  elif echo "$out" | grep -q "^# fail 0"; then warn "All tests pass already" "Did you fix the bug early? Re-copy starter-app for a fresh start."
  else fail "Tests didn't run" "In $LAB run: npm test   (needs Node 22+)"; fi
else fail "Playground not found at $LAB" "cp -R starter-app ~/agent-lab   (see SETUP.md step 2)"; fi

echo ""; [ "$bad" -eq 0 ] && echo "🎉 All set. See you at the training!" || echo "Fix the ❌ items above (or reply to the invite email with a screenshot)."; echo ""
