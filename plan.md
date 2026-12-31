# Refactor Plan — `refactor/v2.0`

## Objective

Complete the v2.0 refactoring of `workbook_generator_cli` by consolidating the domain model, establishing a single parsing pipeline, strengthening validation, and ensuring that all output generators consume the same canonical `Workbook` model.

The project must support three outputs from the same source data:

1. PDF generation.
2. Plain-text generation.
3. Assignment invitation messages.

**Core architectural principle:**

One YAML source → one parsing and validation pipeline → one canonical `Workbook` domain model → multiple independent output generators.

Do not restart the refactoring or replace working implementations without justification. Preserve the existing work in `refactor/v2.0` and implement the changes in small, reviewable phases.

---

# Phase 0 — Repository assessment and baseline

Before changing anything:

1. Inspect the complete `refactor/v2.0` branch.
2. Read the existing domain model, parser, schema, CLI commands, renderers, and tests.
3. Identify all usages of legacy and new domain classes.
4. Run the existing test suite and record the baseline.
5. Identify compilation errors, failing tests, and behavioral regressions.

Deliverable:
- A concise assessment of the current state.
- A list of files that need changes.
- A proposed sequence of small commits.

Do not start implementing until you understand the dependencies between the old and new models.

# Phase 1 — Consolidate the domain model

**Priority: Critical**

The current implementation contains parallel representations of the same concepts. The goal is to have one canonical representation for each domain concept.

## 1.1 Ministry assignments

Currently, `ApplyYourselfToMinistry` contains both legacy and new representations:

- `MinistryAssignment`
- `SchemaMinistryPart`

Consolidate them into a single canonical representation.

Suggested direction:

```dart
final class ApplyYourselfToMinistry {
  final UnmodifiableListView<MinistryPart> parts;
}
```

The exact naming and structure may be adjusted to match the existing codebase, but there must not be two competing representations of the same assignments.

Remove legacy fields and migration-specific properties after migrating all consumers and tests.

## 1.2 Treasures From God's Word

`TreasuresFromGodsWord` currently has both:

- Legacy `SinglePersonAssignment speech`.
- New nullable `TreasuresSpeech? schemaSpeech`.

Consolidate these into one canonical model.

The model must correctly represent weeks where the speech is absent, without requiring fake or placeholder assignments.

## 1.3 Ministry enums

Review `MinistryAssignmentKind` and the new schema-related string representations.

The current naming and values are inconsistent.

Introduce proper domain enums or equivalent strongly typed representations, ensuring that:

- Domain values are independent of YAML property names.
- Serialization/mapping is explicit.
- All supported ministry assignment types are represented.
- Obsolete enum values are removed once migration is complete.

Avoid using arbitrary strings throughout the domain model.

## 1.4 Ministry participants

Review `SchemaMinistryAssignedTo`.

Its current nullable fields (`presenter`, `student`, `helper`) permit invalid combinations.

Replace this with a type-safe representation that enforces valid participant combinations for each ministry format.

Possible direction:

- Demonstration participants.
- Discourse speaker.
- Consideration presenter.

Use sealed classes or another appropriate Dart type design.

Do not introduce unnecessary abstraction. The objective is to make invalid states difficult or impossible to represent.

## 1.5 Workbook aggregate

Make `Workbook` the canonical aggregate containing the meeting weeks.

It should be responsible for relevant collection-level invariants, such as:

- Week ordering.
- Duplicate week detection.
- Consistent access to the collection.

Do not leave `workbook.dart` as an empty or superficial wrapper.

## 1.6 Domain independence

The domain layer must not contain:

- YAML parsing logic.
- Filesystem operations.
- PDF rendering dependencies.
- Demo `main()` functions.
- Output-format-specific presentation logic.

Move demonstration code and application-specific functionality out of production domain libraries.

**Acceptance criteria:**

- One canonical representation per domain concept.
- No legacy/new parallel fields remain.
- Domain classes compile independently of output formats.
- Existing functionality is preserved.

# Phase 2 — Establish a single parsing pipeline

**Priority: Critical**

Currently, YAML decoding and domain mapping are spread across different parts of the application.

Separate responsibilities clearly.

Suggested structure:

```text
input/
  yaml/
    yaml_decoder.dart
    workbook_mapper.dart
    workbook_parser.dart
```

Responsibilities:

### `YamlDecoder`

Responsible for converting YAML text into plain Dart structures.

It should not construct domain objects.

### `WorkbookMapper`

Responsible for converting decoded structures into the canonical domain model.

It should enforce structural and mapping requirements.

### `WorkbookParser`

