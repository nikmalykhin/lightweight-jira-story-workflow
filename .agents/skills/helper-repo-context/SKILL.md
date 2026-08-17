---
name: helper-repo-context
description: Helper skill used by wf-* workflow skills to select and verify target repositories from repos.md and local .env before repository-dependent work.
---

# Helper: Target Repository Context

Use this helper skill before repository-dependent workflow steps or when the target repository is uncertain.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Goal

Select and confirm target repository context from the central workflow repository without relying on hardcoded repository names, local paths in shared artifacts, or previous chat context.

Repository context must not expose engineer-specific absolute home directory paths in shared snapshots.

## Source Files

Use:

```text
repos.md
.env
```

`repos.md` is the committed canonical repository registry.
`.env` is the required local checkout binding and must be ignored by Git.
`.env.example` is only the committed setup template.

If `.env` is missing, stop with `Target repository context incomplete`.

Do not use process environment variables as a fallback for repo checkout paths.

## Script

Use the script as the primary context check:

```bash
bash .agents/skills/helper-repo-context/check-repo-context.sh <repo-id>
```

The script:

1. reads the selected `repo-id` from `repos.md`
2. reads the selected `Local checkout env` value from local `.env`
3. treats `.env` as literal `KEY=value` data and does not execute it
4. expands a leading `~` in the checkout path
5. verifies the checkout is a Git repository
6. verifies the local remote owner/repository matches `repos.md`
7. fetches `origin`
8. checks the default branch, upstream, ahead/behind counts, and working tree
9. prints compact `key=value` output

The script does not know about Jira stories.
The script does not write `.temp` artifacts.

## Expected Repos Format

Each `## <repo-id>` section in `repos.md` defines one selectable target repository:

```text
Repository name: <repository-directory-or-git-name>
Remote origin: <git-remote-origin-url>
Local checkout env: <ENV_VAR_NAME>
Default branch: main
Baseline test command: <command-or-not-specified>
```

If `repos.md` is missing, incomplete, or the requested repo ID is absent, stop and ask for clarification.

## Selection Rules

During `$wf-story-kick-off`, select one or more affected target repositories.

During `$wf-story-plan` and `$wf-story-plan-verify`, use the story's selected repositories from:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

During `$wf-task-implement`, `$wf-task-verify`, and `$wf-task-commit`, use exactly the repository declared by the selected task:

```text
Repository: <repo-id>
```

If the task declares no repository, multiple repositories, or an unknown repository, stop.

## Result Values

The script result must be treated as authoritative.

Result is one of:

- `Target repository context confirmed`
- `Target repository context incomplete`
- `Target repository context conflict`
- `Target repository not ready`
- `Not inside a Git repository`

Continue only when result is:

```text
Target repository context confirmed
```

## Clean Baseline

For story kick-off and task-plan creation, a clean planning baseline is required:

1. current branch equals the default branch
2. current branch has an upstream branch
3. upstream branch is `origin/<default-branch>`
4. local branch is exactly up to date with `origin/<default-branch>`
5. working tree is clean

Treat any non-zero ahead or behind count as not up to date.
Treat any dirty working tree as not ready, including untracked files.

Before implementation, verification, or commit, use the selected task's actual working branch as diagnostic context unless the active workflow requires stricter readiness.

`$wf-task-implement` is stricter than the default implementation baseline:

1. current branch must equal the configured default branch from `repos.md`
2. upstream must be `origin/<default-branch>`
3. local branch must be exactly up to date with `origin/<default-branch>`

If any of those checks fail during `$wf-task-implement`, stop implementation and ask the user to make the repository ready before continuing.

## Optional Snapshot

When a story key is known and the active workflow allows it, write the confirmed target repository context to:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

Write snapshots from the script's `key=value` output.
Do not make `check-repo-context.sh` write story artifacts.

The snapshot should include:

1. story key
2. repository ID
3. repository root, normalized to `~` when under the current user's home directory
4. repository name
5. default branch
6. current branch
7. remote origin
8. freshness status
9. working tree status
10. baseline test status, if checked
11. baseline test command, if checked

## Snapshot Comparison

When `.temp/<story-key>/<repo-id>/repo-context.md` exists, compare current context against the snapshot using repository identity, not local checkout path alone.

Hard identity checks:

1. repository ID
2. repository name
3. remote owner and repository name from remote origin

If any hard identity check differs, treat it as `Target repository context conflict` and stop for clarification.

Soft local checks:

1. repository root
2. default branch
3. current branch
4. freshness status
5. working tree status

If only repository root differs but repository ID, repository name, and remote owner/repository match, do not stop. Report that the local checkout path changed and continue.

If only current branch differs, do not stop unless the active workflow or target repository convention explicitly requires a specific branch. Report the branch difference.

If the active workflow is allowed to write `.temp/<story-key>/<repo-id>/repo-context.md`, refresh stale soft local fields such as repository root, current branch, freshness status, or working tree status after reporting the difference.

If the active workflow is not allowed to write `.temp/<story-key>/<repo-id>/repo-context.md`, do not refresh the snapshot. Report stale local fields and continue only when hard identity checks pass.

## Baseline Tests

Baseline tests are optional and approval-gated.

When story kick-off or repo readiness needs baseline confidence:

1. prefer `Baseline test command` from `repos.md`
2. otherwise do not invent a broad command

Ask before running baseline tests unless the user explicitly requested them.

Record only the command and result summary in `repo-context.md`.
Do not write raw test output files as workflow artifacts.

## Rules

- Do not inspect the whole target repository.
- Do not scan unrelated directories.
- Do not assume repository identity from chat history.
- Do not write engineer-specific absolute home directory paths to generated snapshots.
- Do not use local checkout path as repository identity.
- Do not execute `.env`.
- Do not commit `.env`.
- If `.env` is missing, stop.
- If not inside a Git repository, stop.
- If detected repository identity conflicts with `repos.md`, the Jira story, or the task plan, stop and ask for clarification.
