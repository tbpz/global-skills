<#
.SYNOPSIS
  Install every skill in this repo into the global Claude Code skills folder.

.DESCRIPTION
  Links each skills/<name>/ directory into ~/.claude/skills/<name> using a directory
  junction (no admin required, unlike symlinks on Windows). Because it's a link, a
  later `git pull` in the repo updates the live skills with no re-install.

  Run it two ways:
    - From a clone:   .\install.ps1
    - Bootstrap:      irm https://raw.githubusercontent.com/tbpz/global-skills/main/install.ps1 | iex
                      (clones to $HOME\global-skills first, then links)

.PARAMETER RepoUrl
  Git URL to clone from when bootstrapping (no local repo present).

.PARAMETER RepoRoot
  Where to clone/find the repo when bootstrapping. Defaults to $HOME\global-skills.
#>
param(
  [string]$RepoUrl  = 'https://github.com/tbpz/global-skills.git',
  [string]$RepoRoot = "$HOME\global-skills"
)

$ErrorActionPreference = 'Stop'

# --- Locate the repo ----------------------------------------------------------------------------
# $PSScriptRoot is set when run from a file; empty when piped through `iex` (bootstrap).
if ($PSScriptRoot) {
  $repo = $PSScriptRoot
}
else {
  if (-not (Test-Path -LiteralPath $RepoRoot)) {
    Write-Host "Cloning $RepoUrl -> $RepoRoot"
    git clone $RepoUrl $RepoRoot
  }
  else {
    Write-Host "Repo already present at $RepoRoot; pulling latest"
    git -C $RepoRoot pull --ff-only
  }
  $repo = $RepoRoot
}

$skillsSrc = Join-Path $repo 'skills'
if (-not (Test-Path -LiteralPath $skillsSrc -PathType Container)) {
  Write-Error "No skills/ directory found in $repo"; exit 1
}

# --- Ensure the global skills folder exists -----------------------------------------------------
$skillsDest = Join-Path $HOME '.claude\skills'
if (-not (Test-Path -LiteralPath $skillsDest)) {
  New-Item -ItemType Directory -Path $skillsDest -Force | Out-Null
}

# --- Link each skill ----------------------------------------------------------------------------
$linked = 0
foreach ($skill in Get-ChildItem -LiteralPath $skillsSrc -Directory) {
  $link   = Join-Path $skillsDest $skill.Name
  $target = $skill.FullName

  if (Test-Path -LiteralPath $link) {
    Remove-Item -LiteralPath $link -Recurse -Force
  }

  # Prefer a symlink (works cross-platform); fall back to a junction when symlinks
  # need admin, which they do on Windows without Developer Mode.
  try {
    New-Item -ItemType SymbolicLink -Path $link -Target $target -ErrorAction Stop | Out-Null
    $kind = 'symlink'
  }
  catch {
    New-Item -ItemType Junction -Path $link -Target $target | Out-Null
    $kind = 'junction'
  }

  Write-Host ("  linked {0}  ({1})" -f $skill.Name, $kind)
  $linked++
}

Write-Host ""
Write-Host ("Done. {0} skill(s) linked into {1}" -f $linked, $skillsDest)
Write-Host "Run 'git pull' in the repo anytime to update them."