The public entry point responsible for orchestrating decoding, mapping, and validation.

Suggested API:

```dart
Result<Workbook, WorkbookParseException> parseWorkbook(
  String source,
);
```

Adapt the API to the project's existing Result/Error handling conventions.

## 2.1 Structured parsing errors

Provide useful errors that identify where the problem occurred.

For example:

```text
weeks[1].ministry[2].counsel_lesson:
Expected a valid lesson number or null.
```

Avoid exposing low-level exceptions directly to CLI users.

## 2.2 Shared parsing across CLI commands

Both `generate` and `messages` must use the same public parsing pipeline.

Do not allow each command to independently decode and map YAML into domain objects.

**Acceptance criteria:**

- One public parsing entry point.
- Consistent validation across CLI commands.
- Structured and actionable parsing errors.
- No duplicated mapping logic.

# Phase 3 — Strengthen domain validation and schema consistency

**Priority: High**

The JSON Schema defines the authoring contract, but the Dart domain model must independently enforce important business invariants.

Neither layer should be treated as a substitute for the other.

## 3.1 Week date validation

The `week_of` property represents the Monday of the meeting week.

Currently, the date can be syntactically valid without actually being a Monday.

Enforce this rule in the Dart domain model or through a dedicated value object.

Examples:

- `2027-02-01` → valid Monday.
- `2027-02-02` → invalid Tuesday.

Use a consistent date representation and avoid duplicating date validation logic.

## 3.2 Week types

Verify the behavior and validation of:

- Regular meeting weeks.
- Circuit overseer visit weeks.
- Weeks without a meeting.

Ensure that each type has the correct required and forbidden fields.

Pay particular attention to circuit overseer visit restrictions and meeting-program differences.

## 3.3 Ministry assignment validation

Ensure that each assignment's format, participants, source material, and counsel lesson are consistent.

Important distinction:

`source_material` and `counsel_lesson` are separate concepts.

A nullable `counsel_lesson` does not mean that no commendation or counsel should be given after a student assignment.

For example, the January 25–31, 2027 meeting includes a ministry assignment based on *Enjoy Life Forever!* lesson 20, introduction and point 1, with instructions to apply material from *Love People—Make Disciples* lesson 11, point 3.

That assignment does not have a separately designated student counsel lesson. However, the usual feedback after the student assignment still applies.

Preserve this distinction in the domain model, schema, and generated messages.

## 3.4 JSON Schema consistency

Review:

- `$defs` and references.
- Required and optional fields.
- Nullable fields.
- Enum values.
- Week-type variants.
- Ministry formats and participant structures.
- Schema metadata and `$id`.

The current `$id` references `workbook_schema.v2.json`, while the actual file is named `workbook_schema.json`.

Make these consistent.

**Acceptance criteria:**

- Important business invariants are enforced at runtime.
- Schema and Dart model agree on the data contract.
- Invalid combinations cannot silently pass validation.

# Phase 4 — Contract and regression testing

**Priority: High**

The current tests cover domain behavior, but we need to verify the complete data contract.

## 4.1 Schema-to-parser contract tests

Use the same YAML fixtures to test both:

1. JSON Schema validation.
2. Dart parsing into `Workbook`.

This ensures that a document accepted by the schema can also be consumed by the application.

Likewise, invalid documents must be rejected with meaningful errors.

If a JSON Schema validation library is not already available, evaluate the available options before adding a dependency.

## 4.2 Required test scenarios

Include at least:

- Regular meeting week.
- Circuit overseer visit week.
- Week without a meeting.
- Each supported ministry assignment format.
- Single-person assignment.
- Two-person demonstration.
- Nullable `counsel_lesson`.
- Missing required fields.
- Invalid enum values.
- Invalid participant combinations.
- Invalid date format.
- Valid date that is not a Monday.
- Duplicate weeks.
- Empty or malformed YAML.

## 4.3 Edge-case regression

Preserve a fixture for the January 25–31, 2027 ministry assignment described in Phase 3.

Verify that:

- Source material is preserved.
- The instructions are preserved.
- No separate counsel lesson is fabricated.
- The assignment is correctly represented in the domain model.
- Generated messages remain accurate.

## 4.4 Test quality

Prefer behavior-oriented tests over implementation-detail tests.

Avoid excessive mocking when a real domain object or fixture can be used.

**Acceptance criteria:**

- Tests exercise the complete parsing pipeline.
- Fixtures represent real supported meeting scenarios.
- Important business rules have positive and negative tests.
- Existing tests continue passing.

# Phase 5 — Consolidate output generators

**Priority: High**

