---
status: req:approved
---

# Agreement with the Fastlane plugin

| Field | Value |
|---|---|
| **Module** | `CONT` |
| **Status** | `req:approved` |
| **REQ range** | REQ-CONT-00010 → REQ-CONT-00030 |
| **Last updated** | 2026-11-28 |
| **Addressed by** | [Plan 001](../03-planning/features/001-first-release.md) |
| **GitHub issue** | [DEF-001](https://github.com/anntech-dev/ann-store-screenshots/issues/1) |

## Why

The Ann Flavor Fastlane plugin runs tests on several devices and arranges the screenshots for upload.
It is developed separately. This file is everything the two share, so either can change otherwise
without affecting the other.

The package must also work when nothing but `flutter drive` runs it.

## REQ-CONT-00010: Inputs

| Input | Kind | Read by | When absent |
|---|---|---|---|
| `flavor` | dart-define | test side | the test fails (REQ-CAPT-00010) |
| `testcase_name` | dart-define | test side | the flavor name is used |
| `ANN_SCREENSHOT_DIR` | environment variable | driver | `screenshots/` |

## REQ-CONT-00020: Output

One `<name>.png` per screenshot directly in the folder, as in REQ-DRIV-00030. A file with the same
name is overwritten. The package deletes no files.

## REQ-CONT-00030: Responsibility boundary

The package knows nothing about stores, device classes, size rules or store folders. Choosing,
ordering, checking and copying screenshots belong to the plugin.
