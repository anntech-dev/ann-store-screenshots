# Requirements

## Status meanings

| Status | Meaning | Gate to enter |
|---|---|---|
| `req:drafting` | Incomplete or still being explored | — |
| `req:review` | Written and being iterated | All questions answered, no open scope gaps |
| `req:approved` | Signed off, frozen input to planning | Developer explicitly approves |
| `req:stable` | Implemented and verified | Planned tests pass and the feature is released |
| `req:change` | Was stable, then modified; code may no longer satisfy it | GitHub issue naming the file and REQ IDs; then review, approval, stable again |

Requirement IDs are `REQ-<CODE>-<5 digits>`, in steps of ten. Module codes are listed in
[docs/README.md](../README.md#module-codes).

## Files

<!-- index:start -->
| Document | Status |
|---|---|
| [Starting the app and capturing](001-capture.md) | `req:approved` |
| [Saving screenshots](002-driver.md) | `req:approved` |
| [Agreement with the Fastlane plugin](003-plugin-contract.md) | `req:approved` |
<!-- index:end -->
