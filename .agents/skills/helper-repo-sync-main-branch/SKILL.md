---
name: helper-repo-sync-main-branch
description: Helper skill used by wf-* workflow skills to update a selected target repository default branch with an approval-gated, fail-closed git pull --ff-only flow before rerunning repository context checks.
---

# Helper: Repo Sync Main Branch

Use this helper only when a workflow has already selected a target repository from `repos.md` and repository context is blocked only by branch readiness.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Purpose

Prepare a selected target repository default branch for clean planning by switching to its configured default branch and updating it with `git pull --ff-only`.

This helper mutates the selected target repository, so it is always approval-gated.

## Script

Use:

```bash
bash .agents/skills/helper-repo-sync-main-branch/sync-main-branch.sh <repo-id>
```

The script:

1. requires local `.env`
2. resolves the selected repository checkout path from `repos.md` and `.env`
3. validates repository identity against `repos.md`
4. stops if the working tree is dirty, including untracked files
5. runs `git fetch origin`
6. switches to the configured default branch
7. verifies upstream is `origin/<default-branch>`
8. stops if the default branch is ahead of or diverged from upstream
9. runs `git pull --ff-only`
10. verifies the final branch is clean and up to date

The script prints compact `key=value` output.

## Approval Rule

Before running the script, ask the user for explicit approval.

Do not treat repository context failure, a previous approval, or silence as approval.

## Stop Conditions

Stop if:

- `.env` is missing
- the selected repo ID is unknown
- the local checkout env value is missing or empty
- the checkout path is not a Git repository
- the local remote identity does not match `repos.md`
- the working tree is dirty
- `git fetch origin` fails
- `git switch <default-branch>` fails
- upstream is missing or not `origin/<default-branch>`
- the default branch is ahead of or diverged from upstream
- `git pull --ff-only` fails
- final repository context is not clean and up to date

## Required Follow-Up

After the script completes, always rerun:

```bash
bash .agents/skills/helper-repo-context/check-repo-context.sh <repo-id>
```

Continue the active workflow only if the final repository context result is:

```text
Target repository context confirmed
```

If final context is not confirmed, stop and report the script result and context result.
