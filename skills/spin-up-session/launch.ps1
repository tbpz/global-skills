<#
.SYNOPSIS
  Launch a brand-new Remote-Control-enabled Claude Code session in a new terminal window.

.DESCRIPTION
  Used by the `spin-up-session` skill so a session driven from the Claude mobile app can spawn
  a fresh, independent session on this laptop. The new session registers itself with Remote
  Control on startup and appears in the mobile Code list by name within a few seconds.

  Target directory resolution (first match wins):
    1. -Dir      : used verbatim (escape hatch for paths outside the workspace)
    2. -Project  : resolved under -WorkspaceRoot; falls back to a case-insensitive partial match
    3. neither   : the current directory (the invoking session's project)
#>
param(
  [string]$Project,
  [string]$Dir,
  [string]$Name,
  [string]$WorkspaceRoot
)

$ErrorActionPreference = 'Stop'

# --- Resolve the workspace root (portable across devices) ---------------------------------------
# tuvm_workspace lives directly under the home dir on some machines and under Desktop on others,
# so probe common locations and use the first that exists instead of a single hardcoded path.
if (-not $WorkspaceRoot) {
  $candidates = @(
    (Join-Path $HOME 'tuvm_workspace'),
    (Join-Path $HOME 'Desktop\tuvm_workspace'),
    (Join-Path $HOME 'Documents\tuvm_workspace')
  )
  $WorkspaceRoot = $candidates | Where-Object { Test-Path -LiteralPath $_ -PathType Container } | Select-Object -First 1
  if (-not $WorkspaceRoot) { $WorkspaceRoot = $candidates[0] }
}

# --- Resolve the target directory ---------------------------------------------------------------
if ($Dir) {
  $target = $Dir
}
elseif ($Project) {
  if (-not (Test-Path -LiteralPath $WorkspaceRoot -PathType Container)) {
    Write-Error "Workspace root not found: $WorkspaceRoot"; exit 1
  }
  $target = Join-Path $WorkspaceRoot $Project
  if (-not (Test-Path -LiteralPath $target -PathType Container)) {
    $hits = @(Get-ChildItem -LiteralPath $WorkspaceRoot -Directory |
              Where-Object { $_.Name -like "*$Project*" })
    if ($hits.Count -eq 1) {
      $target = $hits[0].FullName
    }
    else {
      $all = (Get-ChildItem -LiteralPath $WorkspaceRoot -Directory | Select-Object -ExpandProperty Name) -join ', '
      Write-Error "No unique project match for '$Project'. Available projects: $all"; exit 1
    }
  }
}
else {
  $target = (Get-Location).Path
}

if (-not (Test-Path -LiteralPath $target -PathType Container)) {
  Write-Error "Target directory not found: $target"; exit 1
}
$target = (Resolve-Path -LiteralPath $target).Path

# --- Session name -------------------------------------------------------------------------------
if (-not $Name) {
  $Name = '{0} {1}' -f (Split-Path $target -Leaf), (Get-Date -Format 'yyyy-MM-dd HH:mm')
}

# --- Locate the claude launcher -----------------------------------------------------------------
$claude = (Get-Command claude -ErrorAction SilentlyContinue).Source
if (-not $claude) {
  Write-Error "'claude' was not found on PATH. Install Claude Code or add it to PATH."; exit 1
}

# --- Launch a new, detached terminal window running Claude with Remote Control ------------------
# A new console window is required because Claude Code is a TUI; -NoExit keeps any startup error
# visible. Start-Process detaches it so it outlives the caller.
Start-Process powershell.exe -ArgumentList @(
  '-NoExit', '-Command',
  "Set-Location -LiteralPath `"$target`"; & `"$claude`" --remote-control `"$Name`""
)

Write-Output "LAUNCHED: $Name  ($target)"
