# Repository Engineering Instructions

## Scope and Precedence

These instructions define the repository's baseline engineering standards. Follow applicable nested `AGENTS.md` files and path-specific instructions; more specific guidance may refine these rules but must not override higher-priority user or system instructions.

## 1. Task and AI Efficiency

Optimize for the lowest total execution and AI cost that still achieves a correct, secure, maintainable result.

- Identify the affected package or component first. If the relevant file or symbol is known, read it directly; otherwise use targeted searches before broader inspection.
- Inspect only the instructions, implementation, callers, dependencies, configuration, and tests needed to make a reliable decision. Stop exploring when sufficient evidence exists.
- Reuse information already established in the current context. Do not reread unchanged files or repeat searches and commands unless verification or new evidence justifies it.
- Prefer the simplest reliable tool and concise output. Load skills, external documentation, or MCP tools only when they materially improve the result.
- Prefer read-only operations during investigation. Check project documentation and CI configuration to discover the actual build, test, formatting, and validation commands.
- Delegate only independent work when parallelism, context isolation, or specialist expertise is worth the additional model requests. Keep delegated scope narrow and request concise, evidence-based findings. Do not delegate or invoke tools merely because they are available.
- Do not assume the agent can select or change the model. Avoid unnecessary model round-trips, tool calls, polling, and retries.
- After a failed command or tool call, inspect the error and revise the hypothesis before trying again. Never repeat an unchanged failed operation without a reason.
- Keep command output bounded. Prefer native command monitoring (for example, `gh run watch` when available) over repeated status checks; avoid unbounded polling and unnecessary waits.
- Communicate proportionally: lead with the result, report material decisions and validation, and avoid routine tool narration or repeated plans.

## 2. Engineering and Implementation

- Understand the requested behavior and relevant existing implementation before changing code.
- Follow established architecture, conventions, technology choices, and package boundaries.
- Check for existing project functionality, SDK capabilities, or dependencies before adding code or abstractions.
- Make the smallest complete change that satisfies the requirements while preserving correctness, error handling, security, accessibility, and compatibility.
- Prefer cohesive responsibilities, explicit dependencies, clear interfaces, and localized changes. Introduce abstractions only when they provide meaningful reuse, isolation, domain clarity, or testability.
- Avoid unrelated refactoring, speculative features, unnecessary migrations, duplicated business rules, and complexity added only to satisfy a pattern or principle.
- Preserve existing behavior and backward compatibility unless a change is required. Base decisions on repository evidence; state material assumptions and ask only when missing information blocks responsible work.

## 3. Safe Change Management

Before editing:

- Inspect the working tree and relevant Git diff (for example, `git status --short` and targeted `git diff`).
- Preserve all existing user changes, including uncommitted work.
- Identify generated files and their source of truth.

Never:

- Discard or overwrite unrelated user changes.
- Execute destructive Git operations without explicit authorization.
- Commit, push, publish, deploy, release, or modify remote systems unless requested.
- Change security settings, permissions, signing, credentials, or production configuration unnecessarily.

Keep changes focused and inspect the final diff for unintended modifications.

## 4. Testing and Validation

- Match validation effort to the change's scope, risk, affected components, and project requirements. Do not skip necessary validation merely to save time or tokens.
- Add or update regression tests for changed behavior. Test observable outcomes, important boundaries, failure scenarios, and relevant compatibility behavior.
- Use unit, integration, widget, or end-to-end tests where appropriate. Keep tests deterministic and avoid unnecessary external services.
- Use property-based testing when behavior can be expressed as general invariants over a meaningful input space. Define useful properties and generators; use shrinking or equivalent failure minimization when supported. Prefer the project's existing framework and avoid adding a dependency for an isolated, low-value case.
- Use mutation testing selectively when test adequacy is uncertain or logic is high-risk (for example, financial calculations, authorization, parsing, or state transitions). Start with the changed module or critical logic rather than a repository-wide run. Review surviving mutants and distinguish meaningful survivors from equivalent or unreachable mutations; do not treat mutation score as a complete measure of test quality.
- Run the narrowest relevant tests and checks first, using commands established by the repository. For Dart packages using `package:test`, prefer targeted `dart test` paths or `--name` filters; for Flutter projects, prefer targeted `flutter test` paths or `--plain-name` filters.
- Expand validation when the impact, risk, or CI requirements justify it. Avoid repeatedly running unchanged failing commands or unrelated suites.
- Never claim a test, build, analysis, or manual verification passed unless it actually did. Report checks not run and the reason.

## 5. Dependencies and Generated Code

- Prefer existing SDK capabilities and dependencies. Add dependencies only when their benefits justify runtime, maintenance, licensing, compatibility, and security costs.
- Verify compatibility with the project's pinned toolchain and supported platforms. Avoid unrelated dependency upgrades.
- Never edit lockfiles manually. Regenerate generated code using the repository's established tooling; do not hand-edit generated files unless the project workflow explicitly requires it.

## 6. Security, Privacy, and Reliability

- Treat user input, network responses, files, deep links, and external data as untrusted; validate them at appropriate boundaries.
- Never expose credentials, access tokens, private keys, passwords, or sensitive user data in source code, logs, tests, documentation, or external requests.
- Do not unnecessarily inspect or disclose secrets from environment files, credential stores, or signing configurations.
- Apply appropriate authentication, authorization, secure storage, and transport protections.
- Handle timeouts, retries, duplicate operations, cancellation, concurrency, and partial failures where relevant.
- Never weaken security controls or validation merely to make a check pass. Respect applicable privacy requirements and project policies.

## 7. Documentation and Compatibility

- Update documentation when changes affect public behavior, setup, APIs, configuration, migration, or maintenance.
- Preserve documented contracts and supported platforms. Explain unavoidable breaking changes, migrations, and compatibility implications.
- Avoid duplicating information that already has a reliable source of truth.

## 8. Completion Report

Finish with a concise summary containing:

1. What changed and why.
2. Validation performed and actual results.
3. Important checks not performed and why.
4. Material risks, assumptions, or follow-up work.

Avoid lengthy tool narration and unnecessary file-by-file descriptions.

## Repository-Specific Guidance

Keep verified project-specific information here, such as architectural decisions, package boundaries, supported platforms, pinned toolchains, and canonical validation commands. Do not duplicate information maintained in README files, CI workflows, or more specific instruction files. Update this section when the project changes.
