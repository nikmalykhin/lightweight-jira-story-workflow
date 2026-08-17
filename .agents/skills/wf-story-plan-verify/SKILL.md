---
name: wf-story-plan-verify
description: Workflow entrypoint to verify a story task plan for coverage, single-repository task isolation, dependencies, and safe implementation readiness.
---

# Workflow: Story Plan Verify

Use this workflow skill after `$wf-story-plan` writes `.temp/<story-key>/story-plan.md` to verify that the story task plan covers the Jira story safely.

## Purpose

Verify the story-level task plan before any implementation starts.

This workflow checks whether the task plan is complete, isolated, scoped, assigned to target repositories, matches the durable Jira story context, matches the recorded technical planning evidence, and is safe to implement through `$wf-task-implement <story-key> <task-id>`.

It also checks whether each planned task contains enough artifact-backed context for a later fresh-context or subagent `$wf-task-verify <story-key> <task-id>` review.

The Jira story source is the primary business baseline for this verification.
`kick-off-context.md` is an artifact to verify, not the final authority when it can be checked against Jira.

## Input

Expected input:

```text
$wf-story-plan-verify <story-key>
```

Use the task plan at:

```text
.temp/<story-key>/story-plan.md
```

Use repository context snapshots at:

```text
.temp/<story-key>/<repo-id>/repo-context.md
```

## Required Helpers

Use:

```text
.agents/skills/helper-repo-context/SKILL.md
.agents/skills/helper-story-planning-context/SKILL.md
.agents/skills/helper-story-task-plan/SKILL.md
.agents/skills/wf-task-verify/SKILL.md
```

Require `.temp/<story-key>/kick-off-context.md`.
If it is missing, stop and report that the user must return to `$wf-story-kick-off <jira-story>` and confirm moving to `$wf-story-plan`.

## No Clarification Loop

This workflow is a verifier, not a clarification workflow.

Do not ask the user follow-up questions to fill task-plan gaps.
Do not start a clarification round.
Do not apply the `$wf-story-kick-off` three-round clarification pattern here.

Use only the Jira story source, allowed artifacts, and source files listed for this workflow.

If a required artifact is missing, stop and report the exact missing artifact and the prior workflow needed to recreate it.

If an artifact exists but is incomplete, ambiguous, or too weak to verify safely, continue verification as far as possible and return one of:

```text
Needs minor task plan edits
Needs major task plan edits
Not safe for implementation
```

In that case, list the missing or weak context and the recommended task plan edits or prior workflow step.
Do not ask whether the user wants to provide the missing context during verification.

## Jira Story Source Check

As the first verification step after loading required local artifacts, resolve the story source from `.temp/<story-key>/kick-off-context.md`.

If the story source contains a Jira key or Jira link, read the Jira story in the fresh verification context before judging story coverage.
Use the freshly read Jira story as the primary business source for:

1. story summary
2. business expectations
3. confirmed scope
4. acceptance criteria
5. explicitly out-of-scope work
6. known assumptions, risks, or open questions captured on the Jira story

If the Jira story cannot be read, do not silently fall back to previous chat context.
Continue verification only as far as the artifacts allow, record the Jira read failure under `Missing or weak context`, and return a non-ready verdict unless the original story source in `kick-off-context.md` is non-Jira provided story text.

If the original story source is non-Jira provided story text, use that captured source text as the primary business baseline and record that limitation in the verification output.

Do not update `kick-off-context.md` during verification, even if it does not match Jira.
Report the mismatch as a verification finding and recommend returning to `$wf-story-kick-off <jira-story>` to refresh the handoff context.

## Fresh-Context Review

Run this verification as a fresh-context review.

Preferred options:

1. explicitly ask Codex to spawn a verification subagent when available, or
2. use a fresh Codex chat

The reviewer must use only:

- the Jira story read in fresh context when `.temp/<story-key>/kick-off-context.md` contains a Jira key or Jira link
- the non-Jira provided story text captured in `.temp/<story-key>/kick-off-context.md` when no Jira source exists
- `.temp/<story-key>/kick-off-context.md`
- `.temp/<story-key>/story-plan.md`
- `.temp/<story-key>/<repo-id>/repo-context.md`
- `repos.md`
- `AGENTS.md`
- relevant workflow and helper skill files

The reviewer must ignore target repository `AGENTS.md` files.

Do not rely on previous chat context.

If a subagent is available but not used, state why. If no subagent is available, record `fresh chat` or equivalent reviewer context in the verification output.

## Story Match

Verify both `.temp/<story-key>/kick-off-context.md` and `.temp/<story-key>/story-plan.md` against the primary business baseline from the Jira story source check.

Check:

1. story key and story source match the freshly read Jira story, or the captured non-Jira story source when no Jira source exists
2. `kick-off-context.md` does not omit or distort material Jira story summary, business expectations, confirmed scope, or acceptance criteria
3. the task plan story summary does not contradict the primary business baseline
4. business expectations, confirmed scope, and acceptance criteria from the primary business baseline are covered by tasks, assumptions, risks, or explicit out-of-scope notes
5. every selected target repository from kick-off is either represented by at least one task or explicitly explained as no implementation needed
6. every task repository is selected in kick-off and has a matching repo context snapshot
7. no task adds scope that exists only in previous chat context, stale kick-off notes, raw inference, or unsupported repository inspection
8. open questions or assumptions from Jira and kick-off remain visible in the task plan when they affect implementation or testing

