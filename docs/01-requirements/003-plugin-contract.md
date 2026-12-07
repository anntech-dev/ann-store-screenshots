---
status: req:approved
---

# Agreement with the Fastlane plugin

| Field | Value |
|---|---|
| **Module** | `CONT` |
| **Status** | `req:approved` |
| **REQ range** | REQ-CONT-00010 → REQ-CONT-00040 |
| **Last updated** | 2026-12-07 |
| **Addressed by** | [Plan 001](../03-planning/features/001-first-release.md), [Plan 005](../03-planning/features/005-run-information-and-order.md), [Plan 006](../03-planning/features/006-private-values.md) |
| **GitHub issue** | [DEF-001](https://github.com/anntech-dev/ann-store-screenshots/issues/1), [DEF-020](https://github.com/anntech-dev/ann-store-screenshots/issues/20), [DEF-023](https://github.com/anntech-dev/ann-store-screenshots/issues/23) |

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
| `test_platform` | dart-define (`android` or `ios`; Apple TV is `ios`) | test side | an empty string |
| `test_device` | dart-define | test side | an empty string |
| `test_stores` | dart-define | test side | an empty list |
| `test_locale` | dart-define | test side | an empty string |
| `phone_type` | dart-define | test side | an empty string |
| `test_values` | dart-define (one JSON object whose values are strings) | test side | an empty map |
| `ANN_SCREENSHOT_DIR` | environment variable | driver | `screenshots/` |

`test_values` holds private values, such as a test account's password. The plugin does not pass it when
it has none for the flavor.

## REQ-CONT-00020: Output

One `<name>.png` per screenshot directly in the folder, as in REQ-DRIV-00030, and the manifest
`screenshots.json` of REQ-CONT-00040. A file with the same name is overwritten. The package deletes
no files.

## REQ-CONT-00030: Responsibility boundary

The package knows nothing about stores, device classes, size rules or store folders. Choosing,
ordering, checking and copying screenshots belong to the plugin. The package only tells the test what
the plugin passed (REQ-CAPT-00080) and records the order the test gave (REQ-CAPT-00090).

## REQ-CONT-00040: Manifest

`screenshots.json` is a JSON list with one object per screenshot, in the order the test took them:

```json
[{"name": "home", "order": 1}, {"name": "report", "order": 2}, {"name": "extra", "order": null}]
```

`name` is the name of the file `<name>.png`, without the extension, and that file is in the folder. `order` is the whole number the test gave to `shot`, or
`null` when it gave none. A name appears once. The package neither sorts the list nor checks `order`:
the same number may appear twice, and numbers may be mixed with `null`. How to arrange such a list is
for the plugin (REQ-CONT-00030).
