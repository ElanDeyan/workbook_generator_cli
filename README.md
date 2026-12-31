A CLI for creating and generating Jehovah's Witnesses meeting workbooks.

## Quick start

```bash
jwb new --path workbook.yaml
jwb generate workbook.yaml --format pdf --output workbook.pdf
jwb generate workbook.yaml --format md --output workbook.md
jwb messages workbook.yaml --all-assignments --format text
```

## V2 YAML contract

The YAML root is a list of weeks. Supported meeting types:

- `regular`
- `circuit_overseer_visit`
- `no_meeting`

`week_of` must be the Monday of the meeting week.

Ministry formats:

- `demonstration`: student + helper
- `consideration`: presenter
- `discourse`: student

`source_material` is the material discussed or demonstrated.
`counsel_lesson` is a separately designated student counsel lesson. `null`
means no separate lesson is designated; usual feedback after a student
assignment still applies.

See `data/workbook_schema.json` and
`data/workbook_examples.proposed.v2.yaml`.
