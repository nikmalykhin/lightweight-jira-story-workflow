# AGENTS.md

This repository uses a lightweight Jira story workflow driven by AI skills.

`AGENTS.md` is the orchestration layer.
Workflow skills define user-invoked process steps.
Helper skills define reusable behavior used by workflow skills.

If a workflow skill or helper skill conflicts with this file, follow the stricter scope-control and approval rule.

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

## Repository Context

Before any repository-dependent workflow, use:

```text
.agents/skills/helper-repo-context/SKILL.md
```

Use it to confirm:

1. current Git repository
2. current branch
3. remote origin
4. presence of `.agents/`
5. presence of `AGENTS.md`

Do not rely on hardcoded repository names.
Do not write engineer-specific absolute home directory paths to generated repository context snapshots.

If the detected repository conflicts with the Jira story, task plan, or user request, stop and ask for clarification.

Treat repository name, remote origin, and agent setup presence as repository identity.
Treat repository root and current branch as local diagnostic context unless a workflow explicitly requires them.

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

Use this file as the durable story context for `$wf-story-plan`, `$wf-task-plan-create`, and `$wf-task-plan-verify`.

Do not split story context persistence into a separate workflow. `story-context.md` is the durable output of `$wf-story-kick-off`.

## Workflow Flow

Default flow:

```text
$wf-story-kick-off <jira-story>
  -> $wf-story-plan
  -> $wf-task-plan-create
  -> $wf-task-plan-verify <story-key>
  -> $wf-task-implement <task-id>
  -> $wf-task-verify <task-id>
  -> $wf-task-commit <task-id>
```

Run workflow skills in order unless the user explicitly asks otherwise.

When multiple story task plans may exist, task workflows may use `<story-key> <task-id>` to disambiguate.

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
- identify ambiguity
- interpret acceptance criteria
- decide whether the story is ready for planning

Allowed writes:

- `.temp/<story-key>/repo-context.md`
- `.temp/<story-key>/story-context.md`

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
- identify task dependencies
- define assumptions and risks
- recommend implementation order

Do not edit files.
Do not implement code.
Do not create the task plan file directly; use `$wf-task-plan-create`.

### `$wf-task-plan-create`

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
- preserve stable task IDs and task statuses unless the user explicitly approves changing them
- do not edit production files
- do not edit test files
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
- when verification passes, record the verification result in the task plan

Input file:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

Run this verification as fresh-context review.
Use a fresh AI chat or a subagent when available.

If the verdict is `Ready for $wf-task-implement`, update only the plan verification section in the task plan.

Do not edit production files.
Do not implement anything.

### `$wf-task-implement <task-id>`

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
- as the first workflow action after pre-checks, mark the selected task `Status: In progress`
- implement only the selected task ID
- do not implement adjacent tasks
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

Run this verification as fresh-context review.
Use a fresh AI chat or a subagent when available.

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

- prepare or create a commit for one completed and verified task

Rules:

- do not create a commit unless the user explicitly asks
- if the selected task is not `Status: In progress`, stop and ask before preparing or creating the commit
- confirm changed files belong to the selected task
- follow repository commit convention
- stage only relevant files
- after a successful commit, update the selected task to `Status: Committed`
- stop if unrelated changes exist

## Generated Story Files

Generated story workflow files live under:

```text
.temp/<story-key>/
  repo-context.md
  story-context.md
  <story-key>-task-plan.md
```

`repo-context.md` stores privacy-safe repository identity and a local checkout hint.
`story-context.md` stores the clarified story snapshot from `$wf-story-kick-off`.
`<story-key>-task-plan.md` stores the implementation plan, verification status, and per-task lifecycle status.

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
10. task dependencies
11. in scope and out of scope per task
12. expected tests per task
13. verification notes

Each implementation task must have a stable ID, for example:

```text
task-001
task-002
task-003
```

Each implementation task must have one lifecycle status:

```text
Status: Planned
Status: In progress
Status: Committed
```

## Scope Control

Treat the active workflow, story, task plan, and selected task ID as hard scope boundaries.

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

Do not continue automatically.

Valid approval examples:

```text
approved
proceed
continue
continue to Gate 1
continue to Gate 2
approved with the following changes...
```

Not approval:

```text
silence
unrelated comments
questions
partial feedback requiring changes
```

## Final Rule

When uncertain, choose the narrower scope and stop for user approval.
