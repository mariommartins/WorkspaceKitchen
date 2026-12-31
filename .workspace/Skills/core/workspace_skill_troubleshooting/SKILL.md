---
name: workspace_skill_troubleshooting
description: |
  Use whenever a procedure, setup, command, tool, version, address, or link in
  an agent skill fails or appears outdated. First tell the user what failed and
  offer to investigate and help fix the issue; only troubleshoot or change the
  environment or skill after the user agrees.
---

# Troubleshoot a skill procedure

Use this skill when carrying out an agent skill's procedure fails, or when
its instructions appear stale or incompatible with the current tool or
environment. The goal is to make failure visible and get consent before
turning it into a diagnostic or repair task.

## 1. Stop and tell the user

When a skill step fails:

1. Stop at the failed step. Do not claim success, silently skip it, retry a
   potentially harmful action, or substitute an unverified tool or
   procedure.
2. Tell the user which skill step failed and report the concrete error or
   observable result. Sanitize secrets, tokens, private URLs, and personal
   data.
3. Briefly distinguish what is known from what is only a possible cause.
4. Offer to investigate and help fix the issue, including the skill
   instructions if they are outdated. Wait for the user's agreement before
   starting troubleshooting or making changes.

If the user declines, stop the procedure and report the blocker and any safe
next step. Do not continue under a different procedure unless the user asks.

## 2. Diagnose with consent

After the user agrees:

1. Identify the exact skill, step, tool, and error. Read the canonical skill
   file and any relevant bundled references; check recent workspace changes
   for context.
2. Start with read-only checks of the local state and relevant versions,
   addresses, configuration, and permissions. Do not reveal credentials or
   ask the user to paste secrets.
3. When instructions depend on a changing tool, version, URL, API, or
   service, verify against the relevant current authoritative documentation
   or an authorized connected source. Do not assume a remembered procedure
   is current.
4. Reproduce the problem only when doing so is safe and necessary. Avoid
   repeated retries that could alter data, trigger side effects, or hit rate
   limits.
5. Classify the evidence: stale or incomplete skill instructions, local
   environment/configuration, missing access or permissions, transient
   failure, or external service issue. Do not call an environment-specific
   problem a skill defect without evidence.

If access to the relevant system or source is unavailable, state what
evidence is missing and ask the user for safe diagnostic output or another
authorized source.

## 3. Fix only the confirmed cause

- For a skill defect, update its canonical `SKILL.md` or bundled reference
  with the verified correction. Keep the guidance reusable; do not encode a
  one-machine workaround as a general rule.
- For an environment problem, make only the changes the user agreed to. Ask
  again before destructive, irreversible, security-sensitive,
  account-level, or live-device actions.
- For access restrictions or an external outage, do not bypass controls.
  Report the blocker and offer safe alternatives only when they are verified
  and in scope. When a skill, tool, or data source returns an access error
  such as `401`, `403`, "you don't have permission", or a blank result where
  data is expected, tell the user they need to request access through their
  organization's usual support channel rather than treating it as a skill
  defect.
- If no durable correction is justified, leave the skill unchanged and
  explain the finding.

When a skill file changes, update affected references or workspace
registries, and use that skill's own verification steps. Do not edit
unrelated skills or workspace guidance based on assumptions.

## 4. Verify and report

After a correction:

- Test the smallest relevant path that can safely demonstrate whether it
  works.
- Record the tool/version or authoritative reference used when that matters.
- Report the diagnosed cause, actions taken, verification result, and
  remaining limitations. If the problem persists, say so plainly.
- Run `git diff --check` and inspect any workspace diff.
- Do not commit, push, or open a pull request unless the user explicitly
  asks.

Keep the user's original task in view, but do not resume a blocked or risky
step until its failure has been resolved or the user chooses a safe
alternative.
