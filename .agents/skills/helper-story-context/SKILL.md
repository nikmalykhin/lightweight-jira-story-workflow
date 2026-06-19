---
name: helper-story-context
description: Helper skill used by wf-* workflow skills to load Jira story framing references, including architecture, testing, and team agreement documentation.
---

# Helper: Story Context

Use this helper skill during `$wf-story-kick-off`, `$wf-story-plan`, `$wf-task-plan-create <story-key>`, and `$wf-task-plan-verify` when a Jira story needs target repository, architecture, testing, or team-process context.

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

## Usage rules

- Do not copy large documentation sections into the answer.
- Use references only to clarify story scope, assumptions, risks, and planning constraints.
- Apply only sections relevant to the selected target repositories and story.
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

When used during `$wf-task-plan-create <story-key>`, require `.temp/<story-key>/story-context.md` to exist.
If it is missing, stop and ask the user to run `$wf-story-kick-off <jira-story>` first.

When used during `$wf-task-plan-verify`, use existing story context to check task-plan coverage.
Do not broaden the story scope during verification.

## Story context snapshot

When `$wf-story-kick-off` writes `.temp/<story-key>/story-context.md`, keep it concise and include only clarified story context needed by later workflow steps.

The snapshot should include:

1. story key
2. story source
3. story intent
4. selected target repositories
5. confirmed scope
6. possible out of scope
7. ambiguities / missing details
8. assumptions
9. acceptance criteria interpretation
10. technical implications
11. questions before planning
12. recommendation
