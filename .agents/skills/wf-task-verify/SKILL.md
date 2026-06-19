---
name: wf-task-verify
description: Workflow entrypoint to verify one completed single-repository task implementation against the story task plan, changed files, and local test evidence.
---

# Workflow: Task Verify

Use this workflow skill after `$wf-task-implement` to verify one completed task implementation against the story task plan.

## Purpose

Verify that the implementation matches the selected task, stays within the selected target repository, and has sufficient verification evidence.

This workflow is a review step before `$wf-task-commit`.

## Input

Expected input:

```text
$wf-task-verify <task-id>
```

Use `<task-id>` only when running in the same context after `$wf-task-implement <story-key> <task-id>` has established the story key.

Required input for fresh-context verification or when the story key is ambiguous:

```text
$wf-task-verify <story-key> <task-id>
```

Use the task plan at:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

Use the selected task's repository context at:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

## Required Helpers

Use:

```text
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-local-testing/SKILL.md
```

## Fresh-Context Review

Run this verification as a fresh-context review.

Preferred options:

1. explicitly ask Codex to spawn a verification subagent when available, or
2. use a fresh Codex chat

The reviewer must use only:

- selected task ID
- selected task `Repository: <repo-id>`
- `.temp/<story-key>/<story-key>-task-plan.md`
- `.temp/<story-key>/<repo-id>/repo-context.md`
- current git diff and status from the selected target repository
- implementation summary, if provided
- verification output, if provided
- `AGENTS.md`
- relevant workflow and helper skill files

The reviewer must ignore target repository `AGENTS.md` files.

Do not rely on previous chat context.

## Rules

- Do not edit production files.
- Do not edit test files.
- Do not implement fixes unless the user explicitly asks after the review.
- Do not commit changes.
- Do not inspect unrelated target repository areas.
- If the task plan is missing, stop and ask the user to run `$wf-task-plan-create <story-key>`.
- If the selected task ID is missing from the task plan, stop.
- If the selected task lacks exactly one repository, stop.
- If repository context conflicts with `.temp/<story-key>/<repo-id>/repo-context.md` using helper-repo-context comparison rules, stop.
- If unrelated working tree changes make verification unsafe, stop and ask how to proceed.
- Fail verification if the selected task changed more than one target repository.
- Fail verification if the implementation includes scope from another repository task.

## Verification Checks

Check:

1. selected task scope
2. selected target repository
3. changed files in the selected target repository
4. whether changed files belong to the selected task
5. whether adjacent tasks were implemented
6. whether any changes were made in another target repository for this task
7. whether expected tests were added or updated
8. whether verification commands were run in the selected target repository
9. whether narrow regression was run or justified as not run
10. whether failures or skipped checks are explained
11. whether risks or follow-ups are documented
12. whether the implementation is ready for commit

## Git Checks

Use narrow checks in the selected target repository:

```text
git status --short
git diff --name-only
git diff --stat
```

Inspect detailed diffs only for files relevant to the selected task.

## Output

Use this structure:

1. Verdict
2. Selected task
3. Selected target repository
4. Scope check
5. Changed files
6. Test and verification check
7. Risks / follow-ups
8. Required fixes, if any
9. Recommendation

## Verdict

Use one of:

```text
Ready for $wf-task-commit
Needs minor fixes
Needs major fixes
Scope violation
Not safe to commit
```

## Recommendation

If ready, end with:

```text
Next: $wf-task-commit <task-id>
```

If not ready, state the minimum required fixes before commit.
