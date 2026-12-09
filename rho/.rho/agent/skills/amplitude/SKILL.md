---
name: "amplitude"
description: "Query Amplitude (Bump, Sugar, server-side events) through the amplitude-eu MCP server: user counts, funnels, retention, saved charts. Use for any aggregate analytics question before reaching for the BigQuery export."
version: 1
created: "2026-12-09"
updated: "2026-12-09"
---

## When to Use

Any question Amplitude's charts can answer: active users, event counts, funnels, retention, a saved chart or dashboard link. It costs nothing, unlike BigQuery.

Use the BigQuery export instead only for joins on raw rows, such as per-`device_id` matching or rebuilding A/B arms from `MOD(user_id, 100)`.

## Projects

Pass `projectId` as a string. Left out, it defaults to Apps + Server + Web - PROD (`100011547`), which holds client, server and web events. The answer's `project:` line says which project ran.

| Project | id |
| ------- | -- |
| Bump - PROD | `100002272` |
| Bump - Dev | `100002316` |
| Sugar - PROD | `100002672` |
| Server Side Events - PROD (events the backend uploads) | `100006051` |
| Apps + Server + Web - PROD | `100011547` |

`get_amplitude_context` lists the rest.

## Procedure

1. Find the exact event and property names with `search_amp_data_taxonomy` unless you already know them. Never guess them.
2. Copy the closest example below into `query_amplitude_data` and change only what the question needs.
3. For a saved chart, dashboard or notebook link, use `get_from_url`. To find one by topic, use `search_amp_entities`.

Do not read the full `query_amplitude_data` schema first. It is about 1,000 lines, and the examples below cover most questions.

## Examples

Every call is `amplitude-eu/query_amplitude_data` with a short `rationale` and one `chart`, plus `projectId` when the question is about one app. All three were checked against Bump PROD and Apps + Server + Web - PROD.

Daily active users:

```json
{"kind": "segmentation", "name": "DAU",
 "events": [{"event": "_active"}],
 "measured_as": {"as": "unique_users"},
 "date_range": {"relative": "Last 7 Days"}}
```

Funnel, with a filter on one step and a breakdown:

```json
{"kind": "funnel", "name": "New signup to true user, by platform",
 "steps": [
   {"event": "Account Verified", "where": [{"property": "is_returning", "op": "is", "values": ["false"]}]},
   {"event": "Status True User Reached"}],
 "conversion_window": {"value": 1, "unit": "day"},
 "group_by": [{"property": "platform", "scope": "user"}],
 "date_range": {"relative": "Last 4 Weeks"}}
```

Retention of new users:

```json
{"kind": "retention", "name": "New user retention, weekly",
 "start_event": {"event": "_new"},
 "return_events": [{"event": "_active"}],
 "interval": "week", "retention_method": "nday",
 "date_range": {"relative": "Last 8 Weeks"}}
```

## Pitfalls

- rho repairs `type` written for `kind`, bare event names, and `measured_as` in another kind's shape. Other shape errors still come back from Amplitude.
- `_active` means any active event and `_new` means new users.
- rho turns each answer into one table: a row per line, cells split by ` | `. A segmentation answer has a row per date, a column per series, then an `overall` row (and `average` for `pct_dau`). Fractions are cut to four decimals.
- Funnels return one row per day per group. Pass `"timeSeriesLimit": 0` beside `chart` to get only the totals.
- For unique users over a range, read the `overall` row. Summing the date rows counts a user once per day. For `pct_dau`, read `average`, not `overall`.
- `where` operators: `is`, `is not`, `contains`, `greater`, `less`, `has prefix`, `glob match`. For "has a value" use `is not` with `["(none)"]`.
- Amplitude counts per user, and BigQuery reports like the true-user rate count per device, so their figures differ a little. Say which one you used.
- A compile error names the field to fix. Fix that field only and retry.
