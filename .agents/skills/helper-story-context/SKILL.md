---
name: helper-story-context
description: Helper skill used by wf-* workflow skills to load Jira story framing references, including architecture, testing, and team agreement documentation.
---

# Helper: Story Context

Use this helper skill during `$wf-story-kick-off`, `$wf-story-plan`, `$wf-task-plan-create`, and `$wf-task-plan-verify` when a Jira story needs repository, architecture, testing, or team-process context.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Purpose

Use approved reference documentation to frame the Jira story before planning implementation tasks.

This skill helps identify:

- architecture constraints
- testing expectations
- implementation boundaries
- team agreements
- likely risks or open questions

## References

Use these references when relevant:

- Hexagonal Architecture:
  <insert link to hexagonal architecture documentation>

- Testing Strategy:
  <insert link to testing strategy documentation>

- Internal Team Agreements:
  <insert link to internal team agreements documentation>

For Internal Team Agreements, apply only sections relevant to:

- `System: ALL`

## Usage rules

- Do not copy large documentation sections into the answer.
- Use references only to clarify story scope, assumptions, risks, and planning constraints.
- Apply only sections relevant to the current repository and story.
- If the documentation conflicts with the Jira story, call it out as an ambiguity.
- If documentation is unavailable, continue with explicit assumptions.
- Do not broaden the story scope based only on reference documentation.
- Do not create implementation tasks during `$wf-story-kick-off`.

## Output impact

When used during `$wf-story-kick-off`, reflect relevant context in:

- assumptions
- technical implications
- ambiguities / missing details
- questions before planning
- `.temp/<story-key>/story-context.md`, when a story key is known

When used during `$wf-story-plan`, reflect relevant context in:

- task boundaries
- expected tests
- dependencies
- risks / open questions

When used during `$wf-task-plan-create`, use available clarified story context to create `.temp/<story-key>/story-context.md` only when that file is missing.
Do not invent missing clarification during `$wf-task-plan-create`.

When used during `$wf-task-plan-verify`, use existing story context to check task-plan coverage.
Do not broaden the story scope during verification.

## Story context snapshot

When `$wf-story-kick-off` writes `.temp/<story-key>/story-context.md`, keep it concise and include only clarified story context needed by later workflow steps.

The snapshot should include:

1. story key
2. story source
3. story intent
4. confirmed scope
5. possible out of scope
6. ambiguities / missing details
7. assumptions
8. acceptance criteria interpretation
9. technical implications
10. questions before planning
11. recommendation
