# Agent Workflow

Central Codex control center for lightweight Jira story work across multiple target repositories.

Run Codex from this repository.
Do not copy `.agents/skills` into target repositories.

## Start

1. Copy `.env.example` to local `.env`.
2. Adjust the target repository checkout paths in `.env`.
3. Check available target repositories in `repos.md`.
4. Start a story with:

```text
$wf-story-kick-off <jira-story>
```

## Flow

Planning context:

```text
$wf-story-kick-off <jira-story>
  -> $wf-story-plan
  -> $wf-task-plan-create <story-key>
  -> $wf-task-plan-verify <story-key>
```

Fresh implementation context for each task:

```text
$wf-task-implement <story-key> <task-id>
  -> $wf-task-verify <task-id>
  -> $wf-task-commit <task-id>
```

Use the explicit form when verify or commit runs in a fresh context, or when the story key is ambiguous:

```text
$wf-task-verify <story-key> <task-id>
$wf-task-commit <story-key> <task-id>
```

## Files

| Path | Purpose |
| --- | --- |
| `AGENTS.md` | Workflow orchestration and global rules |
| `repos.md` | Shared target repository list and canonical repo identity |
| `.env.example` | Template for developer-local checkout paths |
| `.env` | Local checkout paths, ignored by git |
| `.agents/skills/wf-*` | User-invoked workflow steps |
| `.agents/skills/helper-*` | Reusable workflow helpers |
| `.temp/<story-key>/` | Generated story artifacts |

Generated story artifacts:

```text
.temp/<story-key>/
  story-context.md
  <story-key>-task-plan.md
  <repo-id>/
    repo-context.md
```

## Rules

- `$wf-story-kick-off` creates `story-context.md`.
- `$wf-story-plan` uses existing kick-off context and writes nothing.
- `$wf-task-plan-create <story-key>` creates or updates the task plan.
- `$wf-task-implement <story-key> <task-id>` implements exactly one task.
- Start `$wf-task-implement` in a fresh Codex context for cleaner task focus.
- Every implementation task must declare exactly one `Repository: <repo-id>`.
- Multi-repo stories must be split into separate per-repo tasks.
- Keep raw local absolute paths out of shared artifacts.
- Target repository `AGENTS.md` files are ignored for now.
- Implementation has two approval gates; Codex must stop and wait at each gate.
- Target repository commits must not include central `.temp` updates.

For detailed behavior, read `AGENTS.md` and the relevant skill file before changing the workflow.
