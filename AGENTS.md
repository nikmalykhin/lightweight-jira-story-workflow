# AGENTS.md

This repository is a central Codex control center for a lightweight Jira story workflow.

`AGENTS.md` is the orchestration layer.
Workflow skills define user-invoked process steps.
Helper skills define reusable behavior used by workflow skills.

If a workflow skill or helper skill conflicts with this file, follow the stricter scope-control, repository-safety, and approval rule.

## Operating Model

Run Codex from this central workflow repository.

Target repositories are selected from:

```text
repos.md
```

Target repositories are where production, test, build, and commit work happens.
This central workflow repository is where shared workflow artifacts live.

`repos.md` stores repository identity and the env var name for each developer-local checkout path.
Actual checkout paths live in local `.env` or the process environment.
Use `.env.example` as the committed template.
Do not commit `.env`.

Do not assume the target repository is the current working directory.
Do not rely on hardcoded repository names.
Do not write engineer-specific absolute local paths to shared workflow artifacts.
Ignore target repository `AGENTS.md` files for now; use only this central workflow repository's `AGENTS.md` and skill files for workflow instructions, including in fresh-context and subagent reviews.

## Skill Layout

Human-invoked workflow skills use the `wf-*` prefix:

```text
.agents/skills/wf-story-kick-off/SKILL.md
.agents/skills/wf-story-plan/SKILL.md
.agents/skills/wf-task-plan-create/SKILL.md
.agents/skills/wf-task-plan-verify/SKILL.md
.agents/skills/wf-task-implement/SKILL.md
.agents/skills/wf-task-verify/SKILL.md
.agents/skills/wf-task-commit/SKILL.md
```

Reusable helper skills use the `helper-*` prefix:

```text
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-story-task-plan/story-task-plan-template.md
.agents/skills/helper-local-testing/SKILL.md
```

Do not use helper skills as standalone workflow entrypoints.

## Target Repository Context

Before any repository-dependent workflow, use:

```text
.agents/skills/helper-repo-context/SKILL.md
```

Use it to:

1. read available target repositories from `repos.md`
2. resolve the selected repository checkout path from the `Local checkout env` variable
3. select one or more target repositories when the story scope is not yet fixed
4. confirm selected repository identity
5. confirm current branch and default branch readiness
6. confirm remote origin
7. check whether the selected repository is up to date with its default branch
8. check whether the selected repository working tree is clean when required
9. optionally run baseline local tests when the active workflow asks for it and the user approves

Repository context snapshots live at:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

Treat repository ID, repository name, and the remote owner/repository from the canonical remote origin as repository identity.
Treat repository root, current branch, freshness, SSH host aliases, and baseline test result as diagnostic context.

If the selected target repository conflicts with the Jira story, task plan, or user request, stop and ask for clarification.

## Story Context

For Jira story clarification and planning, use:

```text
.agents/skills/helper-story-context/SKILL.md
```

Use it when architecture, testing strategy, team agreements, or repository conventions may affect story scope, assumptions, risks, or task boundaries.

When a story key is known, `$wf-story-kick-off` saves the clarified story snapshot to:

```text
.temp/<story-key>/story-context.md
```

Use this file as the durable story context for `$wf-story-plan`, `$wf-task-plan-create <story-key>`, and `$wf-task-plan-verify`.

Do not split story context persistence into a separate workflow. `story-context.md` is the durable output of `$wf-story-kick-off`.
If `.temp/<story-key>/story-context.md` is missing, stop and ask the user to run `$wf-story-kick-off <jira-story>` first.

## Workflow Flow

Default flow:

```text
$wf-story-kick-off <jira-story>
  -> $wf-story-plan
  -> $wf-task-plan-create <story-key>
  -> $wf-task-plan-verify <story-key>
  -> $wf-task-implement <story-key> <task-id>
  -> $wf-task-verify <task-id>
  -> $wf-task-commit <task-id>
```

Run workflow skills in order unless the user explicitly asks otherwise.

`$wf-task-implement` requires `<story-key> <task-id>` in the central workflow repository because task plans are story-scoped.

`$wf-task-verify` and `$wf-task-commit` may use only `<task-id>` when they run in the same context after implementation and the story key is already established by earlier workflow steps.

Fresh-context `$wf-task-verify` and `$wf-task-commit` runs must use `<story-key> <task-id>`.

Do not skip from planning to implementation unless the task plan exists and has been verified or the user explicitly accepts the risk.

## Workflow Skills

### `$wf-story-kick-off <jira-story>`

Use:

```text
.agents/skills/wf-story-kick-off/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-context/SKILL.md
```

Purpose:

- clarify the Jira story
- confirm business intent
- identify scope
- select affected target repositories
- identify ambiguity
- interpret acceptance criteria
- decide whether the story is ready for planning

Allowed writes:

- `.temp/<story-key>/story-context.md`
- `.temp/<story-key>/<repo-id>/repo-context.md`

Do not create implementation tasks.
Do not implement code.

### `$wf-story-plan`

Use:

```text
.agents/skills/wf-story-plan/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
```

Purpose:

- convert the clarified story into isolated implementation tasks
- assign exactly one target repository to every task
- identify task dependencies, including cross-repository dependencies
- define assumptions and risks
- recommend implementation order

Do not edit files.
Do not implement code.
Do not create the task plan file directly; use `$wf-task-plan-create <story-key>`.

### `$wf-task-plan-create <story-key>`

Use:

