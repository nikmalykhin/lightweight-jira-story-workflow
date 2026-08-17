---
name: helper-story-planning-context
description: Helper skill used by wf-story-plan and wf-story-plan-verify to plan from kick-off-context.md, selected repo-context.md snapshots, approved architecture/testing/team references, and targeted repository inspection without implementing code.
---

# Helper: Story Planning Context

Use this helper during `$wf-story-plan` and `$wf-story-plan-verify <story-key>` when the workflow needs technical planning evidence after kick-off.

Do not use this as a standalone workflow entrypoint. Human-invoked workflows use the `wf-*` skills.

## Purpose

Convert the durable kick-off handoff into technical planning evidence for the task plan.

This helper supports:

- using `.temp/<story-key>/kick-off-context.md` as the source of business requirements
- using selected repository snapshots from `.temp/<story-key>/<repo-id>/repo-context.md`
- applying architecture, testing, and team-agreement references
- performing targeted source discovery in selected repositories
- shaping task boundaries, dependencies, likely impacted areas, and expected tests

Record this evidence in `.temp/<story-key>/story-plan.md`.
Do not create a separate planning context artifact.

## Required Artifacts

Require:

```text
.temp/<story-key>/kick-off-context.md
.temp/<story-key>/<repo-id>/repo-context.md
```

If `kick-off-context.md` is missing during `$wf-story-plan`, stop and ask the user to return to `$wf-story-kick-off <jira-story>` and explicitly confirm moving to `$wf-story-plan`.

If `kick-off-context.md` is missing during `$wf-story-plan-verify <story-key>`, stop and report the missing artifact and the prior workflow needed to recreate it.

If any selected repository from `kick-off-context.md` lacks a matching `repo-context.md` during `$wf-story-plan`, stop and ask the user to return to `$wf-story-kick-off <jira-story>` so repository context can be confirmed there.

If any selected repository from `kick-off-context.md` lacks a matching `repo-context.md` during `$wf-story-plan-verify <story-key>`, stop and report the missing artifact and the prior workflow needed to recreate it.

Do not create or refresh repository context snapshots during `$wf-story-plan` or `$wf-story-plan-verify`.

## Business Source Rule

Use `kick-off-context.md` as the minimum durable source of business requirements.

Same-session chat context may help interpret the kick-off artifact, but it must not override or replace the artifact.

If a material business requirement is missing from `kick-off-context.md` during `$wf-story-plan`, stop and ask whether to return to `$wf-story-kick-off` to update the handoff context.

If a material business requirement is missing from `kick-off-context.md` during `$wf-story-plan-verify <story-key>`, do not ask follow-up questions. Record it as missing or weak context and return a non-ready verification verdict.

Do not plan from raw Jira text unless it is included in `kick-off-context.md`.

## References

Use these references when relevant:

- Hexagonal Architecture:
  `<link to confluence page>`

- Testing Strategy:
  ``<link to confluence page>`

- Internal Team Agreements:
  ``<link to confluence page>`

For Internal Team Agreements, apply only sections relevant to:

- `System: ALL` for any REPO_* repository
- `System: ONE` for REPO_ONE_PATH repository

When any reference affects task boundaries, expected tests, dependencies, or risks, record the reference name and the relevant repo/system section in the `$wf-story-plan` output and task plan source context or `Planning references considered` section.

If a reference is relevant but unavailable, record that as a risk or missing planning evidence instead of inventing the rule.

## Targeted Repository Inspection

Targeted repository inspection is allowed only for repositories selected in `kick-off-context.md` and backed by `repo-context.md`.

Start from terms explicitly mentioned in `kick-off-context.md`, such as:

- endpoint paths
- API names
- domain entities
- event names
- table names
- config keys
- class or method names
- package names
- file names
- external system names
- acceptance-criteria keywords

Use focused searches such as `rg` for those terms in the selected repositories.

Inspect only matched files and small nearby package context needed to understand task boundaries.

If no useful terms are mentioned, inspect narrow, conventional entry points only after explaining the assumption, such as controller packages, use case packages, repository adapters, API docs, or test names relevant to the story.

Do not scan whole repositories as a first step.

Do not inspect unrelated target repository areas.

Do not edit target repository files.

Do not switch branches, pull, commit, or run formatting during story planning.

## Output Impact

When used during `$wf-story-plan`, reflect relevant planning evidence in:

- task boundaries
- selected repositories
- planning references considered
- repo-specific reference sections considered
- likely impacted areas
- expected tests
- dependencies
- risks / open questions

When used during `$wf-story-plan-verify <story-key>`, use `kick-off-context.md`, the task plan, selected repo snapshots, and recorded planning references to check coverage, isolation, and repo-specific planning evidence. Do not broaden the story scope during verification.

## Rules

- Do not copy large documentation sections into the answer.
- Do not broaden story scope based only on reference documentation or repository inspection.
- Do not implement code.
- Do not create or update `kick-off-context.md`.
- Do not create or update `repo-context.md`.
- Do not create or update `.temp/<story-key>/story-plan.md` except during the explicit task-plan handoff in `$wf-story-plan`.
