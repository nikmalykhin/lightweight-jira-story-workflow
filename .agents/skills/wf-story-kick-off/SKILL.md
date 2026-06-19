---
name: wf-story-kick-off
description: Workflow entrypoint to clarify a Jira story, select affected target repositories, confirm scope, capture assumptions, and save durable story context before planning.
---

# Workflow: Story Kick Off

Use this workflow skill when the user invokes `$wf-story-kick-off` with a Jira story, Jira link, acceptance criteria, or rough requirement and wants clarification before planning.

## Purpose

Clarify the story before implementation planning.

This workflow decides whether the story is ready for `$wf-story-plan`.

## Input

Expected input:

```text
$wf-story-kick-off <jira-story>
```

The `<jira-story>` may be:

- Jira key
- Jira link
- story title and description
- acceptance criteria
- rough requirement

## Required Helpers

Use story framing references when relevant:

```text
.agents/skills/helper-story-context/SKILL.md
```

Use this especially when the Jira story may depend on:

- architecture rules
- testing strategy
- team agreements
- repository-specific implementation conventions

Before repository-dependent analysis, use:

```text
.agents/skills/helper-repo-context/SKILL.md
```

Read target repositories from:

```text
repos.md
```

If a story key is known, save or refresh selected target repository context snapshots to:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

When the workflow reaches a recommendation and a story key is known, save the clarified story snapshot to:

```text
.temp/<story-key>/story-context.md
```

## Repository Selection

Select one or more affected target repositories during kick-off.

If the story clearly names the affected repository or repositories, confirm the selection against `repos.md`.

If the affected repositories are unclear, ask the minimum targeted question needed to choose from `repos.md`.

For each selected repository:

1. confirm repository identity
2. confirm default branch readiness when a clean planning baseline is needed
3. confirm remote origin
4. optionally ask before running baseline tests

Do not require target repositories to contain `.agents/`.

## Rules

- Do not edit files except optional `.temp/<story-key>/<repo-id>/repo-context.md` creation or refresh and `.temp/<story-key>/story-context.md`.
- Do not create a task plan.
- Do not create implementation tasks.
- Do not inspect unrelated target repository areas.
- Do not implement code.
- Do not prepare commit messages.
- Do not write engineer-specific absolute local paths to shared workflow artifacts.
- If required story details are missing, ask only the minimum questions needed before planning.
- If the story implies a target repository that conflicts with selected repository context, stop.

## Output

Use this structure:

- Story intent
- Selected target repositories
- Confirmed scope
- Possible out of scope
- Ambiguities / missing details
- Assumptions
- Acceptance criteria interpretation
- Technical implications
- Questions before planning
- Recommendation

## Story Context File

When writing `.temp/<story-key>/story-context.md`, use the same structure as the workflow output and include:

- story key
- story source, such as Jira key, Jira link, or provided story text
- clarification date
- selected target repositories
- repository context snapshot paths, if created
- recommendation

This file is a durable clarification artifact for `$wf-story-plan`, `$wf-task-plan-create <story-key>`, and `$wf-task-plan-verify`.

## Recommendation

End with one of:

```text
Ready for $wf-story-plan
Proceed to $wf-story-plan with assumptions
Blocked before $wf-story-plan
```

Use:

- `Ready for $wf-story-plan` when the story is clear enough.
- `Proceed to $wf-story-plan with assumptions` when remaining uncertainty can be safely captured as assumptions.
- `Blocked before $wf-story-plan` when planning would likely produce incorrect or unsafe tasks.

## Clarification Limit

Clarification must be time-boxed.

Use at most 3 clarification rounds before making a recommendation.

A clarification round means:

1. Codex identifies missing or ambiguous story details.
2. Codex asks the user targeted questions.
3. The user answers.
4. Codex updates the clarification.

After 3 rounds, do not continue asking open-ended questions.

Instead, recommend one of:

```text
Ready for $wf-story-plan
Proceed to $wf-story-plan with assumptions
Blocked before $wf-story-plan
```

## Clarification Rules

- Ask only questions that materially affect scope, acceptance criteria, target repository selection, implementation boundaries, or test expectations.
- Prefer grouped questions over one-question-at-a-time clarification.
- Do not ask questions that can be safely recorded as assumptions.
- Do not ask implementation-detail questions unless they affect story scope.
- If uncertainty remains after 3 rounds, record it as an assumption, risk, or open question.
