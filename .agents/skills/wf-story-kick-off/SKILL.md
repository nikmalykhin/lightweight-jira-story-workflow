---
name: wf-story-kick-off
description: Workflow entrypoint to clarify a Jira story, select affected target repositories, confirm scope, capture assumptions, and write durable kick-off context only before handing off to story planning.
---

# Workflow: Story Kick Off

Use this workflow skill when the user invokes `$wf-story-kick-off` with a Jira story, Jira link, acceptance criteria, or rough requirement and wants clarification before planning.

## Purpose

Clarify the story before implementation planning.

This workflow decides whether the story is ready for `$wf-story-plan`.

Before any story clarification or repository analysis, this workflow must run a session preflight check:

1. check the active Codex model
2. check the active reasoning setting

If the active model is a mini-tier or similarly reduced model, such as a model name containing `mini`, `nano`, or equivalent low-tier naming, stop immediately and ask the user to switch to a non-mini GPT-5.x model suitable for planning quality, such as `GPT-5.4` or similar.

If the active reasoning setting is `light`, `low`, `none`, or any setting below `medium`, stop immediately and ask the user to switch to `medium` reasoning before rerunning `$wf-story-kick-off`.

If the active model or reasoning setting cannot be confirmed from the current Codex session, stop and ask the user to confirm or correct them before continuing.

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

Use business intake and kick-off context guidance:

```text
.agents/skills/helper-kick-off-context/SKILL.md
```

Use this especially when the Jira story, Jira link, Confluence source, acceptance criteria, or user-provided notes must be clarified into durable business expectations for planning.

Before repository-dependent analysis, use:

```text
.agents/skills/helper-repo-context/SKILL.md
```

When repository context is blocked only by default branch freshness and the working tree is clean, use this helper only after explicit user approval:

```text
.agents/skills/helper-repo-sync-main-branch/SKILL.md
```

Read target repositories from:

```text
repos.md
```

If the Jira story, linked context, or user clarification names a repository that is not present in `repos.md`, stop immediately and ask the user to add or correct the repository entry before rerunning `$wf-story-kick-off`.

If a selected repository is present in `repos.md` but its `Local checkout env` binding is missing from `.env`, empty, or points to a missing checkout path, stop immediately and ask the user to fix `.env` before rerunning `$wf-story-kick-off`.

If a story key is known, save or refresh selected target repository context snapshots to:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

Do not write the kick-off context artifact during initial clarification.

When the user explicitly confirms moving to `$wf-story-plan` after a `Ready for $wf-story-plan` or `Proceed to $wf-story-plan with assumptions` recommendation, write or update the durable kick-off context artifact as the final handoff action:

```text
.temp/<story-key>/kick-off-context.md
```

## Repository Selection

Select one or more affected target repositories during kick-off.

If the story clearly names the affected repository or repositories, confirm the selection against `repos.md`.

If the affected repositories are unclear, ask the minimum targeted question needed to choose from `repos.md`.

For each selected repository:

1. confirm repository identity
2. confirm default branch readiness
3. confirm remote origin
4. confirm the local default branch is exactly up to date with `origin/<default-branch>`
5. confirm the working tree is clean
6. optionally ask before running baseline tests

Kick-off always needs a clean planning baseline.
Use helper-repo-context to check each selected repository.
If helper-repo-context returns `Target repository context confirmed`, continue.
If helper-repo-context returns `Target repository not ready` only because the selected repository is not on the default branch or is behind `origin/<default-branch>`, and the working tree is clean, ask for explicit approval to run helper-repo-sync-main-branch.
If helper-repo-sync-main-branch runs, rerun helper-repo-context immediately after it completes.
Continue only if the final helper-repo-context result is `Target repository context confirmed`.
If helper-repo-context stops or returns any other result, stop this workflow immediately.
Do not continue clarification, make a planning recommendation, or write `.temp/<story-key>/kick-off-context.md` from partial repository context.

When repository context blocks kick-off, report:

- selected repository ID
- helper-repo-context result
- branch freshness status
- working tree status
- minimum action needed before rerunning `$wf-story-kick-off`

When the blocking cause is repository registration or local binding, explicitly report:

- whether the repository is missing from `repos.md`
- whether the `Local checkout env` value is missing from `.env`
- whether the configured checkout path is missing on disk

Do not require target repositories to contain `.agents/`.

## Rules

- Do not edit files except optional `.temp/<story-key>/<repo-id>/repo-context.md` creation or refresh and `.temp/<story-key>/kick-off-context.md` handoff creation or update.
- Do not write or update `.temp/<story-key>/kick-off-context.md` until the user explicitly confirms moving to `$wf-story-plan`.
- Do not create a task plan.
- Do not create implementation tasks.
- Do not inspect unrelated target repository areas.
- Do not implement code.
- Do not prepare commit messages.
- Do not write engineer-specific absolute local paths to shared workflow artifacts.
- If required story details are missing, ask only the minimum questions needed before planning.
- If the story implies a target repository that conflicts with selected repository context, stop.
- If selected repository context is incomplete, conflicted, not inside a Git repository, or still not ready after optional approved sync, stop.
- If a repository named by the story is missing from `repos.md`, stop.
- If a selected repository checkout binding is missing or invalid in `.env`, stop.
- If any selected repository branch is not exactly up to date with origin after optional approved sync and final repo-context check, stop.
- If any selected repository working tree is not clean, stop.
- Do not run repository sync without explicit user approval.

## Output

Use this structure:

- Story intent
- Business expectations
- Selected target repositories
- Confirmed scope
- Possible out of scope
- Ambiguities / missing details
- Assumptions
- Acceptance criteria interpretation
- Known constraints / repo-selection notes
- Questions before planning
- Recommendation

## Kick-Off Context Handoff

Write or update `.temp/<story-key>/kick-off-context.md` only when all of these are true:

1. a story key is known
2. selected repository context is confirmed
3. the recommendation is `Ready for $wf-story-plan` or `Proceed to $wf-story-plan with assumptions`
4. the user explicitly confirms moving to `$wf-story-plan`

Do not treat the recommendation itself as approval to write the file.
Do not treat silence as approval.

When writing `.temp/<story-key>/kick-off-context.md`, follow the canonical durable handoff fields in:

```text
.agents/skills/helper-kick-off-context/SKILL.md
```

Include the workflow output, known constraints / repo-selection notes, and relevant user clarification notes from the kick-off conversation.

This file is a durable handoff artifact for `$wf-story-plan` and `$wf-story-plan-verify`.
If a material business requirement exists only in the same-session chat, include it in `.temp/<story-key>/kick-off-context.md` before handoff or treat it as missing context later.
If `$wf-story-kick-off` is run again for the same story and the user confirms moving to `$wf-story-plan`, update this file with the latest kick-off context instead of creating a second artifact.

## Recommendation

Include one of:

```text
Ready for $wf-story-plan
Proceed to $wf-story-plan with assumptions
Blocked before $wf-story-plan
```

Use:

- `Ready for $wf-story-plan` when the story is clear enough.
- `Proceed to $wf-story-plan with assumptions` when remaining uncertainty can be safely captured as assumptions.
- `Blocked before $wf-story-plan` when planning would likely produce incorrect or unsafe tasks.

After `Ready for $wf-story-plan` or `Proceed to $wf-story-plan with assumptions`, first ask for explicit confirmation to create `.temp/<story-key>/kick-off-context.md` and move to `$wf-story-plan`, then show the recommendation.

Use a direct confirmation prompt such as:

```text
Create .temp/<story-key>/kick-off-context.md and move to $wf-story-plan?
```

Do not end with only the recommendation line.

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
