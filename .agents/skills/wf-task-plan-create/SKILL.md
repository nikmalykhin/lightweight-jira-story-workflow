---
name: wf-task-plan-create
description: Workflow entrypoint to create or update a story-level task plan file from planning output without implementing code.
---

# Workflow: Task Plan Create

Use this workflow skill after `$wf-story-plan` when the user wants to write the planned implementation tasks into a story-level task plan file.

## Purpose

Create or update the task plan file for one Jira story.

This workflow writes the planning result into:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

## Input

Expected input:

```text
$wf-task-plan-create <story-key>
```

Use the current `$wf-story-plan` output when available.

If no planning output is available, stop and ask the user to run `$wf-story-plan` first.

Use `.temp/<story-key>/story-context.md` as the durable clarified story context.

If `.temp/<story-key>/story-context.md` does not exist, stop and ask the user to run `$wf-story-kick-off <jira-story>` first.

Use selected repository contexts from:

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

Use the template:

```text
.agents/skills/helper-story-task-plan/story-task-plan-template.md
```

If required `.temp/<story-key>/<repo-id>/repo-context.md` files do not exist, create them using helper-repo-context before writing the task plan.

If repository context snapshots exist, check them using helper-repo-context comparison rules and refresh stale soft local fields when needed.

## Existing Plan Check

As the first action, check whether this file already exists:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

If it exists and the user has not explicitly chosen update or rewrite, stop and ask whether to:

- update the existing plan, preserving stable task IDs, existing task statuses, and repository assignments where possible
- rewrite the plan from the current `$wf-story-plan`, resetting task statuses to `Status: Planned`

## Rules

- Create or update only `.temp/<story-key>/<story-key>-task-plan.md`, except optional `.temp/<story-key>/<repo-id>/repo-context.md` creation or refresh when needed.
- Do not create `.temp/<story-key>/story-context.md`; it must come from `$wf-story-kick-off`.
- Do not edit target repository production files.
- Do not edit target repository test files.
- Do not implement code.
- Do not prepare commit messages.
- Do not inspect unrelated target repository areas.
- Require every task to include exactly one `Repository: <repo-id>`.
- Reject any planned task that spans multiple repositories.
- Preserve existing task IDs if updating an existing task plan unless the user explicitly approves renumbering.
- Preserve existing task statuses if updating an existing task plan unless the user explicitly approves resetting lifecycle state.
- Preserve existing repository assignments if updating an existing task plan unless the user explicitly approves changing them.
- Rewriting an existing task plan resets all task statuses to `Status: Planned` and requires explicit user confirmation.
- If required planning details are missing, stop and ask for the minimum missing information.

## Task Plan Requirements

The task plan must include:

- story key
- story summary
- source context
- selected repositories
- assumptions
- risks / open questions
- plan verification status
- implementation tasks
- implementation order
- verification notes

Each implementation task must include:

- task ID
- task name
- repository, exactly one `Repository: <repo-id>`
- status, initially `Status: Planned` for new tasks
- purpose
- in scope
- out of scope
- likely impacted areas
- expected tests
- dependencies
- reason this task is isolated

## Repository Validation

Validate that each task's `Repository: <repo-id>` matches a selected repository context file:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

Stop if:

- any task lacks a repository
- any task declares multiple repositories
- any task references an unknown repository
- any task scope implies changes in multiple repositories

## Output

After creating or updating the file, report:

1. task plan path
2. repository IDs used
3. task IDs created or updated
4. recommended first task
5. assumptions or risks carried into the plan
6. next workflow

## Next Workflow

End with:

```text
Next: $wf-task-plan-verify <story-key>
```
