---
name: wf-story-plan
description: Workflow entrypoint to convert clarified Jira story context into isolated, atomic, reviewable implementation tasks in chat.
---

# Workflow: Story Plan

Use this workflow skill after `$wf-story-kick-off` when the story is clear enough to prepare isolated implementation tasks.

## Purpose

Convert the clarified Jira story into isolated, atomic, reviewable implementation tasks.

This workflow prepares the plan in the chat only.

It does not write the task plan file. Use `$wf-task-plan-create` for that.

## Input

Expected input:

```text
$wf-story-plan
```

Optional input:

```
$wf-story-plan <jira-story>
```

Use existing `$wf-story-kick-off` context when available.

If no kick-off context exists, use the Jira story or requirement provided in the workflow invocation.

If a story key is known and `.temp/<story-key>/story-context.md` exists, use it as the primary clarified story source.

## Required helpers

Use:

```
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
```

when planning task boundaries, expected tests, or architecture implications.

If a story key is known and `.temp/<story-key>/repo-context.md` exists, use it as the repository context snapshot.
If a story key is known and `.temp/<story-key>/story-context.md` exists, use it as the durable story clarification snapshot.

## Rules

- Do not edit files.
- Do not create `.temp/<story-key>/<story-key>-task-plan.md`.
- Do not implement code.
- Do not prepare commit messages.
- Do not inspect unrelated repository areas.
- Plan only against the clarified story scope.
- If the story is still unclear, capture uncertainty as assumptions, risks, or open questions.
- If planning would be unsafe, stop and recommend returning to `$wf-story-kick-off`.

## Planning rules

Use isolated implementation tasks.

Prefer this task order:

1. repository / persistence / external integration
2. use case / application logic
3. controller / inbound adapter
4. configuration / wiring, only if required
5. observability / logging / monitoring, only if explicitly relevant

Each task must be:

- atomic
- independently reviewable
- scoped to one concern
- safe to implement through `$wf-task-implement <task-id>`

Do not combine repository, use case, and controller work into one task unless they cannot be implemented safely in isolation.

## Output

Use this structure:

1. Story scope
2. Assumptions
3. Risks / open questions
4. Proposed implementation tasks
5. Task dependencies
6. Recommended implementation order
7. Recommendation

For each proposed task include:

- task ID
- task name
- purpose
- in scope
- out of scope
- likely impacted areas
- expected tests
- dependencies
- reason this task is isolated

## Recommendation

End with one of:

```
Ready for $wf-task-plan-create
Needs more clarification before $wf-task-plan-create
```
