---
name: wf-task-commit
description: Workflow entrypoint to prepare or create a scoped Conventional Commit for one completed single-repository task, using the Jira ticket as the required commit scope.
---

# Workflow: Task Commit

Use this workflow skill when the user invokes `$wf-task-commit`.

Expected input:

```text
$wf-task-commit <task-id>
```

Use `<task-id>` only when running in the same context after `$wf-task-implement <story-key> <task-id>` and `$wf-task-verify <task-id>` have established the story key.

Required input for fresh-context commit or when the story key is ambiguous:

```text
$wf-task-commit <story-key> <task-id>
```

## Requirement Language

The words `MUST`, `MUST NOT`, and `SHOULD` are used according to RFC 2119.

## Purpose

Prepare or create a commit for one completed and verified task in exactly one target repository.

The commit MUST include only changes for the selected task and selected target repository.

Use these helpers when needed:

- `.agents/skills/helper-repo-context/SKILL.md`
- `.agents/skills/helper-story-task-plan/SKILL.md`
- `.agents/skills/helper-local-testing/SKILL.md`
- `.agents/skills/helper-snyk-check/SKILL.md`

Use the selected task's repository context:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

## Commit Format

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

If `helper-snyk-check` fixes Snyk successfully and leaves remediation changes to commit, create a second commit that also uses the Jira ticket as the scope.

## Commit Type

Use the smallest appropriate type.

Default types:

- `feat` - new behaviour
- `fix` - corrected behaviour
- `test` - test-only changes

Other Conventional Commit types MAY be used only when clearly appropriate, for example `refactor`, `chore`, `docs`, `ci`, `build`, `style`, or `perf`.

## Pre-Checks

Before proposing or creating a commit:

1. confirm the selected task ID
2. confirm the Jira story key
3. read the selected task from `.temp/<story-key>/story-plan.md`
4. confirm the selected task has exactly one `Repository: <repo-id>`
5. read `.temp/<story-key>/<repo-id>/repo-context.md`
6. read the selected task status and stop for explicit user approval if it is not `Status: In progress`
7. run `git status --short` in the selected target repository
8. run `git diff --name-only` in the selected target repository
9. confirm changed files belong to the selected task
10. confirm no other target repository contains changes for this selected task
11. confirm implementation verification status

If the task plan is missing or the selected task ID is not found, stop.
If the selected task lacks exactly one repository, stop.
If unrelated changes exist, stop and ask the user how to handle them.

If the selected task status is not `Status: In progress`, stop and ask whether to continue before preparing or creating the commit.
If the selected task status is missing, stop and ask whether to update the task plan to the current lifecycle schema.
If `$wf-task-verify` has not passed, stop unless the user explicitly accepts the risk.

## Required Verification Before Commit

Before creating a commit, run required verification in the selected target repository.

Run `./gradlew ktlintFormat` before any test command when Kotlin source or test files changed.
If formatting is not run, report why.

Use `.agents/skills/helper-local-testing/SKILL.md` to choose the narrowest useful test command first.
Do not run a broader suite by default unless it is explicitly required by the target repository, task plan, or prior verification notes.

If a verification command fails due to environment or runtime setup, do not treat the first failure as commit evidence.
For environment or runtime failures such as Colima, Docker, Testcontainers, Gradle runtime setup, or formatting/tooling setup like `ktlint`, first apply `helper-local-testing` guidance and rerun the relevant command once.
If the rerun fails for the same environment or runtime reason, stop and ask the user to inspect the local setup before continuing.
If the rerun fails for an application or test logic reason instead, report that failure as verification evidence and do not commit without explicit user approval.

Common broader verification command, when explicitly required:

```text
./gradlew clean build test
```

After all required verification passes and after `git commit` succeeds, always apply `.agents/skills/helper-snyk-check/SKILL.md`.


Use repository-specific verification only when it is captured in `repos.md`, the task plan, or the implementation verification notes.
If the helper reports that Snyk is unavailable, unauthenticated, or otherwise blocked, stop and ask whether to continue.
If helper-guided Snyk remediation succeeds and leaves only remediation changes in `build.gradle.kts` or `.snyk`, stage only those remediation files and create a second target repository commit for the Snyk fix.
If helper-guided Snyk remediation leaves unrelated or ambiguous changes, stop and ask the user how to proceed before creating a second commit.

If any command cannot be run, fails, or is not applicable, report:

1. command
2. result
3. reason
4. whether the user explicitly approves committing anyway

Do not commit with failed or skipped required verification unless the user explicitly approves.
Do not treat the post-commit Snyk scan as optional when the repository supports it.

## Rules

- MUST NOT create a commit unless the user explicitly asks.
- MUST NOT edit production or test files.
- MUST NOT implement fixes.
- MUST NOT stage unrelated files.
- MUST NOT stage files from more than one target repository.
- MUST NOT commit adjacent task changes.
- MUST NOT commit if `$wf-task-verify` has not passed unless the user explicitly accepts the risk.
- MUST NOT create mixed-purpose commits.
- MUST NOT create a target repository commit that includes central workflow `.temp` updates.
- MUST NOT mark the selected task `Status: Committed` unless `git commit` succeeds in the selected target repository.
- MUST run `./gradlew ktlintFormat` before tests when Kotlin source or test files changed.
- MUST use `helper-local-testing` to guide one retry when verification fails due to environment or runtime setup.
- MUST stop and ask the user to inspect the local setup if the helper-guided retry fails for the same environment or runtime reason.
- MUST always use `helper-snyk-check` after a successful target repository commit.
- MUST create a second target repository commit when `helper-snyk-check` fixes Snyk successfully and leaves only remediation changes to commit.
- MUST stop and ask the user before a second commit if the helper leaves unrelated or ambiguous working tree changes.
- SHOULD prefer one commit per completed task.
- SHOULD use a concise second commit message that makes the Snyk remediation explicit.
- SHOULD prefer a single-line commit message.
- SHOULD use a commit body only when extra review context is useful.
- SHOULD keep the description concise.
- SHOULD prefer imperative style.
- MUST NOT add a trailing full stop.

## Output

When preparing a commit, report:

1. selected task
2. selected target repository
3. selected task status
4. changed files
5. scope check
6. verification status
7. whether environment-related verification failures were retried once using `helper-local-testing`
8. Snyk status
9. proposed primary commit message
10. proposed second commit message, if required
11. commit readiness

When creating a commit, stage only files that belong to the selected task in the selected target repository.

If `helper-snyk-check` reports successful remediation with remaining working tree changes, stage only the remediation files and create a second commit before finishing the workflow.
Prefer a commit message such as:

```text
chore(<Jira-ticket>): fix snyk findings
```

After the primary commit succeeds, the required post-commit Snyk step finishes, any required second Snyk-remediation commit succeeds, and no helper-guided Snyk remediation changes remain unresolved in the working tree, update only the selected task in `.temp/<story-key>/story-plan.md` to:

```text
Status: Committed
```

Do not stage the post-commit central task plan status update into the selected target repository commit.
