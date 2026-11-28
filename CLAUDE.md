# ann_store_screenshots — AI Working Guide

Read this fully before making any change.

## Scope

Only modify files inside this repository. Never edit, commit or run git commands against any other
repository. If a task surfaces an issue elsewhere, report it to the developer.

## This repository is public

Everything committed here, including requirements, plans and this file, is visible to anyone. Never
commit secrets, credentials, personal details, local file paths or information about private
projects.

## What this package is

A Flutter package for integration tests that capture app store screenshots.

| Library | Runs on | Purpose |
|---|---|---|
| `package:ann_store_screenshots/ann_store_screenshots.dart` | the device, inside integration tests | start the app, name screenshots |
| `package:ann_store_screenshots/driver.dart` | the host, with `flutter drive` | save screenshots without alpha |

Rules:

- The two libraries never import each other.
- The package is independent: no dependency on `ann_flutter_flavor` or any other app or `ann_*`
  package. Allowed dependencies are `flutter`, `flutter_test`, `integration_test` and `image`.
  Adding one needs a decision record in `docs/02-decisions/`.
- It must work with a plain `flutter drive`, without any other tool.
- The agreement with the Ann Flavor Fastlane plugin is
  [REQ-CONT](docs/01-requirements/003-plugin-contract.md). Changing it needs a requirement change, a
  new version and the developer's confirmation that the plugin side is handled.

## Lifecycle

Requirements → plan → approval → implementation and tests → pull request → merge. Every move to the
next stage needs the developer's explicit approval. Statuses are defined in each folder's README
under `docs/`.

### New features

1. Prepare a plan from `docs/03-planning/TEMPLATE.md`: files, approach, trade-offs, open questions.
2. Wait for explicit approval. Write no code before it.
3. Implement.

Bug fixes and small configuration changes need no plan.

### While implementing a plan

- Append `✅ Implemented` to a step as soon as it is done and verified, not later in a batch.
- When the last step is done and merged, set the plan to `plan:complete`.
- Every plan includes a **user guide review** step and an **example app coverage** step.

### Requirements

- Each file has frontmatter `status:` and a metadata table. Update both, `Last updated` and
  `REQ range` whenever the file changes.
- A `req:stable` requirement that must change becomes `req:change`, never `req:drafting`, with a
  GitHub issue naming the file and the REQ IDs.

### Issues

- Titles are `DEF-NNN: <description>`, where `NNN` is the zero-padded GitHub issue number.
- In documents and commit messages, link issues with their full URL.
- Each issue has a numbered **Acceptance criteria** list of observable outcomes, at least three.

## Branches and commits

- Never push to `main`. Every change, documentation included, goes on a branch and merges through a
  pull request that a code owner approves. Administrators can merge without that approval: do so only
  when the developer asks for it for that pull request.
- Name a branch `plan/NNN-short-title` for planned work, and otherwise `fix/`, `docs/` or `chore/`
  followed by a short title.
- Commit, push or open a pull request only when the developer asks.
- Run `make setup` once to install the pre-commit hook. If hooks do not run, run `make check`
  before preparing a commit.

## Tests

```bash
make check
```

It runs the format check, `flutter analyze`, `flutter test` and the documentation index check. Do not
report a task complete until it passes. Never skip tests.

Format only the files you changed.

## Versions

`pubspec.yaml` holds the version. Each release updates `CHANGELOG.md` and the install snippet in
`README.md`, and is tagged `vX.Y.Z`.

The publish workflow releases to pub.dev when a new version reaches `main`, as
[docs/releasing.md](docs/releasing.md) describes. Merging a version change is therefore a release:
say so when opening such a pull request, and merge it only when the developer asks for the release.
Never run `flutter pub publish` or `dart pub publish` without `--dry-run`, never push a release tag,
and never read or handle the publishing secret. No other workflow may publish or use that secret.

## Style

- Comment only on non-obvious reasons, never on what the code does.
- Do not add abstractions or helpers beyond what the task needs.
