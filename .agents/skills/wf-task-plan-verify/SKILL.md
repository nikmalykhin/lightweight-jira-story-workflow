---
name: wf-task-plan-verify
description: Workflow entrypoint to verify a story task plan for coverage, single-repository task isolation, dependencies, and safe implementation readiness.
---

# Workflow: Task Plan Verify

Use this workflow skill after `$wf-task-plan-create <story-key>` to verify that the story task plan covers the Jira story safely.

## Purpose

Verify the story-level task plan before any implementation starts.

This workflow checks whether the task plan is complete, isolated, scoped, assigned to target repositories, and safe to implement through `$wf-task-implement <story-key> <task-id>`.

## Input

Expected input:

```text
$wf-task-plan-verify <story-key>
```

Use the task plan at:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

Use repository context snapshots at:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

## Required Helpers

Use:

```text
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
```

Require `.temp/<story-key>/story-context.md`.
If it is missing, stop and ask the user to run `$wf-story-kick-off <jira-story>` first.

## Fresh-Context Review

Run this verification as a fresh-context review.

Preferred options:

1. use a fresh Codex chat, or
2. explicitly ask Codex to spawn a verification subagent when available

The reviewer must use only:

- the Jira story or story context provided in the workflow invocation
- `.temp/<story-key>/story-context.md`
- `.temp/<story-key>/<story-key>-task-plan.md`
- `.temp/<story-key>/<repo-id>/repo-context.md`
- `AGENTS.md`
- relevant workflow and helper skill files

The reviewer must ignore target repository `AGENTS.md` files.

Do not rely on previous chat context.

## Rules

- Do not edit the task plan unless verification passes or the user explicitly asks.
- If the verdict is `Ready for $wf-task-implement`, update only the plan verification section in `.temp/<story-key>/<story-key>-task-plan.md`.
- If the verdict is not `Ready for $wf-task-implement`, do not edit the task plan unless the user explicitly asks.
- Do not edit target repository production files.
- Do not edit target repository test files.
- Do not implement code.
- Do not prepare commit messages.
- Do not inspect unrelated target repository areas.
- If the task plan file is missing, stop and ask the user to run `$wf-task-plan-create <story-key>`.

## Verification Checks

Check:

1. story coverage
2. acceptance criteria coverage
3. task isolation
4. every task has exactly one `Repository: <repo-id>`
5. no task spans multiple repositories
6. all task repo IDs have context under `.temp/<story-key>/`
7. task dependencies, including cross-repository dependencies
8. implementation order
9. scope boundaries
10. expected tests
11. risks / open questions
12. whether any task is too broad
13. whether any task depends on hidden chat context

## Successful Verification Persistence

When the verdict is `Ready for $wf-task-implement`, update the task plan's `## Plan verification` section with:

- verification status: Verified
- verdict: Ready for $wf-task-implement
- verification date
- reviewer context, such as fresh chat or subagent if used
- concise verification notes

Do not change implementation tasks during this metadata update.

Do not change task scope, task IDs, implementation order, repository assignment, or task statuses during verification persistence.

## Output

Use this structure:

1. Verdict
2. Story coverage
3. Acceptance criteria coverage
4. Repository assignment check
5. Task isolation
6. Dependency and order check
7. Scope risks
8. Missing or weak context
9. Recommended task plan edits
10. Recommendation

## Verdict

Use one of:

```text
Ready for $wf-task-implement
Needs minor task plan edits
Needs major task plan edits
Not safe for implementation
```

## Recommendation

If ready, end with:

```text
Next: $wf-task-implement <story-key> <task-id>
```

Recommend the first task ID from the implementation order.
