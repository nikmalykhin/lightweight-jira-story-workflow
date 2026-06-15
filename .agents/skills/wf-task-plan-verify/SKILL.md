---
name: wf-task-plan-verify
description: Workflow entrypoint to verify a story task plan for coverage, task isolation, dependencies, and safe implementation readiness.
---

# Workflow: Task Plan Verify

Use this workflow skill after `$wf-task-plan-create` to verify that the story task plan covers the Jira story safely.

## Purpose

Verify the story-level task plan before any implementation starts.

This workflow checks whether the task plan is complete, isolated, scoped, and safe to implement through `$wf-task-implement <task-id>`.

## Input

Expected input:

```text
$wf-task-plan-verify <story-key>
```

Use the task plan at:

`.temp/<story-key>/<story-key>-task-plan.md`

## Required helpers

Use:

```
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
```

Use `.temp/<story-key>/repo-context.md` when present.
Use `.temp/<story-key>/story-context.md` when present.

## Fresh-context review

Run this verification as a fresh-context review.

Preferred options:

1. use a fresh AI chat, or
2. explicitly ask AI to spawn a verification subagent when available

The reviewer must use only:

- the Jira story or story context provided in the workflow invocation
- `.temp/<story-key>/story-context.md`, when present
- `.temp/<story-key>/<story-key>-task-plan.md`
- `AGENTS.md`
- relevant workflow and helper skill files

Do not rely on previous chat context.

## Rules

- Do not edit the task plan unless verification passes or the user explicitly asks.
- If the verdict is `Ready for $wf-task-implement`, update only the plan verification section in `.temp/<story-key>/<story-key>-task-plan.md`.
- If the verdict is not `Ready for $wf-task-implement`, do not edit the task plan unless the user explicitly asks.
- Do not edit production files.
- Do not edit test files.
- Do not implement code.
- Do not prepare commit messages.
- Do not inspect unrelated repository areas.
- If the task plan file is missing, stop and ask the user to run $wf-task-plan-create.

## Verification checks

Check:

1. story coverage
2. acceptance criteria coverage
3. task isolation
4. task dependencies
5. implementation order
6. scope boundaries
7. expected tests
8. risks / open questions
9. whether any task is too broad
10. whether any task depends on hidden chat context

## Successful verification persistence

When the verdict is `Ready for $wf-task-implement`, update the task plan's `## Plan verification` section with:

- verification status: Verified
- verdict: Ready for $wf-task-implement
- verification date
- reviewer context, such as fresh chat or subagent if used
- concise verification notes

Do not change implementation tasks during this metadata update.

## Output

Use this structure:

1. Verdict
2. Story coverage
3. Acceptance criteria coverage
4. Task isolation
5. Dependency and order check
6. Scope risks
7. Missing or weak context
8. Recommended task plan edits
9. Recommendation

## Verdict

Use one of:

```
Ready for $wf-task-implement
Needs minor task plan edits
Needs major task plan edits
Not safe for implementation
```

## Recommendation

If ready, end with:

`Next: $wf-task-implement <task-id>`

Recommend the first task ID from the implementation order.
