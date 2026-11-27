# Documentation

| Folder | Purpose |
|---|---|
| [`01-requirements/`](01-requirements/README.md) | What the package must do |
| [`02-decisions/`](02-decisions/README.md) | Architecture decision records |
| [`03-planning/`](03-planning/README.md) | Implementation plans |
| [`04-userguide/`](04-userguide/overview.md) | Documentation for users of the package |

To publish a version, follow [releasing.md](releasing.md).

Work moves from requirements to a plan, then implementation with tests, a pull request and a merge.
Every move needs the developer's explicit approval. Decisions can be recorded at any stage.

## Module codes

| Code | Module | File |
|---|---|---|
| `CAPT` | Test side: starting the app and capturing | [001](01-requirements/001-capture.md) |
| `DRIV` | Driver: saving screenshots | [002](01-requirements/002-driver.md) |
| `CONT` | Agreement with the Fastlane plugin | [003](01-requirements/003-plugin-contract.md) |
