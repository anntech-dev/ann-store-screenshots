---
status: req:approved
---

# Saving screenshots

| Field | Value |
|---|---|
| **Module** | `DRIV` |
| **Status** | `req:approved` |
| **REQ range** | REQ-DRIV-00010 → REQ-DRIV-00060 |
| **Last updated** | 2026-12-02 |
| **Addressed by** | [Plan 001](../03-planning/features/001-first-release.md), [Plan 005](../03-planning/features/005-run-information-and-order.md) |
| **GitHub issue** | [DEF-001](https://github.com/anntech-dev/ann-store-screenshots/issues/1), [DEF-020](https://github.com/anntech-dev/ann-store-screenshots/issues/20) |

## Why

App stores reject screenshots with transparency, iOS captures have 16 bits per channel, and a
screenshot that was silently not saved is only noticed at upload time.

## REQ-DRIV-00010: Driver entry point

`annIntegrationDriver` is the whole body of a project's driver file. It runs the Flutter integration
test driver and saves each screenshot the test requests.

## REQ-DRIV-00020: Folder

Files go to the folder named by the `ANN_SCREENSHOT_DIR` environment variable, or to `screenshots/`
when it is not set. The folder is created when missing.

## REQ-DRIV-00030: Image format

Each screenshot is written as `<name>.png`, a 24-bit PNG (8 bits per channel) without an alpha
channel, with the captured width and height. An embedded color profile is kept and colors are not
converted.

## REQ-DRIV-00040: Failures

A screenshot that cannot be decoded or written fails the run with a message naming it.

## REQ-DRIV-00050: Output

The driver prints one line per saved file, with its path, the manifest included.

## REQ-DRIV-00060: Manifest

After the run the driver writes `screenshots.json` in the folder of REQ-DRIV-00020, as REQ-CONT-00040
describes. It lists the screenshots the driver saved, in the order the test took them. It is written
also when the test fails, and then lists the screenshots saved before the failure. A run that saved
none writes an empty list. The file replaces one of the same name from an earlier run. A test run
without the driver (REQ-CAPT-00040) writes nothing.
