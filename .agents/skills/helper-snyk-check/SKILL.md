---
name: helper-snyk-check
description: Helper skill used by wf-* workflow skills to verify a clean post-commit repository state, run Snyk, attempt dependency-based remediation in build.gradle.kts, fall back to .snyk ignores when remediation fails, and stop after three failed fix attempts.
---

# Helper: Snyk Check

Use this helper skill when a workflow needs to run or interpret a post-commit Snyk scan.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

This skill supports:

- `$wf-task-commit <task-id>` when post-commit Snyk validation or remediation is required

## Purpose

Validate that the selected target repository is fully committed, run Snyk, and handle dependency-focused remediation in a controlled way.

This skill does not define implementation scope.
Implementation scope comes from the selected task in the task plan.
Run all checks and edits in the selected task's target repository.
This helper may leave follow-up dependency or `.snyk` changes that require a second commit by the calling workflow.

## Preconditions

Before running Snyk:

1. confirm the selected repository and task context
2. confirm the workflow already created the intended commit
3. run `git status --short`
4. run `git diff --name-only`

Treat a clean working tree as evidence that all intended code is committed.

If the repository is not clean before the Snyk step, stop and ask the user how to proceed.

## Default Command

Run:

```bash
snyk test --severity-threshold=high --policy-path=.snyk
```

If Snyk is unavailable, unauthenticated, or fails for environment reasons, stop and ask the user to resolve the setup before continuing.

## Fix Strategy

Only attempt automated remediation for dependency issues that can be addressed in `build.gradle.kts`.

Do not modify production or test code to satisfy Snyk.

Use at most three remediation attempts in one workflow run.

Each attempt must follow this order:

1. identify one actionable Snyk issue from the current scan output
2. prefer updating an existing dependency version in `build.gradle.kts`
3. if the failing dependency is not declared directly, add an explicit dependency entry under a comment named `Transient dependencies for Snyk`
4. rerun the Snyk command
5. if the issue is fixed and the scan passes, stop and report success
6. if the issue is fixed but another issue remains, continue with the next attempt
7. if the attempted dependency change does not help, roll back that dependency change, add an ignore for that specific Snyk issue in `.snyk`, and rerun Snyk

Prefer the smallest dependency change that addresses the reported issue.

## Dependency Update Rules

When editing `build.gradle.kts`:

- prefer changing an existing declared version over adding a new block
- keep the existing dependency style used by the repository
- if a direct declaration is missing, add the smallest explicit dependency needed under:

```kotlin
// Transient dependencies for Snyk
```

- avoid changing unrelated dependencies
- revert only the attempted dependency change if it does not improve the Snyk result

If multiple `build.gradle.kts` files exist, use only the file relevant to the selected target repository module.

## Ignore Rules

Use an ignore only after one dependency remediation attempt for the same issue has failed.

Prefer a tool-driven ignore command when available, for example:

```bash
snyk ignore --id=<issue-id> --reason="<short reason>" --expiry=<date> --policy-path=.snyk
```

If a command-based ignore is not available, update `.snyk` carefully and keep the ignore scoped to the single reported issue.

When adding an ignore:

- include the issue ID
- include a short reason that remediation did not work in the current repository state
- include an expiry date when the repository or tool convention requires one

## Retry Limit

Count one remediation attempt each time you choose a Snyk issue and try to fix it through `build.gradle.kts`.

If Snyk still fails after three remediation attempts, stop and ask the user what to do next.

Do not keep retrying beyond three attempts.

## Success Handoff

If Snyk passes after helper-guided remediation and the working tree now contains only the remediation files, report that a follow-up commit is required.

The helper MUST NOT create that commit itself.
The calling workflow is responsible for staging and creating the second commit.

## Reporting

Report:

1. committed-state check result
2. Snyk command run
3. current blocking issue IDs and packages
4. each remediation attempt and whether it changed `build.gradle.kts` or `.snyk`
5. each rollback performed
6. whether a retry passed or still failed
7. whether user input is required after the third failed attempt
8. whether a follow-up commit is required because remediation changes remain in the working tree

Keep the report concise.
