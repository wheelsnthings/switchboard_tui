# Priority Schema

`02_priorities/priorities.json` is an array of objects.

Required fields:

```json
{
  "id": "prio-YYYYMMDD-001",
  "title": "Short action-oriented task title",
  "status": "open",
  "priority": "normal",
  "owner": "",
  "due": "",
  "sourceMeeting": "",
  "sourceFiles": [],
  "notes": "",
  "created": "YYYY-MM-DD",
  "updated": "YYYY-MM-DD"
}
```

Allowed `status` values:

- `open`
- `ready_to_delegate`
- `delegated`
- `blocked`
- `done`
- `dropped`

Allowed `priority` values:

- `urgent`
- `high`
- `normal`
- `low`

Use empty strings when the owner or due date is unknown. Do not guess.
