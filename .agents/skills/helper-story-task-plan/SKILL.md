---
name: helper-story-task-plan
description: Helper skill used by wf-* workflow skills to create, read, and validate story-level Jira task plans with stable task IDs, exactly one repository per task, scope boundaries, dependencies, and expected tests.
---

# Helper: Story Task Plan

Use this helper skill when a workflow needs to create, read, or validate a story-level task plan.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Purpose

A story task plan converts one Jira story into isolated implementation tasks.

The task plan is the source of truth for:

- `$wf-story-plan-verify`
- `$wf-task-implement <story-key> <task-id>`
- `$wf-task-verify <task-id>`
- `$wf-task-commit <task-id>`

## Location

Task plans live at:

```text
.temp/<story-key>/story-plan.md
```

Example:

```text
.temp/BAU-1234/story-plan.md
```

Selected target repository context lives at:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

## Required Structure

A task plan must include:

1. story key
2. story summary
3. source context
4. planning references considered
5. assumptions
6. risks / open questions
7. plan verification status
8. implementation tasks
9. implementation order
10. verification notes

Each implementation task must include:

1. task ID
2. task name
3. exactly one repository
4. technical concern / layer
5. status
6. purpose
7. in scope
8. out of scope
9. likely impacted areas
10. expected tests
11. dependencies

## Task IDs

Use stable task IDs:

```text
task-001
task-002
task-003
```

Do not renumber existing task IDs unless the user explicitly approves.

## Repository Assignment

Each implementation task must include exactly one repository:

```text
Repository: <repo-id>
```

The repository ID must match a selected repository with context at:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

One implementation task must target exactly one repository.

If a Jira story needs changes in multiple repositories, split the work into separate per-repository tasks.

A task must not modify more than one target repository.

Cross-repository dependencies are allowed only as dependencies between separate tasks.
State these dependencies explicitly in the task and in the implementation order.

Do not change an existing task's repository assignment unless the user explicitly approves.

## Task Status

Each implementation task must include one lifecycle status:

```text
Status: Planned
Status: In progress
Status: Committed
```

New tasks start as `Status: Planned`.
`$wf-task-implement <story-key> <task-id>` updates the selected task to `Status: In progress` after pre-checks.
`$wf-task-commit <task-id>` updates the selected task to `Status: Committed` only after a successful commit.

Do not mark a task committed when commit preparation succeeds but no commit was created.

## Plan Verification Status

Task plans must include a plan verification section.

Before `$wf-story-plan-verify`, the plan verification status should be `Not verified`.

When `$wf-story-plan-verify <story-key>` returns `Ready for $wf-task-implement`, update only the plan verification section with the successful verification result.

Do not update task scope, task IDs, implementation order, repository assignment, or task statuses during verification persistence.

## Task Isolation

Each implementation task must be atomic, isolated, independently reviewable, and scoped to exactly one repository.

Prefer technical-layer task slicing when it fits the target repository architecture.

Default task order:

1. persistence / repository-layer / external integration
2. use case / application logic
3. controller / inbound adapter
4. configuration / wiring, only if required
5. observability / logging / monitoring, only if explicitly relevant

For example, if a story adds behavior across two repositories:

- create one or more tasks for repository A
- create one or more tasks for repository B
- represent cross-repository sequencing as dependencies between tasks
- do not create a single task that modifies both repositories

Do not combine persistence / repository-layer, use case / application logic, controller / inbound adapter, configuration / wiring, and observability / monitoring work into one task.

Combine adjacent concerns only when they cannot compile, test, or be reviewed safely in isolation within the same target repository.

Each task must explain why it is isolated.

## Implementation Order

The task plan must include a recommended implementation order.

The order must make dependencies explicit.

If one task depends on another, state that dependency in the task and in the implementation order.

Prefer implementing lower-level dependencies before orchestration layers:

1. persistence / repository-layer / adapter dependency
2. use case / application orchestration
3. controller / inbound exposure
4. wiring / configuration
5. observability / monitoring or verification-only follow-up tasks

Cross-repository dependencies are allowed only through task ordering and dependencies.

## Validation Rules

Task plan validation must fail if:

- any task is missing `Repository: <repo-id>`
- any task declares more than one repository
- any task scope implies changes in more than one repository
- any task references a repo ID that is not present under `.temp/<story-key>/`
- any task is missing a technical concern / layer
- any task combines multiple technical concerns without explaining why separate isolated tasks would be unsafe
- any task status is missing
- any task ID is unstable or duplicated

## Rules

- One task plan covers one Jira story.
- One implementation task should be independently reviewable.
- One implementation task must target exactly one repository.
- Do not include unrelated refactoring or adjacent story scope.
- Do not implement anything from this skill.
- Preserve existing task IDs, task statuses, and repository assignments during task plan updates unless the user explicitly approves changing them.
- If scope is uncertain, record it as an assumption, risk, or open question.