All generators must consume the same canonical `Workbook`.

Expected architecture:

```text
Workbook
   |
   +--> PDF generator
   |
   +--> Plain-text generator
   |
   +--> Assignment message generator
```

No generator should independently parse YAML or reconstruct domain concepts.

## 5.1 Invitation messages

Review `assignments_message_generator.dart` and `messages_runner.dart`.

The current schema-based message generation has wording issues:

- It always uses a greeting intended for multiple recipients.
- It uses plural wording such as `Designados` even for a single assignee.

Use the existing `isSinglePersonAssignment` concept, or an equivalent domain-level representation, consistently.

Verify:

- Single-person assignments.
- Multiple-person assignments.
- Assignee filtering.
- Assignment ID filtering.
- Period overrides.
- Output format selection.
- Correct participant identification.
- Correct source material and counsel lesson presentation.

Messages must not invent responsibilities or instructions that are absent from the source data.

## 5.2 PDF and plain-text generators

Ensure both consume the canonical domain model.

Move presentation-specific formatting out of domain classes.

Preserve existing output behavior unless a change is intentional and tested.

**Acceptance criteria:**

- All three generators use the same `Workbook`.
- No duplicate parsing logic.
- Correct assignment and participant information.
- Output formatting remains consistent with expected behavior.

# Phase 6 — CLI and template improvements

**Priority: Medium**

## 6.1 `new` command

The current template generator hardcodes:

```yaml
week_of: "2027-02-01"
```

Replace this with a dynamically generated date based on an injected clock or another deterministic mechanism.

Prefer a date that makes the template immediately useful while respecting the Monday requirement.

Make it easy for users to understand and complete the generated YAML.

## 6.2 CLI consistency

Review:

- Help messages.
- Error messages.
- Exit codes.
- File paths.
- Output format selection.
- Assignment filtering.
- Command responsibilities.

Keep the CLI layer focused on orchestration.

It should not contain business rules or duplicate domain mapping.

## 6.3 Documentation

Update the README and examples to reflect the actual v2.0 contract.

Include:

- Supported week types.
- YAML structure.
- Ministry assignment formats.
- How `source_material` differs from `counsel_lesson`.
- How to generate each output.
- How to generate invitation messages.
- How to create a new workbook.

# Phase 7 — Final cleanup and quality checks

**Priority: Medium**

Before considering v2.0 complete:

1. Remove obsolete domain classes and migration-specific fields.
2. Remove demo code from production libraries.
3. Remove unused imports and dependencies.
4. Check public API consistency.
5. Verify package boundaries.
6. Run formatter and static analysis.
7. Run the complete test suite.
8. Build and execute the CLI using representative fixtures.
9. Verify PDF, text, and invitation outputs.
10. Review the final diff for unrelated changes.

---

# Recommended implementation order

Do not implement all phases in a single large change.

Use the following sequence:

| Order | Phase | Goal |
|---|---|---|
| 1 | Phase 0 | Establish baseline |
| 2 | Phase 1 | Consolidate domain model |
| 3 | Phase 2 | Unify parsing |
| 4 | Phase 3 | Enforce invariants |
| 5 | Phase 4 | Add contract/regression tests |
| 6 | Phase 5 | Unify output generators |
| 7 | Phase 6 | Improve CLI and templates |
| 8 | Phase 7 | Final cleanup |

Each phase should be independently reviewable and should leave the project in a compiling, testable state.

# Instructions for Copilot

Important constraints, please follow them:

- Do not blindly follow this plan if the existing code reveals a better or safer approach. Explain the trade-off before making a significant architectural deviation.
- Do not introduce abstractions without a clear benefit.
- Prefer Dart language features and standard libraries where appropriate.
- Follow idiomatic Dart practices and the project's existing conventions.
- Preserve backward compatibility where practical, but do not keep obsolete internal models solely for compatibility.
- Avoid unnecessary dependencies.
- Do not silently change the meaning of meeting assignments.
- Do not invent business rules or responsibilities.
- Keep changes small and focused.
- Add or update tests alongside each behavioral change.
- Do not claim tests pass unless you actually ran them.
- Do not proceed to the next phase if the current phase has unresolved compilation errors or failing tests.

At the beginning of each phase:

1. Explain the current implementation and the problems being addressed.
2. List the intended changes.
3. Identify potential breaking changes.
4. Present the implementation plan.

After implementation:

1. Summarize the changes.
2. List the files modified.
3. Report tests and analysis actually executed.
4. Report any remaining limitations or decisions requiring human review.

**Start with Phase 0. Do not implement all phases immediately.**