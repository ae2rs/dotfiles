---
name: linear
description: Read and write Linear tickets for the amoco workspace with the `linear` CLI. Covers viewing issues, creating issues and sub-issues, and updating or commenting on them, following the Core/Backend (CBE) team conventions. Work-only — applies solely to the wesprint-io/monorepo and wesprint-io/infrastructure repos and their worktrees.
compatibility: Requires the `linear` CLI (v2.x) on PATH and logged in to the `amoco` workspace (`linear auth whoami` prints lucasdc@amo.co).
---

# Linear tickets (amoco workspace)

Linear is work-only. Only the `monorepo` and `infrastructure` profiles declare this
skill.

Use the `linear` CLI from `bash`. Every command below is spelled out, so do not run
`--help`. Read its plain output; do not pipe `-j` into `jq` or Python.

## Requests

When invoked as `/skill:linear <request>`, act on it with the conventions below:

- **Ticket IDs** (e.g. `CBE-3052`): `linear issue view CBE-3052 --no-pager` for each,
  and give a short summary. Read sub-issues when they matter.
- **Create:** draft the title(s) with the naming convention (read the parent first for
  sub-issues), show the plan, and create once the user confirms.
- **Update or comment:** see below, then view the issue again to check it.
- **Nothing asked:** `linear issue mine --no-pager`, summarise, and ask what to do.

Echo back the resulting issue IDs and URLs (`linear issue url <ID>`).

## Conventions

- **Team:** Core/Backend, key `CBE`. Always pass `--team` on a new issue: `CBE` unless
  the user names another team (`APPS`, `IOS`, `SRE`, …).
- **Assignee:** yourself by default, `-a self`. Assign someone else only when the
  user says so.
- **Title naming — pipe-separated hierarchy.** Each level appends ` | <detail>` to its
  parent's title, so a title reads as a breadcrumb. From `CBE-3052`:
  - Epic (parent): `Reengagement SMS V2`
  - Direct sub-issue: `Reengagement SMS V2 | Targeting`
  - Sub-sub-issue: `Reengagement SMS V2 | Design & Implement new SMS heuristics | Add LiveActivity as a Channel`

  For a sub-issue, read the parent and reuse its exact title as the prefix.
  Cross-team children keep the epic prefix but live under their own team (e.g.
  `APPS-3627: Reengagement | Friendship Created Live Activity`).

## Reading

- `linear issue view <ID> --no-pager`: title, state, assignee, labels, parent, children,
  description and comments. Add `--no-comments` when the thread does not matter.
- `linear issue comment list <ID>`: the thread, with each comment's id.
- `linear issue relation list <ID>`: what it blocks, is blocked by, or relates to.
- `linear issue mine --no-pager`: your unstarted issues; `--all-states` for every state.
- `linear issue query --team CBE -s started --assignee <user> -l Growth --search sms
  --limit 100 --no-pager`: other issues. `-s` and `-l` repeat; `-U` is unassigned.
- `linear issue id`: the issue of the current git branch.

## Creating tickets

Write the description to a scratch file with `write` first: markdown passed on the
command line breaks on quotes and newlines.

```
linear issue create --no-interactive --team CBE -a self \
  -t 'Reengagement SMS V2 | <new detail>' --parent CBE-3052 -p 3 \
  --description-file /tmp/cbe-desc.md
```

- It prints the new ID and URL.
- `--team` and `-t` are required. `-p` is 1 (urgent) to 4 (low).
- `-s`, `-l` (repeats), `--project` and `--due-date YYYY-MM-DD` set the rest.
- The project is not copied from the parent. Set `--project` when it should have one.
- For a batch of sub-tickets, create one per ticket, each title carrying the shared prefix.

## Updating

- `linear issue update <ID>` takes the same flags as `create`: `-t`, `-s` (a state name
  or type), `-a`, `-p`, `-l`, `--project`, `--parent`, `--due-date`.
- To change the description, view it, `write` the whole new text to a scratch file, then
  `linear issue update <ID> --description-file <path>`.
- A wrong state, label, user or project name fails and names the valid ones: read the
  error rather than guessing again.
- Relations: `linear issue relation add <ID> blocks|blocked-by|related|duplicate <OTHER>`,
  and `relation delete` with the same arguments.
- Links: `linear issue link <ID> <url>`.

## Comments

- `linear issue comment add <ID> --body-file <path>` posts one; `-p <comment-id>` replies.
- `linear issue comment update <comment-id> --body-file <path>` replaces one's body.
- `linear issue comment delete <comment-id>`: confirm with the user first.

## Other

- `linear issue delete <ID>`: destructive; confirm with the user first.
- `linear issue start <ID>`: move it to started and create the git branch.
- Documents, cycles, initiatives and history: `linear api`, with a GraphQL query on
  stdin and `--variables-json`; it prints JSON and exits 1 on errors.

## Pitfalls

- Never create without `--team`; the CLI's default team may not be the right one.
- Don't invent a title prefix: read the parent and reuse its exact title.
- Confirm before creating several tickets or deleting anything.
