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

`$wf-task-plan-create`

Optional input:

`$wf-task-plan-create <story-key>`

Use the current `$wf-story-plan` output when available.

If no planning output is available, stop and ask the user to run `$wf-story-plan` first.

If a story key is known and `.temp/<story-key>/story-context.md` exists, use it as the durable clarified story context.

If `.temp/<story-key>/story-context.md` does not exist and the current planning source includes clarified story context, create it before writing the task plan.

## Required helpers

Use:

```
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
```

Use the template:

`.agents/skills/helper-story-task-plan/story-task-plan-template.md`

If `.temp/<story-key>/repo-context.md` does not exist and the story key is known, create it using helper-repo-context.
If `.temp/<story-key>/repo-context.md` exists, check it using helper-repo-context comparison rules and refresh stale soft local fields when needed.

## Existing plan check

As the first action, check whether this file already exists:

`.temp/<story-key>/<story-key>-task-plan.md`

If it exists and the user has not explicitly chosen update or rewrite, stop and ask whether to:

- update the existing plan, preserving stable task IDs and existing task statuses where possible
- rewrite the plan from the current `$wf-story-plan`, resetting task statuses to `Status: Planned`

## Rules

- Create or update only `.temp/<story-key>/<story-key>-task-plan.md`, except optional `.temp/<story-key>/repo-context.md` creation or refresh and `.temp/<story-key>/story-context.md` creation when needed.
- Create `.temp/<story-key>/story-context.md` only from available clarified story context; do not invent missing clarification.
- Do not edit production files.
- Do not edit test files.
- Do not implement code.
- Do not prepare commit messages.
- Do not inspect unrelated repository areas.
- Preserve existing task IDs if updating an existing task plan unless the user explicitly approves renumbering.
- Preserve existing task statuses if updating an existing task plan unless the user explicitly approves resetting lifecycle state.
- Rewriting an existing task plan resets all task statuses to `Status: Planned` and requires explicit user confirmation.
- If required planning details are missing, stop and ask for the minimum missing information.

## Task plan requirements

The task plan must include:

- story key
- story summary
- source context
- assumptions
- risks / open questions
- plan verification status
- implementation tasks
- implementation order
- verification notes

Each implementation task must include:

- task ID
- task name
- status, initially `Status: Planned` for new tasks
- purpose
- in scope
- out of scope
- likely impacted areas
- expected tests
- dependencies
- reason this task is isolated

## Output

After creating or updating the file, report:

1. task plan path
2. task IDs created or updated
3. recommended first task
4. assumptions or risks carried into the plan
5. next workflow

## Next workflow

End with:

`Next: $wf-task-plan-verify <story-key>`
