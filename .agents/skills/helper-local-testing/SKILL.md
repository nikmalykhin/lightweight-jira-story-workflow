---
name: helper-local-testing
description: Helper skill used by wf-* workflow skills to plan and report local verification, formatting, Testcontainers, Colima, Docker runtime checks, and narrow test commands.
---

# Helper: Local Testing

Use this helper skill when planning or running local verification.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

This skill supports:

- `$wf-task-implement <story-key> <task-id>`
- `$wf-task-verify <task-id>`
- `$wf-task-commit <task-id>` when verification status is needed

## Purpose

Define the narrowest useful local verification for the selected task.

This skill does not define implementation scope.
Implementation scope comes from the selected task in the task plan.
Run verification from the selected task's target repository.

## Verification order

Prefer this order:

1. formatting, only if relevant
2. selected task test
3. narrow regression test set
4. broader suite only if explicitly required or approved

Do not run broad test suites by default.

## Formatting

If Kotlin source or test files changed, run or recommend:

```bash
./gradlew ktlintFormat
```

If formatting is not run, state why.

## Test commands

Use the narrowest relevant test command first.

Prefer a single test class or specific test where possible.

Examples:

```bash
./gradlew test --tests "<TestClassName>"
./gradlew integrationTest --tests "<TestClassName>"
```

Use repository-specific test commands when known.

Do not invent commands if the repository uses different conventions.

## Docker and Testcontainers

Container-based tests require a working Docker-compatible runtime.

If using Colima, the environment may require:

```bash
export DOCKER_HOST=unix://${HOME}/.colima/default/docker.sock
export TESTCONTAINERS_RYUK_DISABLED=true
export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock
export TESTCONTAINERS_HOST_OVERRIDE=127.0.0.1
```

Use only variables required by the repository or local environment.

If a container-based test fails, distinguish between:

environment/runtime failure
application failure
test logic failure

Do not change production or test code to hide Docker, Colima, or Testcontainers setup issues.

## Verification reporting

Report:

1. formatting command run, if any
2. focused test command run
3. regression command run, if any
4. skipped commands and reasons
5. environment issues, if any
6. failing tests, if any

Keep the report concise.
