# Before the AI agents training: setup (about 20 minutes)

Please do this **before** the session, so we can spend the day building, not installing.

## 1. Install

| What | How | Check |
|---|---|---|
| **Node.js 22+** | <https://nodejs.org> (LTS) | `node --version` |
| **Git** | <https://git-scm.com> | `git --version` |
| **VS Code** | <https://code.visualstudio.com> | opens |
| **GitHub Copilot** extension in VS Code | Extensions → "GitHub Copilot" → sign in with your work GitHub account | Copilot icon in the status bar |
| **Copilot CLI** | `npm install -g @github/copilot` (or `brew install --cask copilot-cli` / `winget install GitHub.Copilot`) → run `copilot` → `/login` | `copilot --version` |

> Using a different agent (Claude Code, Codex, OpenCode, Antigravity…)? That's fine. Install it too; the labs show steps for each tool.

## 2. Get the playground

Copy the `starter-app` folder somewhere outside the training folder, and make it a Git repository:

```bash
cp -R starter-app ~/agent-lab        # Windows: xcopy starter-app %USERPROFILE%\agent-lab /E /I
cd ~/agent-lab
git init && git add -A && git commit -m "starter"
npm test                             # expect 3 passing tests and 1 FAILING test (on purpose!)
```

## 3. Pre-download (venue Wi-Fi is slow)

```bash
npx --yes serve --version
npx --yes playwright install chromium
```

## 4. Run the setup check

- **Mac / Linux:** `bash check-setup.sh`
- **Windows (PowerShell):** `powershell -ExecutionPolicy Bypass -File check-setup.ps1`

All ✅? You're ready. Any ❌? Fix it using the hint, or reply to the invite email with a screenshot.

## 5. Quick test

Open `~/agent-lab` in VS Code, open Copilot Chat (**⌃⌘I** on Mac, **Ctrl+Alt+I** on Windows/Linux) and ask: *"What does this project do?"* If you get an answer, you're all set. 🎉

**Please don't fix the failing test yet.** That's our first lab. 😉
