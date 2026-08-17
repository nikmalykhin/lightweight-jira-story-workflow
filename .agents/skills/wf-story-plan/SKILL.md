---
name: wf-story-plan
description: Workflow entrypoint to convert durable kick-off context into isolated, atomic, single-repository implementation tasks in chat.
---

# Workflow: Story Plan

Use this workflow skill after `$wf-story-kick-off` when the story is clear enough to prepare isolated implementation tasks.

## Purpose

Convert the clarified Jira story into isolated, atomic, reviewable implementation tasks.

Use `.temp/<story-key>/kick-off-context.md` as the durable source of business requirements.

Every proposed task must target exactly one repository.

This workflow prepares the plan in chat first.

After the user explicitly confirms the proposed plan, this workflow writes the task plan file as the final handoff action:

```text
.temp/<story-key>/story-plan.md
```

## Input

Expected input in the same session after kick-off:

```text
$wf-story-plan
```

Expected input in a fresh context or when the story key is ambiguous:

```text
$wf-story-plan <story-key>
```

## Start Gate

Before planning, complete these checks in order:

1. establish the story key from the invocation or the immediately preceding kick-off context
2. read `.temp/<story-key>/kick-off-context.md`
3. confirm the kick-off artifact includes the story key and story source
4. confirm the kick-off artifact includes business expectations, or equivalent story intent, confirmed scope, and acceptance criteria interpretation
5. confirm the kick-off artifact includes selected target repositories
6. confirm the kick-off artifact recommendation is `Ready for $wf-story-plan` or `Proceed to $wf-story-plan with assumptions`
7. confirm every selected repository has `.temp/<story-key>/<repo-id>/repo-context.md`

If the story key is not known, stop and ask for `$wf-story-plan <story-key>`.

If `.temp/<story-key>/kick-off-context.md` is missing, stop and ask the user to return to `$wf-story-kick-off <jira-story>` and explicitly confirm moving to `$wf-story-plan`.

If business expectations are missing from `kick-off-context.md`, stop and ask whether to return to `$wf-story-kick-off` to update the handoff context.

If any selected repository lacks `repo-context.md`, stop and ask the user to return to `$wf-story-kick-off <jira-story>` so repository context can be confirmed there.

Do not create, update, or refresh `kick-off-context.md` or `repo-context.md` during `$wf-story-plan`.

## Context Sources

Use `kick-off-context.md` as the minimum durable source of business requirements.

Same-session chat context may help interpret the artifact, but it must not override or replace the artifact.

If a material business requirement exists only in same-session chat, stop and ask whether to return to `$wf-story-kick-off` to add it to `kick-off-context.md`.

Do not plan from raw Jira text unless it is included in `kick-off-context.md`.

Use selected repository contexts from:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

## Required Helpers

Use:

```text
.agents/skills/helper-story-planning-context/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-story-task-plan/story-task-plan-template.md
```

when planning task boundaries, target repositories, expected tests, targeted repository inspection, or architecture implications.

## Targeted Repository Inspection

Targeted repository inspection is allowed after the start gate passes.

Inspect only repositories selected in `kick-off-context.md` and backed by `repo-context.md`.

Start searches from terms explicitly mentioned in `kick-off-context.md`, such as:

- endpoint paths
- API names
- domain entities
- event names
- table names
- config keys
- class or method names
- package names
- file names
- external system names
- acceptance-criteria keywords

Use focused searches such as `rg` for those terms in the selected repositories.

Inspect only matched files and small nearby package context needed to understand task boundaries.

If no useful terms are mentioned, inspect narrow, conventional entry points only after explaining the assumption, such as controller packages, use case packages, repository adapters, API docs, or test names relevant to the story.

Do not scan whole repositories as a first step.

Do not inspect unrelated target repository areas.

Do not edit target repository files.

Do not switch branches, pull, commit, run formatting, or run tests during story planning.

## Rules

