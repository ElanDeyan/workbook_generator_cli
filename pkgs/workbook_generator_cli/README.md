A sample command-line application providing basic argument parsing with an entrypoint in `bin/`.

## Workflows

Generate every meeting week in a YAML file:

```bash
jwb generate workbook.yaml --format pdf
jwb generate workbook.yaml --format md
jwb generate workbook.yaml --format whatsapp
```

Generate student assignment invite messages:

```bash
jwb messages workbook.yaml
jwb messages workbook.yaml --for "Student Name"
jwb messages workbook.yaml --assignment-id doc-1-assignment-2
jwb messages workbook.yaml --list
jwb messages workbook.yaml --all-assignments
```

Messages derive each meeting week period automatically from `week_of`. Use
`--period "1-7 February"` to override it.
