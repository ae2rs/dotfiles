# Monorepo profile

Repository-provided instruction files and skills are deliberately not loaded by this profile. Use only the instructions and skills made available here.

- Split work by domain: keep `rs/mobile` and `rs/engine` changes in separate PRs whenever they can land independently.
- Run `tools/clippy.py` only on each distinct Bazel package containing edited Rust source: run `./tools/clippy.py /absolute/path/to/edited.rs` once per package. Do not omit the file argument, which lints the entire `//rs/...` tree.
- Title PRs `rs/<domain>[/<subdomain>]: <lowercase imperative description> ; <TICKET>`, e.g. `rs/core/binding: add testflight to Application binding ; CBE-1234`. Titles are capped at 80 characters (Danger fails longer ones): if the full title exceeds 80, drop ` ; <TICKET>`, since the branch name already carries it. Omit it too when there is no ticket.
- Production runs on the GKE cluster: `kubectl --context gke_applications-5h1pm3n7_us-central1-b_us1b-applications` (in `~/.kube/config`), read-only. Follow the `kubernetes` skill.

## Comments

- The policy is "almost never comment". Write a comment only when it explains a non-obvious decision, constraint, tradeoff, or intent that the code cannot express.
- Do not add comments that merely restate what the code on the next line already does.
- Prefer clearer code over explanatory comments: if code needs a comment to be understood, rename or restructure it instead.
- Never write, in particular:
  - KDoc/`@param` blocks on private or self-explanatory declarations, or KDoc that repeats the member name.
  - Comments justifying the implementation to the reviewer ("mirrors iOS", "matches Figma", "kept for compatibility", "intentionally simple").
  - Provenance or change-log comments ("moved from X", "previously did Y", "new approach").
  - Bare ticket references that read like TODOs; a TODO must name an owner and say what to remove and when (Android: `// TODO(<owner>) …`).
- After running a formatter, re-read touched comments: re-join lines it split mid-sentence.
