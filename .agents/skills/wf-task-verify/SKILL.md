---
name: wf-task-verify
description: Workflow entrypoint to verify one completed task implementation against the story task plan, changed files, and local test evidence.
---

# Workflow: Task Verify

Use this workflow skill after `$wf-task-implement` to verify one completed task implementation against the story task plan.

## Purpose

Verify that the implementation matches the selected task, stays within scope, and has sufficient verification evidence.

This workflow is a review step before `$wf-task-commit`.

## Input

Expected input:

```text
$wf-task-verify <task-id>
```

Optional input when multiple story task plans may exist:

`$wf-task-verify <story-key> <task-id>`

Use the task plan at:

`.temp/<story-key>/<story-key>-task-plan.md`

## Required helpers

Use:

```
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-local-testing/SKILL.md
```

Use `.temp/<story-key>/repo-context.md` when present.

## Fresh-context review

Run this verification as a fresh-context review.

Preferred options:

1. explicitly ask AI to spawn a verification subagent when available, or
2. use a fresh AI chat

The reviewer must use only:

- selected task-id
- `.temp/<story-key>/<story-key>-task-plan.md`
- current git diff and status
- implementation summary, if provided
- verification output, if provided
- `AGENTS.md`
- relevant workflow and helper skill files

Do not rely on previous chat context.

## Rules
- Do not edit production files.
- Do not edit test files.
- Do not implement fixes unless the user explicitly asks after the review.
- Do not commit changes.
- Do not inspect unrelated repository areas.
- If the task plan is missing, stop and ask the user to run `$wf-task-plan-create`.
- If the selected task ID is missing from the task plan, stop.
- If repository context conflicts with `.temp/<story-key>/repo-context.md` using helper-repo-context comparison rules, stop.
- If unrelated working tree changes make verification unsafe, stop and ask how to proceed.

## Verification checks

Check:

1. selected task scope
2. changed files
3. whether changed files belong to the selected task
4. whether adjacent tasks were implemented
5. whether expected tests were added or updated
6. whether verification commands were run
7. whether narrow regression was run or justified as not run
8. whether failures or skipped checks are explained
9. whether risks or follow-ups are documented
10. whether the implementation is ready for commit

## Git checks

Use narrow checks:

```
git status --short
git diff --name-only
git diff --stat
```

Inspect detailed diffs only for files relevant to the selected task.

## Output

Use this structure:

1. Verdict
2. Selected task
3. Scope check
4. Changed files
5. Test and verification check
6. Risks / follow-ups
7. Required fixes, if any
8. Recommendation

## Verdict

Use one of:

```
Ready for $wf-task-commit
Needs minor fixes
Needs major fixes
Scope violation
Not safe to commit
```

## Recommendation

If ready, end with:

`Next: $wf-task-commit <task-id>`

If not ready, state the minimum required fixes before commit.
