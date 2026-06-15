---
name: helper-story-task-plan
description: Helper skill used by wf-* workflow skills to create, read, and validate story-level Jira task plans with stable task IDs, scope boundaries, dependencies, and expected tests.
---

# Helper: Story Task Plan

Use this helper skill when a workflow needs to create, read, or validate a story-level task plan.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Purpose

A story task plan converts one Jira story into isolated implementation tasks.

The task plan is the source of truth for:

- `$wf-task-plan-verify`
- `$wf-task-implement <task-id>`
- `$wf-task-verify <task-id>`
- `$wf-task-commit <task-id>`

## Location

Task plans live at:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

Example:

```
.temp/BAU-1234/BAU-1234-task-plan.md
```

## Required structure

A task plan must include:

1. story key
2. story summary
3. source context
4. assumptions
5. risks / open questions
6. plan verification status
7. implementation tasks
8. implementation order
9. verification notes

Each implementation task must include:

1. task ID
2. task name
3. status
4. purpose
5. in scope
6. out of scope
7. likely impacted areas
8. expected tests
9. dependencies

## Task IDs

Use stable task IDs:

```
task-001
task-002
task-003
```

Do not renumber existing task IDs unless the user explicitly approves.

## Task status

Each implementation task must include one lifecycle status:

```text
Status: Planned
Status: In progress
Status: Committed
```

New tasks start as `Status: Planned`.
`$wf-task-implement <task-id>` updates the selected task to `Status: In progress` after pre-checks.
`$wf-task-commit <task-id>` updates the selected task to `Status: Committed` only after a successful commit.

Do not mark a task committed when commit preparation succeeds but no commit was created.

## Plan verification status

Task plans must include a plan verification section.

Before `$wf-task-plan-verify`, the plan verification status should be `Not verified`.

When `$wf-task-plan-verify <story-key>` returns `Ready for $wf-task-implement`, update only the plan verification section with the successful verification result.

Do not update task scope, task IDs, implementation order, or task statuses during verification persistence.

## Task isolation

Each implementation task must be atomic, isolated, and independently reviewable.

Prefer technical-layer task slicing when it fits the repository architecture.

Default task order:

1. repository / persistence / external integration
2. use case / application logic
3. controller / inbound adapter
4. configuration / wiring, only if required
5. observability / logging / monitoring, only if explicitly relevant

For example, if a story adds a REST endpoint that calls a use case and persists data:

- create one task for the controller / inbound adapter contract
- create one task for the repository / outbound adapter behaviour
- create one task for the use case / application logic that connects domain behaviour to repository behaviour
- add configuration or wiring as a separate task only if needed

Do not combine controller, use case, and repository changes into one task unless they cannot be implemented safely in isolation.

Each task must explain why it is isolated.

## Implementation order

The task plan must include a recommended implementation order.

The order must make dependencies explicit.

If one task depends on another, state that dependency in the task and in the implementation order.

Prefer implementing lower-level dependencies before orchestration layers:

1. repository / adapter dependency
2. use case / application orchestration
3. controller / inbound exposure
4. wiring / configuration
5. verification-only or follow-up tasks

## Rules

- One task plan covers one Jira story.
- One implementation task should be independently reviewable.
- Do not include unrelated refactoring or adjacent story scope.
- Do not implement anything from this skill.
- Preserve existing task IDs and task statuses during task plan updates unless the user explicitly approves changing them.
- If scope is uncertain, record it as an assumption, risk, or open question.
