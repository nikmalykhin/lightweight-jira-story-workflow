---
name: wf-story-kick-off
description: Workflow entrypoint to clarify a Jira story, confirm scope, capture assumptions, and save durable story context before planning.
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

Jira key
Jira link
story title and description
acceptance criteria
rough requirement

## Required helpers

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

`.agents/skills/helper-repo-context/SKILL.md`

If a story key is known, save or refresh the repository context snapshot to:

`.temp/<story-key>/repo-context.md`

When the workflow reaches a recommendation and a story key is known, save the clarified story snapshot to:

`.temp/<story-key>/story-context.md`

## Rules

- Do not edit files except optional `.temp/<story-key>/repo-context.md` creation or refresh and `.temp/<story-key>/story-context.md`.
- Do not create a task plan.
- Do not create implementation tasks.
- Do not inspect unrelated repository areas.
- Do not implement code.
- Do not prepare commit messages.
- If required story details are missing, ask only the minimum questions needed before planning.
- If the story implies a repository that conflicts with the detected repository context, stop.

## Output

Use this structure:

- Story intent
- Confirmed scope
- Possible out of scope
- Ambiguities / missing details
- Assumptions
- Acceptance criteria interpretation
- Technical implications
- Questions before planning
- Recommendation

## Story context file

When writing `.temp/<story-key>/story-context.md`, use the same structure as the workflow output and include:

- story key
- story source, such as Jira key, Jira link, or provided story text
- clarification date
- repository context snapshot path, if created
- recommendation

This file is a durable clarification artifact for `$wf-story-plan`, `$wf-task-plan-create`, and `$wf-task-plan-verify`.

## Recommendation

End with one of:

```text
Ready for $wf-story-plan
Proceed to $wf-story-plan with assumptions
Blocked before $wf-story-plan
```

Use:

- `Ready for $wf-story-plan` when the story is clear enough.
- `Proceed to $wf-story-plan` with assumptions when remaining uncertainty can be safely captured as assumptions.
- `Blocked before $wf-story-plan` when planning would likely produce incorrect or unsafe tasks.

## Clarification limit

Clarification must be time-boxed.

Use at most 3 clarification rounds before making a recommendation.

A clarification round means:

1. AI identifies missing or ambiguous story details.
2. AI asks the user targeted questions.
3. The user answers.
4. AI updates the clarification.

After 3 rounds, do not continue asking open-ended questions.

Instead, recommend one of:

```text
Ready for $wf-story-plan
Proceed to $wf-story-plan with assumptions
Blocked before $wf-story-plan
```

## Clarification rules
- Ask only questions that materially affect scope, acceptance criteria, implementation boundaries, or test expectations.
- Prefer grouped questions over one-question-at-a-time clarification.
- Do not ask questions that can be safely recorded as assumptions.
- Do not ask implementation-detail questions unless they affect story scope.
- If uncertainty remains after 3 rounds, record it as an assumption, risk, or open question.