If material Jira story context is missing or wrong in `kick-off-context.md`, record it under `Missing or weak context`, set a non-ready verdict, and recommend returning to `$wf-story-kick-off` to update the handoff context.
Do not fill the gap from memory.

## Recorded Planning Evidence And References Match

Verify the task plan records enough technical planning evidence from `.agents/skills/helper-story-planning-context/SKILL.md`.
There is no separate planning context artifact.

Check:

1. the task plan source context points to `.temp/<story-key>/kick-off-context.md`
2. the task plan source context lists every selected repository and its `.temp/<story-key>/<repo-id>/repo-context.md`
3. task boundaries, likely impacted areas, dependencies, and expected tests are supported by the targeted repository findings or explicitly recorded assumptions
4. targeted repository findings are limited to repositories selected in kick-off
5. the plan does not depend on whole-repository scanning or unrelated repository areas
6. architecture, testing, and team-agreement references used during planning are named in the task plan source context, `Planning references considered` section, or verification notes
7. Internal Team Agreements are applied only to repo-relevant sections:
   - `System: ALL` for any selected `REPO_*` repository
   - `System: ONE` for REPO_ONE_PATH repository
8. reference material is used to validate task slicing, testing expectations, and architectural placement, not to broaden story scope

If the task plan cites a reference or relies on a repo-specific agreement that is not available to the reviewer, record it as missing or weak context unless the relevant rule is already captured in the task plan.

## Downstream Task Verification Readiness

For each implementation task, verify that a later `$wf-task-verify <story-key> <task-id>` can run in a fresh context or verification subagent using only the allowed artifacts from `.agents/skills/wf-task-verify/SKILL.md`.

Check each task has:

1. stable task ID
2. exactly one `Repository: <repo-id>`
3. matching `.temp/<story-key>/<repo-id>/repo-context.md`
4. selected task scope clear enough to compare against changed files
5. likely impacted areas clear enough to focus diff inspection
6. expected tests or a documented reason tests are not expected
7. dependencies and adjacent-task boundaries clear enough to detect scope creep
8. out-of-scope notes clear enough to detect changes from another task or repository

If any task lacks enough context for `$wf-task-verify` to run without previous chat memory, the verdict cannot be `Ready for $wf-task-implement`.

## Rules

- Do not edit the task plan unless verification passes or the user explicitly asks.
- If the verdict is `Ready for $wf-task-implement`, update only the plan verification section in `.temp/<story-key>/story-plan.md`.
- If the verdict is not `Ready for $wf-task-implement`, do not edit the task plan unless the user explicitly asks.
- Do not edit target repository production files.
- Do not edit target repository test files.
- Do not implement code.
- Do not prepare commit messages.
- Do not inspect unrelated target repository areas.
- Do not ask follow-up questions during verification; missing or ambiguous context becomes a verification finding.
- If the task plan file is missing, stop and report that the user must run `$wf-story-plan <story-key>` and explicitly confirm writing the task plan.

## Verification Checks

Check:

1. freshly read Jira story source, or captured non-Jira story source when no Jira source exists
2. kick-off context match against that primary business source
3. story coverage
4. acceptance criteria coverage
5. task isolation
6. every task has exactly one `Repository: <repo-id>`
7. no task spans multiple repositories
8. all task repo IDs have context under `.temp/<story-key>/`
9. every task has one technical concern / layer
10. no task bundles persistence, use case, controller, configuration, and observability concerns without explicit isolation justification
11. task dependencies, including cross-repository dependencies
12. implementation order
13. scope boundaries
14. expected tests
15. risks / open questions
16. whether any task is too broad
17. whether any task depends on hidden chat context
18. whether the task plan matches the primary business source and the verified kick-off context
19. whether the task plan records enough technical planning evidence, including relevant references and repo-specific reference sections
20. whether each task is ready for later fresh-context or subagent `$wf-task-verify <story-key> <task-id>`

## Successful Verification Persistence

When the verdict is `Ready for $wf-task-implement`, update the task plan's `## Plan verification` section with:

- verification status: Verified
- verdict: Ready for $wf-task-implement
- verification date
- reviewer context, such as fresh chat or subagent if used
- concise verification notes

Do not change implementation tasks during this metadata update.

Do not change task scope, task IDs, implementation order, repository assignment, or task statuses during verification persistence.

## Output

Use this structure:

1. Verdict
2. Jira story source check
3. Kick-off context match
4. Story coverage
5. Acceptance criteria coverage
6. Recorded planning evidence and references match
7. Repository assignment check
8. Task isolation
9. Downstream task verification readiness
10. Dependency and order check
11. Scope risks
12. Missing or weak context
13. Recommended task plan edits
14. Recommendation

## Verdict

Use one of:

```text
Ready for $wf-task-implement
Needs minor task plan edits
Needs major task plan edits
Not safe for implementation
```

## Recommendation

If ready, end with:

```text
Next: $wf-task-implement <story-key> <task-id>
```

Recommend the first task ID from the implementation order.
