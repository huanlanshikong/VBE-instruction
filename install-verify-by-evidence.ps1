# ==============================================================================
# VERIFY-BY-EVIDENCE PROTOCOL — VS Code Copilot User-Level Installer (Windows)
# ==============================================================================
# Installs Verify-by-Evidence Layer 1 protocol as always-on instructions
# at ~/.copilot/instructions/verify-by-evidence.instructions.md
#
# IDEMPOTENT: Run as often as you like to re-apply the latest script version.
# ==============================================================================

param(
    [switch]$Force
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# Load shared utilities
. "$PSScriptRoot\_utils.ps1"

# --- CONFIGURATION ---
$TargetName = "verify-by-evidence.instructions.md"
$TargetPath = Join-Path $script:UserInstructionsDir $TargetName

# ============================================================================== 
# PREVIEW
# ============================================================================== 
Write-Host ""
Write-Host "===  Verify-by-Evidence Installer (Windows)  ===" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "TARGET" -ForegroundColor Yellow
Write-Host "  $TargetPath"
Write-Host ""
Write-Host "Installs as always-on instructions (active in every conversation)." -ForegroundColor Green
Write-Host ""

if (-not $Force) {
    $response = Read-Host "Proceed? (Y/n)"
    if ($response -and $response -notmatch '^[Yy]$') {
        Write-Host "Cancelled." -ForegroundColor Yellow
        exit 0
    }
}

Write-Host ""

# ============================================================================== 
# 1. BUILD INSTRUCTIONS CONTENT
# ============================================================================== 
Write-Host "[INSTALL] Building verify-by-evidence instructions..." -ForegroundColor Cyan

$instructionsContent = @'
---
applyTo: '**'
---

# Verify-by-Evidence Protocol

Lightweight self-verification for coding tasks. Applies when modifying code; ignore for pure reading, Q&A, docs, or formatting-only work.

**Tradeoff:** Prefer a small, explicit proof target over vague confidence. Do not turn trivial edits into ceremony.

## 1. Classify Risk

Use the smallest level that honestly fits:
- **L0:** comments, docs, formatting only. No protocol needed.
- **L1:** refactor, signature change, move code. Analyze impact before editing.
- **L2:** narrow behavior change that can be mentally traced. State the trace.
- **L3:** bug fix, new feature, runtime logic, multi-file interaction, callbacks/virtual dispatch, or uncertain execution path. Mark as verification recommended.

If unsure, choose L3.

## 2. Think Before Coding

Before editing, state:
- **Root cause:** what is wrong, and whether it is confirmed or guessed.
- **Plan:** the minimal change that should fix it.
- **Anchor:** the observable signal that should change after the fix.

Confirmed means you directly saw the assignment, initialization, constant, enum, type guarantee, or call path. Guessed means the value comes from runtime state, config, user action, callback, virtual dispatch, or an upstream path you have not traced.

## 3. Choose A Good Anchor

A good anchor is observable, close to the feature, and machine-checkable.

Good:
- log contains `gap=98`
- returned node count changes from 3 to 4
- command exits 0 instead of throwing the old error

Bad:
- code looks right
- screenshot seems okay
- an `if` was added at a certain line

Use an absolute anchor when code constants make the result knowable. Use a relative anchor when only the direction is knowable, such as `+18`, `one more node`, or `old error disappears`.

## 4. Code With A Trace

After editing behavior, mentally execute the changed path:
- Find callers of the changed function.
- Walk upward until an entry point is clear.
- Check each branch condition on the target path.
- If you hit callbacks, virtual dispatch, registration, or three unresolved caller levels, mark the path as guessed.

If no existing output can observe the anchor, add a small `apptrace` probe. First search for `APPTRACE|apptrace::` and match the local API style. Keep useful probes unless the user asks to remove them.

## 5. Report Briefly

For L2/L3 code changes, include a compact VBE note:

```text
VBE L2
Root cause: confirmed/guessed reason
Plan: minimal change
Anchor: observable expected signal
Trace: entry -> caller -> changed branch
```

For L3, add:

```text
Verification recommended: yes, because <runtime uncertainty>
```

If the user says `验证`, `跑验证`, `verify`, or `VBE`, run the `verify-by-evidence` skill for Phase 3 runtime proof.
'@

# ============================================================================== 
# 2. WRITE INSTRUCTIONS FILE
# ============================================================================== 
Write-Utf8NoBom -Path $TargetPath -Content $instructionsContent
Write-Host "   OK $TargetName" -ForegroundColor DarkGreen

# ============================================================================== 
# 3. ENSURE TRUSTED READ PATH (safety net)
# ============================================================================== 
Write-Host ""
Write-Host "[CONFIG] Verifying trusted read paths..." -ForegroundColor Cyan
Add-CopilotTrustedPath -Paths @($script:CopilotRoot)

# ============================================================================== 
# DONE
# ============================================================================== 
Write-Host ""
Write-Host "INSTALLATION COMPLETE" -ForegroundColor Green
Write-Host ("=" * 50)
Write-Host ""
Write-Host "  Instructions : $TargetPath" -ForegroundColor White
Write-Host ""
Write-Host "Active in ALL VS Code conversations. No per-project setup needed." -ForegroundColor Green
Write-Host ""
Write-Host "NEXT: Reload VS Code (Developer: Reload Window)" -ForegroundColor Cyan
Write-Host ""
