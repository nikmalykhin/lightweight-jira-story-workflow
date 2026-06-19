---
name: helper-repo-context
description: Helper skill used by wf-* workflow skills to select and verify target repositories from repos.md before repository-dependent work.
---

# Helper: Target Repository Context

Use this helper skill before repository-dependent workflow steps or when the target repository is uncertain.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Goal

Select and confirm target repository context from the central workflow repository without relying on hardcoded repository names or previous chat context.

Repository context must not expose engineer-specific absolute home directory paths in shared snapshots.

## Source

Read target repository candidates from:

```text
repos.md
```

Each `## <repo-id>` section defines one selectable target repository.

Expected fields:

```text
Repository name: <repository-directory-or-git-name>
Remote origin: <git-remote-origin-url>
Local checkout env: <ENV_VAR_NAME>
Default branch: main
Baseline test command: <command-or-not-specified>
```

If `repos.md` is missing, incomplete, or the requested repo ID is absent, stop and ask for clarification.

## Local Checkout Resolution

Local checkout paths are developer-specific and must not live in `repos.md` or generated shared workflow artifacts.

Resolve the selected repository checkout path from the variable named by `Local checkout env`.
The variable may be provided by the process environment or by the central workflow repository's local `.env` file.

Use `.env.example` as the committed template for expected variables.
The local `.env` file is developer-specific and must not be committed.

When reading `.env`, treat it as simple literal `KEY=value` configuration.
Do not execute commands from `.env`.
Expand a leading `~` to the current user's home directory before running Git checks.

If `Local checkout env` is missing from `repos.md`, or the named variable is missing or empty, stop and ask the user to update `repos.md` or local `.env`.

Do not write the raw resolved local checkout path to shared artifacts.
When a repository root must be reported or stored in `repo-context.md`, normalize it using the repository root normalization rules below.

## Selection Rules

During `$wf-story-kick-off`, select one or more affected target repositories.

During `$wf-story-plan`, `$wf-task-plan-create <story-key>`, and `$wf-task-plan-verify`, use the story's selected repositories from:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

During `$wf-task-implement`, `$wf-task-verify`, and `$wf-task-commit`, use exactly the repository declared by the selected task:

```text
Repository: <repo-id>
```

If the task declares no repository, multiple repositories, or an unknown repository, stop.

## Checks

Run Git checks from the selected target repository local checkout resolved through `Local checkout env`.

Required identity checks:

```bash
git rev-parse --show-toplevel
git branch --show-current
git remote -v
```

Required readiness checks when the active workflow needs a clean baseline:

```bash
git fetch origin
git status -sb
git status --short
```

Do not require `.agents/` in target repositories.
The workflow skills live in the central workflow repository.

Use the canonical `Remote origin` from `repos.md` as shared repository identity.
If a local checkout uses a developer-specific SSH host alias but the remote owner and repository name still match `Remote origin`, report the alias difference as diagnostic context instead of treating it as a hard identity conflict.
If the remote owner or repository name differs, treat it as `Target repository context conflict`.

## Default Branch And Freshness

Use `Default branch` from `repos.md`.
If it is missing, assume `main` only after reporting the assumption.

For story kick-off and task-plan creation, the preferred baseline is:

1. current branch equals the default branch
2. local default branch is up to date with `origin/<default-branch>`
3. working tree is clean

If the target repository is not on the default branch, is behind the remote default branch, or has local changes, report it and stop unless the active workflow explicitly allows continuing.

Before implementation, verification, or commit, use the selected task's actual working branch as diagnostic context. Do not require the default branch unless the active workflow or target repository conventions require it.

## Baseline Tests

Baseline tests are optional and approval-gated.

When story kick-off or repo readiness needs baseline confidence:

1. prefer `Baseline test command` from `repos.md`
2. otherwise do not invent a broad command

Ask before running baseline tests unless the user explicitly requested them.

Record only the command and result summary in `repo-context.md`.
Do not write raw test output files as workflow artifacts.

## Output

Report:

1. repository ID
2. repository root, normalized for display
3. repository name
4. default branch
5. current branch
6. remote origin
7. freshness status
8. working tree status, if checked
9. baseline test status, if checked
10. result

Result must be one of:

- Target repository context confirmed
- Target repository context incomplete
- Target repository context conflict
- Target repository not ready
- Not inside a Git repository

## Rules

- Do not modify files except optional `.temp/<story-key>/<repo-id>/repo-context.md` snapshot creation or refresh when the active workflow allows it.
- Do not inspect the whole target repository.
- Do not scan unrelated directories.
- Do not assume repository identity from chat history.
- Do not write engineer-specific absolute home directory paths to generated snapshots.
- Do not use local checkout path as repository identity.
- If not inside a Git repository, stop.
- If detected repository identity conflicts with `repos.md`, the Jira story, or the task plan, stop and ask for clarification.

## Repository Root Normalization

Use `git rev-parse --show-toplevel` to detect the actual repository root.

When reporting or writing a snapshot, normalize any repository root under the current user's home directory to a home-relative path:

```text
<current-user-home>/<relative-repo-path> -> ~/<relative-repo-path>
```

Use the normalized root for human-readable output and snapshots.

Do not write absolute home paths to `.temp/<story-key>/<repo-id>/repo-context.md`.

`Repository root` is local diagnostic context only. It is not repository identity.

## Optional Snapshot

When a story key is known, write the confirmed target repository context to:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

The snapshot should include:

1. story key
2. repository ID
3. repository root, normalized to `~` when under the current user's home directory
4. repository name
5. default branch
6. current branch
7. remote origin
8. freshness status
9. working tree status, if checked
10. baseline test status, if checked
11. baseline test command, if checked

Before implementation, verification, or commit, still run:

```bash
git status --short
```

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

Before comparing repository roots, expand a leading `~` in the snapshot to the current user's home directory, or normalize the current root to `~` and compare normalized values.

If only repository root differs but repository ID, repository name, and remote owner/repository match, do not stop. Report that the local checkout path changed and continue.

If only current branch differs, do not stop unless the active workflow or target repository convention explicitly requires a specific branch. Report the branch difference.

If the active workflow is allowed to write `.temp/<story-key>/<repo-id>/repo-context.md`, refresh stale soft local fields such as repository root, current branch, freshness status, or working tree status after reporting the difference.

If the active workflow is not allowed to write `.temp/<story-key>/<repo-id>/repo-context.md`, do not refresh the snapshot. Report stale local fields and continue only when hard identity checks pass.
