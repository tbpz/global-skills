# global-skills

Personal Claude Code skills, kept here so they can be synced across devices.

## Layout

Each skill lives in `skills/<skill-name>/` with its usual `SKILL.md` (and any
supporting files), mirroring the structure Claude Code expects under
`~/.claude/skills/`.

## Setup on a device

### One command (recommended)

`install.ps1` clones the repo (if needed) and links **every** skill under `skills/`
into `~/.claude/skills/`. It prefers a symlink and falls back to a directory
junction when symlinks would need admin (i.e. Windows without Developer Mode) —
either way `git pull` keeps the linked skills up to date.

**Bootstrap on a fresh device (nothing cloned yet):**
```powershell
irm https://raw.githubusercontent.com/tbpz/global-skills/main/install.ps1 | iex
```

**From an existing clone:**
```powershell
.\install.ps1
```

Re-run it any time you add a skill; it's idempotent (re-links what's there).

### Manual (single skill)

```
git clone https://github.com/tbpz/global-skills.git ~/global-skills
```

Then link the skill you want active into your global Claude skills folder:

**PowerShell (Windows):**
```powershell
New-Item -ItemType Junction -Path "$HOME\.claude\skills\spin-up-session" -Target "$HOME\global-skills\skills\spin-up-session"
```

**bash (macOS/Linux):**
```bash
ln -s ~/global-skills/skills/spin-up-session ~/.claude/skills/spin-up-session
```

## Updating a skill

Edit the files directly in `~/global-skills/skills/<name>/` (the symlink means
this *is* the file Claude Code reads), then commit and push. On other devices,
`git pull` picks up the change immediately — no re-copying needed.

## Adding a new skill

```bash
mkdir -p ~/global-skills/skills/<new-skill-name>
cp -r ~/.claude/skills/<new-skill-name>/* ~/global-skills/skills/<new-skill-name>/
git add . && git commit -m "Add <new-skill-name> skill" && git push
```
Then replace the original folder with a symlink as above.
