---
name: wf-task-verify
description: Workflow entrypoint to verify one completed single-repository task implementation against the story task plan, changed files, and local test evidence.
---

# Workflow: Task Verify

Use this workflow skill after `$wf-task-implement` to verify one completed task implementation against the story task plan.

## Purpose

Verify that the implementation matches the selected task, stays within the selected target repository, and has sufficient verification evidence.

This workflow is a review step before `$wf-task-commit`.

## Input

Expected input:

```text
$wf-task-verify <task-id>
```

Use `<task-id>` only when running in the same context after `$wf-task-implement <story-key> <task-id>` has established the story key.

Required input for fresh-context verification or when the story key is ambiguous:

```text
$wf-task-verify <story-key> <task-id>
```

Use the task plan at:

```text
.temp/<story-key>/story-plan.md
```

Use the selected task's repository context at:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

## Required Helpers

Use:

```text
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-local-testing/SKILL.md
```

## Fresh-Context Review

Run this verification as a fresh-context review.

Preferred options:

1. explicitly ask Codex to spawn a verification subagent when available, or
2. use a fresh Codex chat

The reviewer must use only:

- selected task ID
- selected task `Repository: <repo-id>`
- `.temp/<story-key>/story-plan.md`
- `.temp/<story-key>/<repo-id>/repo-context.md`
- current git diff and status from the selected target repository
- implementation summary, if provided
- verification output, if provided
- `AGENTS.md`
- relevant workflow and helper skill files

The reviewer must ignore target repository `AGENTS.md` files.

Do not rely on previous chat context.

If local verification must be rerun in the fresh-context review, explicitly apply `.agents/skills/helper-local-testing/SKILL.md` before choosing commands or interpreting environment-related failures.

## Rules

- Do not edit production files.
- Do not edit test files.
- Do not implement fixes unless the user explicitly asks after the review.
- Do not commit changes.
- Do not inspect unrelated target repository areas.
- If the task plan is missing, stop and ask the user to run `$wf-story-plan <story-key>` and explicitly confirm writing the task plan.
- If the selected task ID is missing from the task plan, stop.
- If the selected task lacks exactly one repository, stop.
- If repository context conflicts with `.temp/<story-key>/<repo-id>/repo-context.md` using helper-repo-context comparison rules, stop.
- If unrelated working tree changes make verification unsafe, stop and ask how to proceed.
- Fail verification if the selected task changed more than one target repository.
- Fail verification if the implementation includes scope from another repository task.
- If a verification command fails due to environment or runtime setup, do not treat the first failure as implementation evidence.
- For environment or runtime failures such as Colima, Docker, Testcontainers, Gradle runtime setup, or formatting/tooling setup like `ktlint`, first apply `helper-local-testing` guidance and rerun the narrowest relevant command once.
- If the rerun fails for the same environment or runtime reason, stop verification and ask the user to inspect the local setup before continuing.
- If the rerun fails for an application or test logic reason instead, continue the review and report that failure as implementation evidence.

## Verification Checks

Check:

1. selected task scope
2. selected target repository
3. changed files in the selected target repository
4. whether changed files belong to the selected task
5. whether adjacent tasks were implemented
6. whether any changes were made in another target repository for this task
7. whether expected tests were added or updated
8. whether verification commands were run in the selected target repository
9. whether narrow regression was run or justified as not run
10. whether failures or skipped checks are explained
11. whether risks or follow-ups are documented
12. whether the implementation is ready for commit
13. whether environment-related verification failures were retried once using `helper-local-testing`

## Git Checks

Use narrow checks in the selected target repository:

```text
git status --short
git diff --name-only
git diff --stat
```

Inspect detailed diffs only for files relevant to the selected task.

## Local Verification Failure Handling

When a verification command fails, classify it before deciding the verdict:

1. If the failure indicates environment or runtime setup, apply `helper-local-testing` and choose the narrowest retry command.
2. Rerun the relevant formatting or test command once with the required local setup.
3. If the second attempt fails for the same environment or runtime reason, stop and ask the user to inspect the setup.
4. If the second attempt reaches a real failing test or application failure, continue the verification and report that failure normally.

Environment or runtime setup examples:

- Docker daemon unavailable
- Colima socket or `DOCKER_HOST` mismatch
- Testcontainers runtime connectivity failure
- missing local formatting or tooling prerequisites needed to run the planned verification command

Do not keep retrying beyond the single helper-guided rerun.

## Output

Use this structure:

1. Verdict
2. Selected task
3. Selected target repository
4. Scope check
5. Changed files
6. Test and verification check
7. Risks / follow-ups
8. Required fixes, if any
9. Recommendation

If verification stopped due to repeated environment failure, state that the helper-guided retry was attempted and that user inspection is required before another review run.

## Verdict

Use one of:

```text
Ready for $wf-task-commit
Needs minor fixes
Needs major fixes
Scope violation
Not safe to commit
```

## Recommendation

If ready, end with:

```text
Next: $wf-task-commit <task-id>
```

If not ready, state the minimum required fixes before commit.
