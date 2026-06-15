---
name: helper-repo-context
description: Helper skill used by wf-* workflow skills to detect the current Git repository, branch, remote, and agent setup before repository-dependent work.
---

# Helper: Repository Context

Use this helper skill before repository-dependent workflow steps or when the current repository is uncertain.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Goal

Confirm the current repository context without relying on hardcoded repository names or previous chat context.

Repository context must not expose engineer-specific home directory paths in generated snapshots.

## Checks

Run from the current working directory:

```bash
git rev-parse --show-toplevel
git branch --show-current
git remote -v
```

From the repository root, check:

```bash
test -f AGENTS.md && echo "AGENTS.md: present" || echo "AGENTS.md: missing"
test -d .agents && echo ".agents/: present" || echo ".agents/: missing"
```

Use `git status --short` only before implementation, verification, or commit.

## Output

Report:

1. repository root, normalized for display
2. repository name
3. current branch
4. remote origin
5. `AGENTS.md` status
6. `.agents/` status
7. working tree status, if checked
8. result

Result must be one of:

- Repository context confirmed
- Repository context incomplete
- Repository context conflict
- Not inside a Git repository

## Rules
- Do not modify files except optional `.temp/<story-key>/repo-context.md` snapshot creation or refresh when the active workflow allows it.
- Do not inspect the whole repository.
- Do not scan unrelated directories.
- Do not assume repository identity from chat history.
- Do not write engineer-specific absolute home directory paths to generated snapshots.
- If not inside a Git repository, stop.
- If the detected repository conflicts with the user request, story, or task plan, stop and ask for clarification.

## Repository root normalization

Use `git rev-parse --show-toplevel` to detect the actual repository root.

When reporting or writing a snapshot, normalize any repository root under the current user's home directory to a home-relative path:

```text
<current-user-home>/<relative-repo-path> -> ~/<relative-repo-path>
```

Use the normalized root for human-readable output and snapshots.

Do not write absolute home paths to `.temp/<story-key>/repo-context.md`.

`Repository root` is local diagnostic context only. It is not repository identity.

## Optional snapshot

When a story key is known, write the confirmed repository context to:

```text
.temp/<story-key>/repo-context.md
```

The snapshot should include:

1. repository root, normalized to `~` when under the current user's home directory
2. repository name
3. current branch
4. remote origin
5. AGENTS.md status
6. .agents/ status

Before implementation, verification, or commit, still run:

```bash
git status --short
``` 

## Snapshot comparison

When `.temp/<story-key>/repo-context.md` exists, compare current context against the snapshot using repository identity, not local checkout path alone.

Hard identity checks:

1. repository name
2. remote origin
3. AGENTS.md status
4. .agents/ status

If any hard identity check differs, treat it as `Repository context conflict` and stop for clarification.

Soft local checks:

1. repository root
2. current branch

Before comparing repository roots, expand a leading `~` in the snapshot to the current user's home directory, or normalize the current root to `~` and compare normalized values.

If only repository root differs but repository name and remote origin match, do not stop. Report that the local checkout path changed and continue.

If only current branch differs, do not stop unless the active workflow or repository convention explicitly requires a specific branch. Report the branch difference.

If the active workflow is allowed to write `.temp/<story-key>/repo-context.md`, refresh stale soft local fields such as repository root or current branch after reporting the difference.

If the active workflow is not allowed to write `.temp/<story-key>/repo-context.md`, do not refresh the snapshot. Report the stale local field and continue when hard identity checks pass.
