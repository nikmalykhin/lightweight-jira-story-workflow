---
name: wf-task-implement
description: Workflow entrypoint to implement one selected single-repository task from a verified story task plan using a strict two-gate approval workflow.
---

# Workflow: Task Implement

Use this workflow skill when the user invokes `$wf-task-implement`.

Required input:

```text
$wf-task-implement <story-key> <task-id>
```

Do not invoke this workflow without a story key in the central workflow repository.

Task plans are story-scoped, so the story key is required to locate `.temp/<story-key>/<story-key>-task-plan.md`.

## Purpose

Implement exactly one selected task from the story task plan.

The task plan is the source of truth for scope, target repository, dependencies, expected tests, and verification notes.

## Inputs

Use:

- selected `task-id`
- `.temp/<story-key>/<story-key>-task-plan.md`
- selected task `Repository: <repo-id>`
- `.temp/<story-key>/<repo-id>/repo-context.md`
- `.agents/skills/helper-repo-context/SKILL.md`
- `.agents/skills/helper-story-task-plan/SKILL.md`
- `.agents/skills/helper-local-testing/SKILL.md`, when verification is needed

## Pre-Checks

Before starting Gate 1:

1. confirm the selected task ID exists in the task plan
2. confirm the selected task has exactly one `Repository: <repo-id>`
3. confirm the selected repository context exists at `.temp/<story-key>/<repo-id>/repo-context.md`
4. confirm the selected task scope from the task plan
5. confirm the selected task status from the task plan
6. confirm target repository context using helper-repo-context comparison rules
7. run `git status --short` in the selected target repository
8. stop if repository context conflicts with the snapshot
9. stop if unrelated working tree changes in the selected target repository may affect this task
10. stop if the selected task appears to require changes in another repository
11. stop if the selected task is already `Status: Committed`
12. stop if the selected task status is missing and ask whether to update the task plan to the current lifecycle schema

Do not edit files during pre-checks.

After pre-checks pass and before Gate 1 output, update only the selected task status in the central task plan to:

```text
Status: In progress
```

This lifecycle metadata update is allowed before Gate 1 and does not approve implementation work.

## Rules

- Implement only the selected task ID.
- Operate only in the selected task's target repository.
- Do not modify more than one target repository for one task.
- Do not implement adjacent tasks.
- Do not broaden scope beyond the task plan.
- Do not rely on previous chat context unless it is included in the task plan or user prompt.
- Stop if the selected task ID is missing from the task plan.
- Stop if the selected task lacks exactly one repository.
- Stop if the selected task is already `Status: Committed`.
- Stop if implementation requires scope outside the selected task.
- Stop if implementation requires changes in another target repository.
- Stop if the task plan is missing and ask the user to run `$wf-task-plan-create <story-key>`.
- Stop if the task plan has not been verified unless the user explicitly accepts the risk.
- Stop if repository context conflicts with `.temp/<story-key>/<repo-id>/repo-context.md` using helper-repo-context comparison rules.
- Stop if unrelated working tree changes may affect implementation.
- Do not commit changes.
- Do not treat silence as approval.

## Gate 1: Test Plan And Skeleton

If Gate 1 requires file edits for a compilation skeleton, list the files and intended skeleton changes first.

Do not edit files during Gate 1 unless the user explicitly approves Gate 1 file edits.

If file edits are not explicitly approved, provide the skeleton as an outline only.

Provide only:

1. selected task summary
2. selected target repository
3. task status update
4. confirmed scope
5. tests to add or update
6. tests to keep skipped / disabled / pending
7. minimal compilation skeleton or outline
8. verification commands expected
9. risks / open questions

Then stop and wait for explicit approval.

Do not complete business logic during Gate 1.

If adding tests, keep them skipped, disabled, or pending until Gate 2 unless the user explicitly approves otherwise.

If the skeleton requires production changes, keep them minimal and list the files clearly.

## Gate 2: Implementation

After Gate 1 approval:

1. enable one approved test
2. implement only enough production logic for that test
3. run that test in the selected target repository
4. fix production logic within selected task scope until it passes
5. run the narrowest relevant regression test set in the selected target repository
6. repeat for the next approved test

Do not change test expectations unless the test is incorrect for the selected task and the user approves the change.

Do not implement logic for future tasks.

Do not perform unrelated cleanup.

Gate 2 is complete only when:

- all approved tests for the selected task are enabled
- all approved tests for the selected task pass, or failures are clearly explained
- the narrowest relevant regression test set passes, or failures are clearly explained
- changes remain within the selected task scope
- changes remain within the selected target repository

## Completion Summary

When the task is complete, summarize:

1. selected target repository
2. changed files
3. tests enabled
4. behaviour implemented
5. verification commands run
6. passing tests
7. failing or not-run tests
8. risks or follow-ups

End with:

```text
Next: $wf-task-verify <task-id>
```