- Do not edit files during initial planning.
- Do not create or update `.temp/<story-key>/story-plan.md` until the user explicitly confirms writing the task plan.
- Do not implement code.
- Do not prepare commit messages.
- Do not create, update, or refresh `kick-off-context.md`.
- Do not create, update, or refresh `repo-context.md`.
- Plan only against the clarified story scope from `kick-off-context.md`.
- Every proposed task must include exactly one `Repository: <repo-id>`.
- Every proposed task repository must be one of the repositories selected in `kick-off-context.md`.
- Separate planning findings by selected repository before creating tasks.
- A task must be assigned to exactly one target repository; a selected repository may have multiple tasks when its work spans multiple concerns.
- Do not collapse all work for one target repository into a single task when it spans persistence / repository-layer, use case / application, controller / inbound, configuration / wiring, or observability / monitoring concerns.
- Do not create cross-repository implementation tasks.
- If a story needs changes in multiple repositories, split work into separate per-repository tasks.
- Cross-repository dependencies are allowed only as dependencies between separate tasks.
- If the story is still unclear, capture uncertainty as assumptions, risks, or open questions.
- If planning would be unsafe, stop and recommend returning to `$wf-story-kick-off`.

## Planning Rules

Use isolated implementation tasks.

First group the required work by selected target repository.

For each selected repository, split the grouped work into separate tasks by technical concern or layer.

Use one target repository assignment per task, not one large task per repository.

Prefer this task order within each target repository:

1. persistence / repository-layer / external integration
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

Do not combine persistence / repository-layer, use case / application logic, controller / inbound adapter, configuration / wiring, and observability / monitoring work into one task.

Combine adjacent concerns only when they cannot compile, test, or be reviewed safely in isolation within the same target repository.

When concerns are combined, explain why the task remains isolated and why separate tasks would be unsafe.

## Existing Task Plan Check

Before writing the task plan, check whether this file already exists:

```text
.temp/<story-key>/story-plan.md
```

If it exists and the user has not explicitly chosen update or rewrite, stop and ask whether to:

- update the existing plan, preserving stable task IDs, existing task statuses, and repository assignments where possible
- rewrite the plan from the current `$wf-story-plan` output, resetting task statuses to `Status: Planned`

When updating, preserve existing task IDs, task statuses, and repository assignments unless the user explicitly approves changing them.

Rewriting an existing task plan resets all task statuses to `Status: Planned` and requires explicit user confirmation.

## Task Plan Handoff

Write or update `.temp/<story-key>/story-plan.md` only when all of these are true:

1. the start gate passed
2. the story plan recommendation is ready to write the task plan
3. every proposed task has exactly one `Repository: <repo-id>`
4. every proposed task has a technical concern / layer
5. every proposed task repository is selected in `kick-off-context.md`
6. every proposed task repository has `.temp/<story-key>/<repo-id>/repo-context.md`
7. the user explicitly confirms writing the task plan

Do not treat the recommendation itself, prior approval, or silence as approval to write the task plan.

When writing the task plan, use:

```text
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-story-task-plan/story-task-plan-template.md
```

These files are the canonical task plan schema.
Do not invent a second task plan structure in this workflow.

Before writing, confirm every proposed task satisfies the core invariants:

- exactly one `Repository: <repo-id>`
- one technical concern / layer
- clear purpose, scope, out of scope, likely impacted areas, expected tests, dependencies, and isolation reason
- `Status: Planned` for new tasks

If the plan cannot be written without inventing missing planning details, stop and ask for the minimum missing information.

## Output

Use this structure:

1. Story scope
2. Business expectations source
3. Selected repositories
4. Planning references considered
5. Targeted repository findings, grouped by repository
6. Assumptions
7. Risks / open questions
8. Proposed implementation tasks, grouped by repository
9. Task dependencies
10. Recommended implementation order
11. Recommendation

For each proposed task include:

- task ID
- task name
- repository
- technical concern / layer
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
Ready to write .temp/<story-key>/story-plan.md
Needs more clarification before writing .temp/<story-key>/story-plan.md
```

After `Ready to write .temp/<story-key>/story-plan.md`, ask for explicit confirmation before writing the task plan.

After the task plan is written, end with:

```text
Next: $wf-story-plan-verify <story-key>
```
