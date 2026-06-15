---
name: wf-task-commit
description: Workflow entrypoint to prepare or create a scoped Conventional Commit for one completed task, using the Jira ticket as the required commit scope.
---

# Workflow: Task Commit

Use this workflow skill when the user invokes `$wf-task-commit`.

Expected input:

```text
$wf-task-commit <task-id>
```

Optional input when multiple story task plans may exist:

```text
$wf-task-commit <story-key> <task-id>
```

## Requirement language

The words `MUST`, `MUST NOT`, and `SHOULD` are used according to RFC 2119.

## Purpose

Prepare or create a commit for one completed and verified task.

The commit MUST include only changes for the selected task.

Use these helpers when needed:

- `.agents/skills/helper-repo-context/SKILL.md`
- `.agents/skills/helper-story-task-plan/SKILL.md`
- `.agents/skills/helper-local-testing/SKILL.md`

Use `.temp/<story-key>/repo-context.md` when present.

## Commit format

Use Conventional Commits with the Jira ticket as the scope:

```text
<type>(<Jira-ticket>): <description>
```

Examples:

```text
feat(BAU-1234): add document lookup repository
fix(BAU-1234): handle missing document metadata
test(BAU-1234): add repository integration coverage
```

## Commit type

Use the smallest appropriate type.

Default types:

- `feat` — new behaviour
- `fix` — corrected behaviour
- `test` — test-only changes

Other Conventional Commit types MAY be used only when clearly appropriate, for example `refactor`, `chore`, `docs`, `ci`, `build`, `style`, or `perf`.

## Pre-checks

Before proposing or creating a commit:

1. confirm the selected task ID
2. confirm the Jira story key
3. read the selected task from `.temp/<story-key>/<story-key>-task-plan.md`
4. read the selected task status and stop for explicit user approval if it is not `Status: In progress`
5. run `git status --short`
6. run `git diff --name-only`
7. confirm changed files belong to the selected task
8. confirm implementation verification status

If the task plan is missing or the selected task ID is not found, stop.
If unrelated changes exist, stop and ask the user how to handle them.

If the selected task status is not `Status: In progress`, stop and ask whether to continue before preparing or creating the commit.
If the selected task status is missing, stop and ask whether to update the task plan to the current lifecycle schema.
If `$wf-task-verify` has not passed, stop unless the user explicitly accepts the risk.

## Required verification before commit

Before creating a commit, run:

```
./gradlew clean build test
```

Then run:

```
snyk test --severity-threshold=high --policy-path=.snyk
```

If either command cannot be run, fails, or is not applicable, report:

1. command
2. result
3. reason
4. whether the user explicitly approves committing anyway

Do not commit with failed or skipped required verification unless the user explicitly approves.

## Rules
- MUST NOT create a commit unless the user explicitly asks.
- MUST NOT edit production or test files.
- MUST NOT implement fixes.
- MUST NOT stage unrelated files.
- MUST NOT commit adjacent task changes.
- MUST NOT commit if `$wf-task-verify` has not passed unless the user explicitly accepts the risk.
- MUST NOT create mixed-purpose commits.
- MUST NOT mark the selected task `Status: Committed` unless `git commit` succeeds.
- SHOULD prefer one commit per completed task.
- SHOULD prefer a single-line commit message.
- SHOULD use a commit body only when extra review context is useful.
- SHOULD keep the description concise.
- SHOULD prefer imperative style.
- MUST NOT add a trailing full stop.

## Output

When preparing a commit, report:

1. selected task
2. selected task status
3. changed files
4. scope check
5. verification status
6. Snyk status
7. proposed commit message
8. commit readiness

When creating a commit, stage only files that belong to the selected task.

After `git commit` succeeds, update only the selected task in `.temp/<story-key>/<story-key>-task-plan.md` to:

```text
Status: Committed
```

Do not stage the post-commit task plan status update before the selected task commit.
