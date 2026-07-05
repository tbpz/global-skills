---
name: spin-up-session
description: >-
  Start a brand-new Claude Code session on this laptop that you can drive from the Claude mobile
  app / claude.ai/code via Remote Control. Use when the user wants to "spin up", "start", "open",
  or "launch" a new session/terminal on the laptop from an existing (often remote-controlled)
  session — e.g. "spin up a new session in casual_autobattler", "start a fresh session I can pick
  up on my phone", "open a new remote session for <project>". The new session appears by name in
  the mobile Code list within seconds and starts idle, waiting for the first message.
---

# Spin up a new laptop session (Remote Control)

This skill launches a **new, independent** Claude Code session on the laptop with Remote Control
already enabled, so the user can pick it up from the Claude mobile app or claude.ai/code. It exists
because Remote Control can only *continue* existing sessions, not create new ones from mobile — so
an already-running session spawns the new one here on the machine.

Everything is done by the helper script; your job is to map the user's request to its arguments,
run it, and report back what to look for.

## Steps

1. **Determine the target project** from the user's request and map it to one argument:
   - Named a project (e.g. "in `casual_autobattler`" / "the autobattler one") → `-Project "<name>"`.
     Partial names are fine — the script resolves them against the workspace.
   - Named **no** project → pass nothing; the script defaults to the **current session's project**
     (its working directory).
   - Gave an explicit full path (e.g. something outside `C:\Users\ASUS\tuvm_workspace`) → `-Dir "<path>"`.
   - Optionally, a custom session title → `-Name "<title>"` (otherwise it's auto-named
     `<project> <date time>`).

   Do **not** invent or guess a project name. If it's ambiguous, pass the user's wording through as
   `-Project` and let the script's partial-match / "available projects" list guide them.

2. **Run the launcher** with the PowerShell tool:

   ```
   powershell -File C:\Users\ASUS\.claude\skills\spin-up-session\launch.ps1 [-Project "<name>"] [-Dir "<path>"] [-Name "<title>"]
   ```

   On success it prints a line like `LAUNCHED: <name>  (<resolved path>)`.

3. **Report back.** Tell the user the exact session **name** from the `LAUNCHED:` line and that they
   should open the **Code** tab in the Claude mobile app (or claude.ai/code) and look for it — a
   green dot means it's online. It can take a few seconds to appear.

4. **If the script errors with "Available projects: ..."**, relay that list verbatim so the user can
   re-issue the request with a name that matches.

## Important caveat

The new session runs in a **new terminal window** on the laptop and boots into the target directory.
If that directory has **never been opened in Claude Code before**, Claude shows a one-time
workspace-trust prompt *locally* — which the user can't dismiss from mobile, so the session won't
come online until it's accepted at the machine. Stick to projects already opened in Claude Code at
least once. Mention this if a freshly-created project fails to appear on mobile.

## Requirements (already true on this machine)

- Claude Code ≥ 2.1.51, signed in with a claude.ai account (not an API key).
- The laptop stays awake and online — guaranteed here by the always-running session you invoke from.
