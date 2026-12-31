A CLI for creating and generating Jehovah's Witnesses meeting workbooks from
the v2 YAML contract.

## Create a workbook

```bash
jwb new --path workbook.yaml
```

`new` writes a regular meeting template. Its `week_of` is the next Monday
(or the current Monday when the clock is already Monday). Replace the sample
names, songs, readings, and assignments.

## Generate outputs

```bash
jwb generate workbook.yaml --format pdf
jwb generate workbook.yaml --format md
jwb generate workbook.yaml --format whatsapp
```

`generate` reads every meeting week in the YAML file. PDF output defaults to
`output.pdf` beside the input file; `--output` controls the destination.
Markdown/WhatsApp output can use `--output` or stdout.

## Generate invitation messages

```bash
jwb messages workbook.yaml
jwb messages workbook.yaml --for "Student Name"
jwb messages workbook.yaml --assignment-id doc-1-assignment-2
jwb messages workbook.yaml --list
jwb messages workbook.yaml --all-assignments
```

Messages derive each meeting week period from `week_of`. Use `--period
"1-7 February"` to override it.

## YAML contract

The YAML root is a list of meeting weeks:

- `regular`
- `circuit_overseer_visit`
- `no_meeting`

Every `week_of` is an ISO date for a Monday.

Ministry formats:

- `demonstration`: student + helper
- `consideration`: presenter
- `discourse`: student

`source_material` is the material being discussed or demonstrated.
`counsel_lesson` is a separately designated student counsel lesson. A null
value means no separate lesson is designated; it does not remove the usual
commendation/counsel after a student assignment.

The schema is at `../../data/workbook_schema.json`. The example is
`../../data/workbook_examples.proposed.v2.yaml`.
