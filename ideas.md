# CLI ideas

## Main workflows

### Generate the complete workbook

```bash
jwb generate workbook.yaml --format pdf
jwb generate workbook.yaml --format md
jwb generate workbook.yaml --format whatsapp
```

- Read every meeting week in the YAML file.
- Preserve YAML document order.
- No range argument.
- PDF contains all weeks.
- MD/WhatsApp contains all weeks.
- `--output` controls the destination.

### Generate assignment invite messages

```bash
jwb messages workbook.yaml
jwb messages workbook.yaml --for "Student Name"
jwb messages workbook.yaml --assignment-id doc-1-assignment-2
jwb messages workbook.yaml --list
jwb messages workbook.yaml --all-assignments
```

- Default: student assignments only.
- Default period: derive each meeting week's period from `week_of`.
- `--period`: override the period text.
- `--for`: exact assignee name.
- `--assignment-id`: generate one exact assignment.
- `--list`: list available assignment IDs.
- `--all-assignments`: include presenters and other non-student assignments.
- `--format`: `whatsapp`, `md`, or `text`.
- `--output`: combined output file.
- No range argument.

## Better assignment identity

The current schema uses display names only. Optional stable IDs would make exact filtering reliable:

```yaml
assigned_to:
  student:
    id: student-123
    name: "Student Name"
```

Then:

```bash
jwb messages workbook.yaml --for-id student-123
jwb messages workbook.yaml --assignment-id ministry-2027-02-01-01
```

Duplicate display names should produce a warning or require an ID.

## Assignment message context

Messages should include:

- meeting week
- meeting type
- period
- workbook URL
- assignment title/duration
- assigned name(s)
- instructions
- counsel lesson
- source material
- mentioned video
- auxiliary room
- confirmation request

## Useful additional commands

### Validate

```bash
jwb validate workbook.yaml
```

- Validate schema and Dart parsing.
- Report document number and field path.
- Exit non-zero on errors.

### Inspect

```bash
jwb inspect workbook.yaml
jwb inspect workbook.yaml --json
```

- List meeting weeks.
- Meeting type/date.
- Assignment count.
- Student assignment count.
- Missing closing prayer.
- Workbook URL.

### List

```bash
jwb list workbook.yaml --assignments
jwb list workbook.yaml --student-assignments
jwb list workbook.yaml --people
```

### New templates

```bash
jwb new workbook.yaml --template regular
jwb new workbook.yaml --template visit
jwb new workbook.yaml --template no-meeting
```

### Split messages by person

```bash
jwb messages workbook.yaml --split-by-person --output-dir ./messages
```

- One file per assignee.
- Multiple assignments across YAML weeks grouped for that person.
- Safe filenames.

### Diff

```bash
jwb diff old.yaml new.yaml
```

- Compare meeting weeks.
- Assignment/person changes.
- Workbook URL changes.

## Recommended defaults

- Generate all YAML weeks.
- Preserve YAML order.
- Messages default to student assignments.
- Messages derive each meeting week period automatically.
- `--period` overrides period text.
- `--all-assignments` includes presenters and other non-student assignments.
- `--for` filters by exact name.
- `--assignment-id` selects one exact assignment.
- `--list` discovers assignment IDs.
