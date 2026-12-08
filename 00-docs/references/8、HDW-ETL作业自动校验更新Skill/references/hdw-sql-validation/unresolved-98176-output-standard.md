# Hardcoded 98176 Flag Output Standard

## Core Meaning

For HDW tag flags in this project:

- `98175` means the tag has data / the tag condition is hit.
- `98176` means the current judgement logic cannot get data for the tag.

Therefore, a flag written directly as `'98176' as xxx_flag` is not real business logic. It must be treated as an unresolved logic gap unless there is a clearly documented rule proving that the tag should always be unavailable for the current scope.

## Required Output After Validation Or Repair

After any HDW SQL validation or repair task, the final response must include a section for hardcoded unresolved flags when any exist.

Use this format:

| Script | Flag Field | Required Missing KB / Source |
|---|---|---|
| `<script>.sql` | `<FLAG_NAME>` | `<source metadata or business KB needed to generate real logic>` |

Also state:

- `98175 = has data / hit`
- `98176 = current logic cannot get data`
- `CASE WHEN ... THEN '98175' ELSE '98176' END` is not considered hardcoded if it uses real source fields.
- Direct constants such as `'98176' as xxx_flag` must be listed as unresolved.

## Current Known Unresolved Categories

- Obstetric parity / nullipara logic:
  Needs obstetric records, pregnancy history, parity, delivery registry, or structured nullipara judgement fields.

- Add-on surgery logic:
  Needs operation schedule change records, temporary add-on surgery flags, or scheduling source fields.

- Clinical pathway logic:
  Needs clinical pathway enrollment, exit, and variance records.

- Planned reoperation logic:
  Needs planned reoperation application, order, or operation schedule source fields.

- Intraoperative device adverse event logic:
  Needs intraoperative device event, equipment fault, robot/device abnormal event records.

- Airway surgery / airway conversion logic:
  Needs airway operation records, airway-related procedure dictionaries, intubation method conversion, or difficult-airway handling records.

- Organ transplant and donor logic:
  Needs transplant registry, transplant procedure dictionaries, donor type, and graft function assessment sources.

## Do Not Do

- Do not report a direct `'98176' as xxx_flag` as fixed business logic.
- Do not invent SQL from a business description when no executable source field exists.
- Do not hide unresolved constant flags inside a generic "validation passed" summary.

