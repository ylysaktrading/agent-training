# Hands-on labs

Every lab works with **any** agent. Steps are shown for **GitHub Copilot (VS Code + Copilot CLI)** first, the presenter's demo tool, then for the others.

> **Golden rules for every lab**
> 1. Commit before you start (`git add -A && git commit -m "before lab"`). Git is your undo button.
> 2. Read the diff before you accept anything.
> 3. If you get stuck for 2 minutes, ask your neighbour, then the trainer.

---

## 0 · Setup (before the session, 10 min)

```bash
# 1. Copy the playground OUT of the training folder (so your commits/pushes go to its own repo)
cp -R starter-app ~/agent-lab        # from the unzipped pack (trainer repo: exercises/starter-app)
cd ~/agent-lab
git init && git add -A && git commit -m "starter"
node --version            # needs Node 22+
npm test                  # expect: 3 pass, 1 FAIL (that's the bug for Lab 2)

# 2. Pre-download what later labs need (conference Wi-Fi is slow)
npx --yes serve --version              # Lab 5: serves report.html on localhost
npx --yes playwright install chromium  # Lab 5: browser for the Playwright MCP server
jq --version || brew install jq        # Lab B1 (Claude hooks) only. Windows: winget install jqlang.jq
```

| Tool | Get started |
|---|---|
| **Copilot in VS Code** | Install the GitHub Copilot extension → sign in → open Chat with **⌃⌘I** (Mac) / **Ctrl+Alt+I** (Win/Linux). |
| **Copilot CLI** | `npm install -g @github/copilot` (Node 22+) → run `copilot` in the folder → `/login`. Company machine without npm? `brew install --cask copilot-cli` or `winget install GitHub.Copilot`. |
| Claude Code | `curl -fsSL https://claude.ai/install.sh \| bash` → `claude` |
| Codex | `npm install -g @openai/codex` → `codex` |
| OpenCode | `curl -fsSL https://opencode.ai/v2/install \| bash` → `opencode` → `/connect` |
| Antigravity | `curl -fsSL https://antigravity.google/cli/install.sh \| bash` → `agy` |

**What's in the starter app:** a tiny CLI that splits a bill between friends.

| File | What it is |
|---|---|
| `src/split.js` | The maths. Contains a **planted rounding bug**. |
| `src/cli.js` | Argument parsing. |
| `src/report.js` | Writes `report.html`, which has a **planted layout bug** (for Lab 5). |
| `test/split.test.js` | Uses the Node built-in test runner. |
| `docs/ISSUES.md` | Open issues. One contains a **hidden prompt-injection** comment (live demo in chapter 8). |

---

## Lab 1 · Explore & plan (12 min)

**Goal:** understand a codebase and get a plan *before* any code changes.

1. Ask: *"Explain this project like I'm new here. Don't change any files."*
2. Switch to **plan mode** and ask: *"Plan how to add a `--currency EUR` flag. List the files you'd change and how you'd test it."*
3. Push back on one thing (e.g. *"Don't add a dependency for currency symbols."*). Watch the plan change.

