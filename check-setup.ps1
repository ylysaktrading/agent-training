# Setup check for the AI agents training (Windows PowerShell). Read-only: checks versions and runs the tests.
# Usage: powershell -ExecutionPolicy Bypass -File check-setup.ps1 [path-to-agent-lab]
param([string]$Lab = "$env:USERPROFILE\agent-lab")
$bad = 0
function Pass($m) { Write-Host "  [OK]  $m" -ForegroundColor Green }
function Fail($m, $h) { Write-Host "  [X]   $m" -ForegroundColor Red; Write-Host "        -> $h"; $script:bad++ }
function Warn($m, $h) { Write-Host "  [!]   $m" -ForegroundColor Yellow; Write-Host "        -> $h" }

Write-Host "`nAI agents training - setup check`n"

if (Get-Command node -ErrorAction SilentlyContinue) {
  $major = [int](node -p "process.versions.node.split('.')[0]")
  if ($major -ge 22) { Pass "Node.js $(node --version)" } else { Fail "Node.js $(node --version) is too old" "Install Node 22 LTS from https://nodejs.org" }
} else { Fail "Node.js not found" "Install Node 22 LTS from https://nodejs.org" }

if (Get-Command git -ErrorAction SilentlyContinue) { Pass "Git $(git --version)" } else { Fail "Git not found" "Install from https://git-scm.com" }

if (Get-Command code -ErrorAction SilentlyContinue) {
  if ((code --list-extensions) -match "github.copilot") { Pass "VS Code + GitHub Copilot extension" }
  else { Write-Host "  [i]   VS Code found. Copilot may be built in, so it can't be checked from here." -ForegroundColor Cyan; Write-Host "        -> Open VS Code chat (Ctrl+Alt+I) and ask 'hello'. If it answers, you're fine." }
} else { Warn "'code' command not found (VS Code may still be installed)" "Reinstall VS Code with 'Add to PATH' ticked" }

if (Get-Command copilot -ErrorAction SilentlyContinue) { Pass "Copilot CLI found" } else { Fail "Copilot CLI not found" "npm install -g @github/copilot  (or: winget install GitHub.Copilot), then run 'copilot' and '/login'" }

npm ping *> $null
if ($LASTEXITCODE -eq 0) { Pass "npm registry reachable" } else { Fail "Can't reach the npm registry" "Check VPN / proxy, or ask IT to allow registry.npmjs.org" }

if (Test-Path $Lab) {
  Push-Location $Lab
  git rev-parse --is-inside-work-tree *> $null
  if ($LASTEXITCODE -eq 0) { Pass "Playground is a Git repo ($Lab)" } else { Fail "Playground isn't a Git repo" "cd $Lab; git init; git add -A; git commit -m starter" }
  $out = (npm test 2>&1 | Out-String)
  if ($out -match "# fail 1") { Pass "Tests run (1 failing test is expected, that's Lab 2)" }
  elseif ($out -match "# fail 0") { Warn "All tests pass already" "Re-copy starter-app for a fresh start." }
  else { Fail "Tests didn't run" "In $Lab run: npm test  (needs Node 22+)" }
  Pop-Location
} else { Fail "Playground not found at $Lab" "xcopy starter-app $Lab /E /I   (see SETUP.md step 2)" }

if ($bad -eq 0) { Write-Host "`nAll set. See you at the training!`n" -ForegroundColor Green } else { Write-Host "`nFix the [X] items above (or reply to the invite email with a screenshot).`n" }
