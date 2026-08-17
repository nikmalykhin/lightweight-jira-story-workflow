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

Task plans are story-scoped, so the story key is required to locate `.temp/<story-key>/story-plan.md`.

## Purpose

Implement exactly one selected task from the story task plan.

The task plan is the source of truth for scope, target repository, dependencies, expected tests, and verification notes.

## Inputs

Use:

- selected `task-id`
- `.temp/<story-key>/story-plan.md`
- selected task `Repository: <repo-id>`
- `.temp/<story-key>/<repo-id>/repo-context.md`
- `.agents/skills/helper-repo-context/SKILL.md`
- `.agents/skills/helper-story-task-plan/SKILL.md`
- `.agents/skills/helper-local-testing/SKILL.md`, when verification is needed

Do not create workflow notes, scratch files, context files, or extra markdown artifacts during task implementation.
Only these non-target-repository writes are allowed:

- the selected task status update in `.temp/<story-key>/story-plan.md`

Inside the selected target repository, create or edit only files directly required for the selected task implementation, including task-scoped test files.

## Pre-Checks

Before starting Gate 1:

1. confirm the selected task ID exists in the task plan
2. confirm the selected task has exactly one `Repository: <repo-id>`
3. confirm the selected repository context exists at `.temp/<story-key>/<repo-id>/repo-context.md`
4. confirm the selected task scope from the task plan
5. confirm the selected task status from the task plan
6. confirm target repository context using helper-repo-context comparison rules
7. confirm the selected repository exists in `repos.md`
8. confirm the selected repository has a local checkout path in `.env`
9. confirm the selected target repository current branch equals the configured `Default branch` from `repos.md`
10. confirm the selected target repository is exactly up to date with `origin/<default-branch>`
11. run `git status --short` in the selected target repository
12. stop if repository context conflicts with the snapshot
13. stop if the selected repository is missing from `repos.md`
14. stop if `.env` is missing or the selected repository path is missing in `.env`, and ask the user to fix local repository configuration before continuing
15. stop if the selected target repository is not on the configured default branch
16. stop if the selected target repository default branch is ahead, behind, diverged, or otherwise not exactly up to date with `origin/<default-branch>`
17. stop if unrelated working tree changes in the selected target repository may affect this task
18. stop if the selected task appears to require changes in another repository
19. stop if the selected task is already `Status: Committed`
20. stop if the selected task status is missing and ask whether to update the task plan to the current lifecycle schema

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
- Stop if the task plan is missing and ask the user to run `$wf-story-plan <story-key>` and explicitly confirm writing the task plan.
- Stop if the task plan has not been verified unless the user explicitly accepts the risk.
- Stop if repository context conflicts with `.temp/<story-key>/<repo-id>/repo-context.md` using helper-repo-context comparison rules.
- Stop if the selected repository is missing from `repos.md`.
- Stop if `.env` is missing or the selected repository checkout path is missing from `.env`.
- Stop if the selected target repository is not on the configured default branch from `repos.md`.
- Stop if the selected target repository is not exactly up to date with `origin/<default-branch>`.
- Stop if unrelated working tree changes may affect implementation.
- Do not commit changes.
- Do not treat silence as approval.
- Do not create markdown notes, scratch files, temporary context files, or any other artifacts not directly required by the selected task implementation.
- Do not modify the openapi.yml files manually, use the gradle task if needed. 

## Gate 1: Test Plan And Skeleton

Gate 1 must start by searching for and reading the files explicitly mentioned in the selected task, then reading the smallest directly related code needed to understand those files in context.

If the task mentions no concrete files, start Gate 1 by searching for the task's named components, endpoints, classes, packages, tests, or domains before proposing edits.

If Gate 1 requires file edits for a compilation skeleton, list the files and intended skeleton changes first.

Do not edit files during Gate 1 unless the user explicitly approves Gate 1 file edits.

If file edits are not explicitly approved, provide the skeleton as an outline only.

Provide only:

1. selected task summary
2. selected target repository
3. task status update
4. confirmed scope
5. files searched and analyzed first
6. tests to add or update
7. tests to keep skipped / disabled / pending
8. minimal compilation skeleton or outline
9. verification commands expected
10. risks / open questions

Then stop and wait for explicit approval.

Do not complete business logic during Gate 1.

If adding tests, keep them skipped, disabled, or pending until Gate 2 unless the user explicitly approves otherwise.

If the skeleton requires production changes, keep them minimal and list the files clearly.

## Gate 2: Implementation

After Gate 1 approval:

1. treat the user's clear and direct approval to proceed to Gate 2 as approval to create the specific Gate 1 files already proposed for the selected task
2. create the planned test file updates from Gate 1 before creating any production implementation
3. enable one approved test
4. implement only enough production logic for that test
5. run that test in the selected target repository
6. fix production logic within selected task scope until it passes
7. run the narrowest relevant regression test set in the selected target repository
8. repeat for the next approved test

Do not change test expectations unless the test is incorrect for the selected task and the user approves the change.

Do not implement logic for future tasks.

Do not perform unrelated cleanup.

Do not ask for a second approval to create the specific Gate 1 files after the user has clearly approved proceeding to Gate 2.
This automatic file-creation permission applies only to the specific Gate 1 files and changes already proposed.
If additional files are needed beyond the approved Gate 1 plan, stop and ask for explicit approval before broadening scope.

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
