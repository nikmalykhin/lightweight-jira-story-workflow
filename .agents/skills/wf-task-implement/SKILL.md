---
name: wf-task-implement
description: Workflow entrypoint to implement one selected task from a verified story task plan using a strict two-gate approval workflow.
---

# Workflow: Task Implement

Use this workflow skill when the user invokes `$wf-task-implement`.

Expected input:

```text
$wf-task-implement <task-id>
```

Optional input when multiple story task plans may exist:

```text
$wf-task-implement <story-key> <task-id>
```

## Purpose

Implement exactly one selected task from the story task plan.

The task plan is the source of truth for scope, dependencies, expected tests, and verification notes.

## Inputs

Use:

- selected `task-id`
- `.temp/<story-key>/<story-key>-task-plan.md`
- `.temp/<story-key>/repo-context.md`, when present
- `.agents/skills/helper-repo-context/SKILL.md`
- `.agents/skills/helper-story-task-plan/SKILL.md`
- `.agents/skills/helper-local-testing/SKILL.md`, when verification is needed

## Pre-checks

Before starting Gate 1:

1. confirm the selected task ID exists in the task plan
2. confirm the selected task scope from the task plan
3. confirm the selected task status from the task plan
4. confirm repository context from `.temp/<story-key>/repo-context.md`, if present
5. run `git status --short`
6. stop if repository context conflicts with the snapshot using helper-repo-context comparison rules
7. stop if unrelated working tree changes may affect this task
8. stop if the selected task is already `Status: Committed`
9. stop if the selected task status is missing and ask whether to update the task plan to the current lifecycle schema

Do not edit files during pre-checks.

After pre-checks pass and before Gate 1 output, update only the selected task status to:

```text
Status: In progress
```

This lifecycle metadata update is allowed before Gate 1 and does not approve implementation work.

## Rules

- Implement only the selected task ID.
- Do not implement adjacent tasks.
- Do not broaden scope beyond the task plan.
- Do not rely on previous chat context unless it is included in the task plan or user prompt.
- Stop if the selected task ID is missing from the task plan.
- Stop if the selected task is already `Status: Committed`.
- Stop if implementation requires scope outside the selected task.
- Stop if the task plan is missing and ask the user to run `$wf-task-plan-create`.
- Stop if the task plan has not been verified unless the user explicitly accepts the risk.
- Stop if repository context conflicts with `.temp/<story-key>/repo-context.md` using helper-repo-context comparison rules.
- Stop if unrelated working tree changes may affect implementation.
- Do not commit changes.
- Do not treat silence as approval.

## Gate 1: Test plan and skeleton

If Gate 1 requires file edits for a compilation skeleton, list the files and intended skeleton changes first.

Do not edit files during Gate 1 unless the user explicitly approves Gate 1 file edits.

If file edits are not explicitly approved, provide the skeleton as an outline only.

Provide only:

1. selected task summary
2. task status update
3. confirmed scope
4. tests to add or update
5. tests to keep skipped / disabled / pending
6. minimal compilation skeleton or outline
7. verification commands expected
8. risks / open questions

Then stop and wait for explicit approval.

Do not complete business logic during Gate 1.

If adding tests, keep them skipped, disabled, or pending until Gate 2 unless the user explicitly approves otherwise.

If the skeleton requires production changes, keep them minimal and list the files clearly.

## Gate 2: Implementation

After Gate 1 approval:

1. enable one approved test
2. implement only enough production logic for that test
3. run that test
4. fix production logic within selected task scope until it passes
5. run the narrowest relevant regression test set
6. repeat for the next approved test

Do not change test expectations unless the test is incorrect for the selected task and the user approves the change.

Do not implement logic for future tasks.

Do not perform unrelated cleanup.

Gate 2 is complete only when:

- all approved tests for the selected task are enabled
- all approved tests for the selected task pass, or failures are clearly explained
- the narrowest relevant regression test set passes, or failures are clearly explained
- changes remain within the selected task scope

## Completion summary

When the task is complete, summarize:

1. changed files
2. tests enabled
3. behaviour implemented
4. verification commands run
5. passing tests
6. failing or not-run tests
7. risks or follow-ups

End with:

```text
Next: $wf-task-verify <task-id>
```