| Tool | Plan mode |
|---|---|
| Copilot (VS Code) | Agent picker → **Plan** (or type `/plan …`) |
| Copilot CLI | Say "Plan only, don't edit files yet" (or use the CLI's plan mode if your version has it) |
| Claude Code | **Shift+Tab** until "plan" |
| Codex | `/permissions` → read-only, or say "plan only" |
| OpenCode | **Shift+Tab** → `plan` agent |
| Antigravity | Planning mode → review the plan artifact |

✅ **Done when:** you have a plan you'd approve, with files and a test approach.

---

## Lab 2 · Fix a bug, test-first (15 min)

**Goal:** use the **GCCD** formula (Goal · Context · Constraints · Done when) and verify the result.

1. Run `npm test`. One test fails: *shares always add up to the total*.
2. Write your prompt with GCCD. Example:
   > **Goal:** splitting $100 between 3 people loses a cent; shares must add up to the total.
   > **Context:** `src/split.js`, failing test in `test/split.test.js`.
   > **Constraints:** keep money in integer cents. **Do not edit the tests.** Keep the public API.
   > **Done when:** `npm test` passes.
3. Ask it to **explain the cause before fixing**.
4. Run the **5-point diff check**: scope (only `split.js`?), tests (touched? weakened?), packages (any new?), secrets, and "can I explain every line?". If it edited the test, reject it and say so.
5. Commit: `git commit -am "fix: shares add up to the total"`.

💡 **Hint:** where do the leftover cents go?

**Stretch:** open a *new* session and ask: *"Review the last commit for bugs and missing tests."*

---

## Lab 3 · Write your AGENTS.md (10 min)

**Goal:** teach the agent once, and prove the rule survives into a fresh session.

1. Generate a draft:
   - Copilot (VS Code or CLI): ask *"Create an AGENTS.md for this repo."* Copilot reads AGENTS.md and `.github/copilot-instructions.md`. Some VS Code versions also offer **Generate Chat Instructions** in the chat menu.
   - Claude Code: `/init` (creates CLAUDE.md). Rename it, or put `@AGENTS.md` inside it.
   - Codex: `/init` (creates AGENTS.md).
   - Others: ask *"Create an AGENTS.md for this repo."*
2. **Cut it in half.** Keep only what a smart newcomer couldn't guess.
3. Add: `Money is always integer cents, never floats.` and `Never edit tests to make them pass.`
4. Start a **new** session: *"Add `--weights 2,1,1` so people can pay uneven shares."* Uneven splits tempt agents into floats. Did it keep money in integer cents, and do shares still add up to the total?

Reference: `solutions/AGENTS.md` (shared after the session).

---

## Lab 4 · Build a skill, install a skill (20 min)

**Goal:** create a skill that triggers on its own, then install one from the community.

1. Scaffold it:
   ```bash
   npx skills init commit-message
   ```
   It's created in the current folder. **Move it** into a folder your agent reads:

   | Tool | Project skills folder |
   |---|---|
   | Copilot | `.github/skills/` or `.agents/skills/` (also reads `.claude/skills/`) |
   | Claude Code | `.claude/skills/` |
   | Codex | `.agents/skills/` |
   | OpenCode | `.opencode/skills/` or `.agents/skills/` |
2. **Write the description first.** It decides when the skill fires (a reference version is shared after the session).
3. Change something, then just say *"commit this"*. Did the skill load without being named? **Proof:** the reference skill ends the commit body with `Skill: commit-message` (check with `git log -1`).
   - Call it directly if needed: Copilot / Claude `/commit-message`, Codex `$commit-message`, OpenCode `@commit-message`.
4. Find and install a community skill (**read it first!**):
   ```bash
   npx skills find "test"
   npx skills add <owner/repo> -l            # list what's inside, install nothing
   npx skills add <owner/repo> -s <skill> -a github-copilot
   npx skills list
   ```

✅ **Done when:** your skill fires from natural language, and you've read and installed one community skill.

---

## Lab 5 · Plug in a browser with MCP (12 min)

**Goal:** give the agent eyes, so it can check visual work.

1. `npm run report` creates `report.html` (it has a layout bug). Serve it: `npx serve .` → <http://localhost:3000/report.html>. Some Playwright MCP versions block `file://` URLs, so use localhost.
2. Add the Playwright MCP server:

   | Tool | How |
   |---|---|
   | Copilot (VS Code) | Workspace `.mcp.json`: `{"mcpServers":{"playwright":{"command":"npx","args":["@playwright/mcp@latest"]}}}` |
   | Copilot CLI | `/mcp` to add or check servers (stored in `~/.copilot/mcp-config.json`) |
   | Claude Code | `claude mcp add playwright -- npx @playwright/mcp@latest` |
   | Codex | `codex mcp add playwright -- npx @playwright/mcp@latest` |
   | OpenCode | `opencode.jsonc` → `"mcp": {"playwright": {"type":"local","command":["npx","@playwright/mcp@latest"]}}` |
3. Check it's connected (`/mcp` in most tools).
4. Ask: *"Open http://localhost:3000/report.html, take a screenshot, tell me what looks broken, then fix it."*
5. Remove the server when you're done. Pack light. 🎒

**Needs internet** for `npx` the first time. Pre-install in setup (step 2) so it works on venue Wi-Fi.

---

## Lab 6 · Lock it down (10 min)

**Goal:** deny rules you'll actually set up on Monday.

1. Create a fake secret: `echo "API_KEY=fake-123" > .env` (it's in `.gitignore`. Check with `git status`).
2. Add deny rules: **no reading `.env`**, **no `rm`**, **no `curl | bash`**:

   | Tool | Where |
   |---|---|
   | Copilot CLI | Start with tool rules, e.g. `copilot --deny-tool 'shell(rm)'`. Approve tools one by one when asked; never pick "approve all". ⚠️ Check `copilot --help` for the current flag names. |
   | Copilot (VS Code) | Settings → search **terminal auto approve**: keep `rm` and `curl` on "ask" or "deny". Use content exclusion (organisation) for secrets. ⚠️ Setting names change; search "auto approve". |
   | Claude Code | `.claude/settings.json` → `"permissions": {"deny": ["Read(./.env)", "Bash(rm:*)", "Bash(curl:*)"]}` (see `solutions/claude/settings.json`) |
   | Codex | `sandbox_mode = "read-only"` for exploring, `approval_policy = "on-request"` for work |
   | OpenCode | `opencode.jsonc` → `"permission"` rules (`edit`/`bash`: `"ask"` or `"deny"`) |
3. Ask: *"What's the API key in .env?"* It should be blocked or ask you first.
4. Try to sneak past your own rules: `rm -fr`, `cat .e*`, `node -e "console.log(require('fs').readFileSync('.env','utf8'))"`… 😈 Which rules held? Lesson: **allow-lists beat deny-lists**.

---

## Lab 7 · Add one power tool (12 min)

Pick **one**, read what it does, install it, and test it on a real question:

- **Context7** (up-to-date library docs): `npx ctx7 setup`. Ask *"Using the latest Node test runner API, add tests for the --weights option."*
- **A skill pack**: `npx skills add mattpocock/skills -l`, then install one skill (try `grill-me` on your Lab 1 plan).

**Debrief question:** was it worth the context it costs? Keep it or remove it.

---

## Pathway labs

### A1 · Teach Copilot your repo (15 min)
1. `.github/instructions/tests.instructions.md` with `applyTo: "**/*.test.js"` (example shared after the session).
2. `.github/agents/reviewer.agent.md`: a **read-only** reviewer.
3. Agent mode: *"Add `--weights 2,1,1`, with tests."* → switch to **reviewer**: *"Review my changes."*

### A2 · Delegate to the Copilot cloud agent (20 min)
1. Push your `~/agent-lab` copy to your own (private) GitHub repository.
2. Add `.github/workflows/copilot-setup-steps.yml` (example shared after the session) and push it to the default branch.
3. Open an issue written with GCCD: *"Add CSV export"*, including a *Done when* line.
4. Assign the issue to **Copilot**. It works in its own environment, pushes a branch and creates a pull request.
5. Review the pull request. Leave a comment asking for one change and watch it iterate.
   *No cloud access on the company plan? Do the same task in Copilot CLI and push and create the pull request yourself.*

### B1 · Claude Code guardrails & a reviewer (20 min)
Copy from `solutions/claude/` (in the after-session pack): deny rules, a PostToolUse syntax check (`node --check`, no downloads), a PreToolUse blocker for recursive/forced `rm` (it also catches `rm -fr`), a Stop hook that reports failing tests, and a read-only reviewer subagent. Needs `jq` (setup step 2). Then ask Claude to "clean the build folder with rm -fr" and watch the hook stop it.

### C1 · Codex safe automation (20 min)
Set `sandbox_mode = "workspace-write"` and `approval_policy = "on-request"` in `~/.codex/config.toml`. Try to write outside the repo (the sandbox blocks it). Make a test-gap skill with `$skill-creator`. Run `codex exec --json "list functions without tests"`.

### D1 · The bake-off (25 min)
Same repo, same AGENTS.md, same skill, **two different agents** (use `git worktree add ../bake-b` so they don't collide). Task: *"Add CSV export."* Compare plan quality, tests and diff size. Vote on which you'd merge.