```text
.agents/skills/wf-task-plan-create/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-story-task-plan/story-task-plan-template.md
```

Purpose:

- create or update a story-level task plan file from the planning output

Output location:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

Rules:

- check whether the task plan already exists before writing
- if the task plan exists, ask whether to update or rewrite it
- require every task to declare exactly one `Repository: <repo-id>`
- preserve stable task IDs and task statuses unless the user explicitly approves changing them
- preserve repository assignment unless the user explicitly approves changing it
- do not edit target repository production files
- do not edit target repository test files
- do not implement anything

### `$wf-task-plan-verify <story-key>`

Use:

```text
.agents/skills/wf-task-plan-verify/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
```

Purpose:

- verify the task plan against the Jira story
- check coverage, isolation, dependencies, scope, and missing acceptance criteria
- verify every task declares exactly one target repository
- verify no task spans multiple repositories
- when verification passes, record the verification result in the task plan

Input file:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

Run this verification as fresh-context review.
Use a fresh Codex chat or a subagent when available.
Fresh-context reviewers and subagents must ignore target repository `AGENTS.md` files.

If the verdict is `Ready for $wf-task-implement`, update only the plan verification section in the task plan.

Do not edit target repository production files.
Do not implement anything.

### `$wf-task-implement <story-key> <task-id>`

Use:

```text
.agents/skills/wf-task-implement/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-local-testing/SKILL.md
```

Purpose:

- implement one selected task from the verified task plan

Rules:

- use the task plan as the primary source of scope
- read the selected task's `Repository: <repo-id>`
- operate only in the selected task's target repository
- as the first workflow action after pre-checks, mark the selected task `Status: In progress`
- implement only the selected task ID
- do not implement adjacent tasks
- do not modify more than one target repository for one task
- follow the approval-gated implementation workflow from `.agents/skills/wf-task-implement/SKILL.md`
- stop at every approval gate
- do not treat silence as approval
- stop if the selected task is already `Status: Committed`

### `$wf-task-verify <task-id>`

Use:

```text
.agents/skills/wf-task-verify/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-local-testing/SKILL.md
```

Purpose:

- verify implementation of one selected task
- compare changed files and behavior against the task plan
- check whether verification was sufficient
- identify scope creep or missing work
- fail if the task changed more than one target repository

Run this verification as fresh-context review.
Use a fresh Codex chat or a subagent when available.
Fresh-context reviewers and subagents must ignore target repository `AGENTS.md` files.

Do not commit.
Do not implement unrelated fixes.

### `$wf-task-commit <task-id>`

Use:

```text
.agents/skills/wf-task-commit/SKILL.md
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/helper-local-testing/SKILL.md
```

Purpose:

- prepare or create a commit for one completed and verified task in exactly one target repository

Rules:

- do not create a commit unless the user explicitly asks
- if the selected task is not `Status: In progress`, stop and ask before preparing or creating the commit
- confirm changed files belong to the selected task and selected target repository
- follow target repository commit convention when present
- stage only relevant files in the selected target repository
- after a successful target repository commit, update the selected task to `Status: Committed` in the central task plan
- do not stage central `.temp` updates into the target repository commit
- stop if unrelated changes exist

## Generated Story Files

Generated story workflow files live under:

```text
.temp/<story-key>/
  story-context.md
  <story-key>-task-plan.md
  <repo-id>/
    repo-context.md
```

`story-context.md` stores the clarified Jira story snapshot from `$wf-story-kick-off`.
`<story-key>-task-plan.md` stores the implementation plan, verification status, repository assignment, and per-task lifecycle status.
`<repo-id>/repo-context.md` stores privacy-safe target repository identity and readiness context.

Do not create extra story artifacts unless a workflow explicitly requires them.

## Task Plan Requirements

A task plan must include:

1. story key
2. story summary
3. source context
4. assumptions
5. risks / open questions
6. plan verification status
7. implementation tasks
8. task IDs
9. task status
10. exactly one repository per task
11. task dependencies
12. in scope and out of scope per task
13. expected tests per task
14. verification notes

Each implementation task must have a stable ID, for example:

```text
task-001
task-002
task-003
```

Each implementation task must have exactly one repository:

```text
Repository: <repo-id>
```

Each implementation task must have one lifecycle status:

```text
Status: Planned
Status: In progress
Status: Committed
```

## Repository Boundaries

One implementation task must target exactly one repository.

If a Jira story needs changes in multiple repositories, split the work into separate per-repository tasks.

A task must not modify more than one target repository.

Cross-repository dependencies are allowed only as dependencies between separate tasks.
State these dependencies explicitly in the task plan and implementation order.

Central workflow rules control process.

## Shared Artifact Safety

Shared workflow artifacts must not contain engineer-specific absolute local paths.

Use repository IDs, repository names, remote origins, and normalized home-relative paths only when a path is unavoidable.

Do not use a local checkout path as repository identity.

## Scope Control

Treat the active workflow, story, task plan, selected task ID, and selected target repository as hard scope boundaries.

Do not inspect or modify unrelated repository areas.

If broader scope appears required:

1. explain what was found
2. explain why broader scope may be required
3. stop and wait for explicit user approval

## Approval Rule

Implementation requires explicit approval at each gate defined in:

```text
.agents/skills/wf-task-implement/SKILL.md
```

The implementation workflow uses two gates:

1. Gate 1: Test plan and skeleton
2. Gate 2: Implementation

Do not treat silence, prior approval, or task-plan verification as approval to implement.
