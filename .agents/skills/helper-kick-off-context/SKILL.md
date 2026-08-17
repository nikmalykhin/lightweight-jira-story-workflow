---
name: helper-kick-off-context
description: Helper skill used by wf-story-kick-off to read Jira or business story sources, capture business expectations, selected repositories, assumptions, risks, and write the durable kick-off-context.md handoff artifact only after explicit user confirmation.
---

# Helper: Kick-Off Context

Use this helper during `$wf-story-kick-off` when a Jira story, Jira link, Confluence/business note, acceptance criteria, or rough requirement must be clarified before planning.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Purpose

Build the business-facing story context that later workflow steps can trust.

This helper supports:

- reading or summarizing the Jira story source provided to `$wf-story-kick-off`
- reading relevant business Confluence pages or business notes when they are part of the story source
- clarifying business intent and acceptance criteria
- identifying selected target repositories at the story level
- capturing assumptions, risks, open questions, and planning readiness
- writing `.temp/<story-key>/kick-off-context.md` only as the final handoff action after explicit user confirmation

## Source Rules

Use the Jira story, Jira link, Confluence page, user-provided notes, or rough requirement passed to `$wf-story-kick-off` as the business source.

If a Jira or Confluence source is unavailable, continue only from user-provided story text and record that limitation as an assumption or risk.

Do not use technical repository inspection as the source of business requirements.

Do not broaden story scope based only on inferred implementation details.

## Kick-Off Output

During `$wf-story-kick-off`, reflect this helper's context in:

- story intent
- business expectations
- selected target repositories
- confirmed scope
- possible out of scope
- ambiguities / missing details
- assumptions
- acceptance criteria interpretation
- known constraints / repo-selection notes
- risks / open questions
- questions before planning
- recommendation

## Durable Handoff

Write or update `.temp/<story-key>/kick-off-context.md` only when `$wf-story-kick-off` has:

1. a known story key
2. confirmed selected repository context for every selected repository
3. produced `Ready for $wf-story-plan` or `Proceed to $wf-story-plan with assumptions`
4. received explicit user confirmation to move to `$wf-story-plan`

Do not treat the recommendation itself, previous approval, or silence as approval to write the artifact.

When writing `.temp/<story-key>/kick-off-context.md`, use this canonical durable handoff field list:

1. story key
2. story source, such as Jira key, Jira link, Confluence page, or provided story text
3. kick-off date
4. story intent
5. business expectations
6. selected target repositories
7. repository context snapshot paths
8. confirmed scope
9. possible out of scope
10. ambiguities / missing details
11. assumptions
12. acceptance criteria interpretation
13. risks / open questions
14. known constraints / repo-selection notes
15. questions before planning
16. recommendation
17. relevant user clarification notes from the kick-off conversation

If a material business requirement exists only in same-session chat, include it in `kick-off-context.md` before handoff or treat it as missing context for later workflow steps.

## Rules

- Do not create implementation tasks.
- Do not implement code.
- Do not inspect unrelated target repository areas.
- Do not write engineer-specific absolute local paths to shared workflow artifacts.
- Do not create `.temp/<story-key>/story-plan.md`.
- Do not write `.temp/<story-key>/kick-off-context.md` until the user explicitly confirms moving to `$wf-story-plan`.
- If required business context is missing, ask the minimum targeted questions needed before planning.
