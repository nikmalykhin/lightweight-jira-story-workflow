# Agent workflow

This repository uses a lightweight Jira story workflow driven by skills.

The goal is to move from Jira story clarification to small, isolated, reviewable implementation tasks without broad repository analysis or uncontrolled scope expansion.

## Structure

```text
.agents/
  skills/
    wf-story-kick-off/
      SKILL.md
    wf-story-plan/
      SKILL.md
    wf-task-plan-create/
      SKILL.md
    wf-task-plan-verify/
      SKILL.md
    wf-task-implement/
      SKILL.md
    wf-task-verify/
      SKILL.md
    wf-task-commit/
      SKILL.md

    helper-repo-context/
      SKILL.md
    helper-story-context/
      SKILL.md
    helper-story-task-plan/
      SKILL.md
      story-task-plan-template.md
    helper-local-testing/
      SKILL.md

AGENTS.md

.temp/
  <story-key>/
    repo-context.md
    story-context.md
    <story-key>-task-plan.md
```

## Core idea

| Area | Purpose |
| --- | --- |
| `AGENTS.md` | Orchestrates the workflow and global rules |
| `.agents/skills/wf-*` | Human-invoked workflow entrypoints |
| `.agents/skills/helper-*` | Reusable behavior used by workflow skills |
| `.temp/<story-key>/repo-context.md` | Stores privacy-safe repository identity |
| `.temp/<story-key>/story-context.md` | Stores the clarified Jira story context |
| `.temp/<story-key>/<story-key>-task-plan.md` | Stores the implementation plan and task status |

The workflow is skills-first for AI CLI compatibility.

After `$wf-story-kick-off`, `story-context.md` becomes the durable story clarification source.
After `$wf-task-plan-create`, the task plan becomes the main source of truth for implementation.

`repo-context.md` uses a home-relative repository root such as `~/Projects/<repo>` so snapshots do not contain engineer-specific laptop paths.
Repository identity is based on repository name, remote origin, and agent setup presence; local checkout path is diagnostic only.

## How to invoke

Use workflow skills directly:

```text
$wf-story-kick-off <jira-story>
$wf-story-plan
$wf-task-plan-create <story-key>
$wf-task-plan-verify <story-key>
$wf-task-implement <task-id>
$wf-task-verify <task-id>
$wf-task-commit <task-id>
```

When multiple story task plans may exist, task workflows may accept the explicit form:

```text
$wf-task-implement <story-key> <task-id>
$wf-task-verify <story-key> <task-id>
$wf-task-commit <story-key> <task-id>
```

Use the explicit `<story-key> <task-id>` form only when needed to disambiguate.

## Workflow flow

Use this flow for a Jira story:

```text
$wf-story-kick-off <jira-story>
  -> $wf-story-plan
  -> $wf-task-plan-create <story-key>
  -> $wf-task-plan-verify <story-key>
  -> $wf-task-implement <task-id>
  -> $wf-task-verify <task-id>
  -> $wf-task-commit <task-id>
```

## Workflow steps

### 1. Clarify the Jira story

`$wf-story-kick-off <jira-story>`

Use this when starting from a Jira key, Jira link, acceptance criteria, or rough requirement.

This step clarifies:

- story intent
- confirmed scope
- possible out of scope
- ambiguities
- assumptions
- acceptance criteria interpretation
- technical implications
- readiness for planning

When a story key is known, this step writes:

```text
.temp/<story-key>/story-context.md
```

This step does not create implementation tasks or edit code.
This step writes `story-context.md` directly when a story key is known; there is no separate story-context creation workflow.

### 2. Plan isolated implementation tasks

`$wf-story-plan`

Use this after story kick-off.

This step produces:

- proposed implementation tasks
- task dependencies
- expected tests
- recommended implementation order
- risks and open questions

Tasks should be atomic, isolated, and independently reviewable.

Preferred task order:

1. repository / persistence / external integration
2. use case / application logic
3. controller / inbound adapter
4. configuration / wiring, only if required
5. observability / logging / monitoring, only if explicitly relevant

This step plans in chat only. It does not write files.
When `.temp/<story-key>/story-context.md` exists, use it as the primary clarified story context.

### 3. Create the task plan file

`$wf-task-plan-create <story-key>`

Creates or updates:

```text
.temp/<story-key>/<story-key>-task-plan.md
```

If the task plan already exists, AI must ask whether to update the existing plan or rewrite it from the current `$wf-story-plan`.

The task plan contains stable task IDs such as:

```text
task-001
task-002
task-003
```

Each task should be atomic, isolated, and independently reviewable.
Each task starts with `Status: Planned`.

### 4. Verify the task plan

`$wf-task-plan-verify <story-key>`

Use this before implementation.

This checks whether the task plan:

- covers the Jira story
- covers acceptance criteria
- keeps tasks isolated
- has clear dependencies
- avoids scope creep
- is safe to implement

Run this as a fresh-context review, preferably using a fresh AI chat or subagent when available.

If the verdict is `Ready for $wf-task-implement`, AI updates the plan verification section inside the task plan.

### 5. Implement one task

`$wf-task-implement <task-id>`

Implementation uses a two-gate workflow:

1. Gate 1: Test plan and skeleton
2. Gate 2: Implementation

AI must stop after each gate and wait for explicit approval.

Implementation must stay within the selected task only.
As the first workflow action after pre-checks, AI marks the selected task `Status: In progress`.
If the selected task is already `Status: Committed`, AI stops.

### 6. Verify the implementation

`$wf-task-verify <task-id>`

This checks whether the implementation:

- matches the selected task
- changed only relevant files
- avoided adjacent tasks
- ran sufficient verification
- is ready for commit

Run this as a fresh-context review, preferably using a fresh AI chat or subagent when available.

### 7. Commit the task

`$wf-task-commit <task-id>`

This prepares or creates a commit for one verified task.

AI must not create a commit unless explicitly asked.
If the selected task is not `Status: In progress`, AI stops and asks before preparing or creating the commit.
After a successful commit, AI marks the selected task `Status: Committed`.

Before commit, required verification includes:

```text
./gradlew clean build test
snyk test --severity-threshold=high --policy-path=.snyk
```

Commit messages use Conventional Commits with the Jira ticket as scope:

```text
<type>(<Jira-ticket>): <description>
```

Example:

```text
feat(BAU-1234): add document lookup repository
```

## Approval rules

Implementation approval is mandatory.

Do not treat silence as approval.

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
