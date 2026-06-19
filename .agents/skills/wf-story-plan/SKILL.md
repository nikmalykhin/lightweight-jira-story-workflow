---
name: wf-story-plan
description: Workflow entrypoint to convert clarified Jira story context into isolated, atomic, single-repository implementation tasks in chat.
---

# Workflow: Story Plan

Use this workflow skill after `$wf-story-kick-off` when the story is clear enough to prepare isolated implementation tasks.

## Purpose

Convert the clarified Jira story into isolated, atomic, reviewable implementation tasks.

Every proposed task must target exactly one repository.

This workflow prepares the plan in the chat only.

It does not write the task plan file. Use `$wf-task-plan-create <story-key>` for that.

## Input

Expected input:

```text
$wf-story-plan
```

Use existing `$wf-story-kick-off` context when available.

If no kick-off context exists, stop and ask the user to run `$wf-story-kick-off <jira-story>` first.

Use `.temp/<story-key>/story-context.md` as the primary clarified story source.
If `.temp/<story-key>/story-context.md` is missing, stop and ask the user to run `$wf-story-kick-off <jira-story>` first.

If a story key is known, use selected repository contexts from:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

## Required Helpers

Use:

```text
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
```

when planning task boundaries, target repositories, expected tests, or architecture implications.

## Rules

- Do not edit files.
- Do not create `.temp/<story-key>/<story-key>-task-plan.md`.
- Do not implement code.
- Do not prepare commit messages.
- Do not inspect unrelated target repository areas.
- Plan only against the clarified story scope.
- Every proposed task must include exactly one `Repository: <repo-id>`.
- Do not create cross-repository implementation tasks.
- If a story needs changes in multiple repositories, split work into separate per-repository tasks.
- If the story is still unclear, capture uncertainty as assumptions, risks, or open questions.
- If planning would be unsafe, stop and recommend returning to `$wf-story-kick-off`.

## Planning Rules

Use isolated implementation tasks.

Prefer this task order within each target repository:

1. repository / persistence / external integration
2. use case / application logic
3. controller / inbound adapter
4. configuration / wiring, only if required
5. observability / logging / monitoring, only if explicitly relevant

Each task must be:

- atomic
- independently reviewable
- scoped to one concern
- scoped to exactly one target repository
- safe to implement through `$wf-task-implement <story-key> <task-id>`

Do not combine repository, use case, and controller work into one task unless they cannot be implemented safely in isolation within the same target repository.

Cross-repository dependencies are allowed only as dependencies between separate tasks.

## Output

Use this structure:

1. Story scope
2. Selected repositories
3. Assumptions
4. Risks / open questions
5. Proposed implementation tasks
6. Task dependencies
7. Recommended implementation order
8. Recommendation

For each proposed task include:

- task ID
- task name
- repository
- purpose
- in scope
- out of scope
- likely impacted areas
- expected tests
- dependencies
- reason this task is isolated

## Recommendation

End with one of:

```text
Ready for $wf-task-plan-create <story-key>
Needs more clarification before $wf-task-plan-create <story-key>
```
