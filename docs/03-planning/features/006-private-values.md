---
status: plan:complete
feature: Private values of a test run on the context
---

# Planning: 006 — Private values

| | |
|---|---|
| **Status** | `plan:complete` |
| **Requirements** | [CAPT](../../01-requirements/001-capture.md): REQ-CAPT-00100 (new); [CONT](../../01-requirements/003-plugin-contract.md): REQ-CONT-00010 (changed) |
| **GitHub Issue** | [DEF-023](https://github.com/anntech-dev/ann-store-screenshots/issues/23) |
| **Last updated** | 2026-12-07 |

## Plan basis

[ADR-004](../../02-decisions/004-release-on-pubspec-change.md) applies: merging the version change
releases it.

Facts from the Flutter 3.50.1 sources and the package:

- `--dart-define` is not split at commas, and Flutter hands each define to the platform build encoded
  in base64. Quotes, commas and non-Latin text should therefore arrive unchanged; STEP-00 checks it,
  also with `flutter-tvos`, whose build was not read.
- The same encoding means anyone with the build files can read the values: base64 is not encryption,
  and the values are compiled into the app.
- A `FormatException` from `jsonDecode` quotes the text it failed on, so it must not reach a message.
- What the package writes today holds screenshot names and orders only.

| REQ ID | Summary | Test |
|---|---|---|
| REQ-CAPT-00100 | `ann.values` from `test_values`; invalid content fails without showing it; nothing written holds a value | unit tests: decoding, special characters, each kind of invalid content and its message; real runs and a search of what they wrote |
| REQ-CONT-00010 | The new input | the same |

## Decisions (developer, 2026-12-07)

The developer approved the plan and the requirements with every default below, which also confirms the
plugin side (OQ5).

## STEP-00, STEP-05 and STEP-06 results (2026-12-07)

The developer chose a lighter check than first planned, as device builds were slow and the Android
emulator failed to install on a heavily loaded machine.

| Check | Where | Result |
|---|---|---|
| A define with quotes, commas, braces, `#`, `=`, a backslash, `$` and non-Latin text decodes to the same values | `flutter test` on the host | passes |
| Flavor `values` with made-up values | `flutter drive`, iPhone 17 simulator | passes |
| The password is in no file of the screenshot folder, not in the response file and not in the output | the same run | not found |

**Not run:** nothing of this change ran on an Android device or an Apple TV simulator. Flutter's
sources show that Android and iOS builds receive each define in base64; the `flutter-tvos` build was
not read.

Gap check: criteria 1 to 4 are covered by unit tests, with 1 and 3 also by the runs above; criterion 4
(invalid content) by unit tests only. Criterion 5 by a unit test and the search above. No gap in the
code was found.

## Open questions (default shown)

| # | Question | Default |
|---|---|---|
| OQ1 | Type | `Map<String, String>` that cannot be changed |
| OQ2 | When is the define read? | When the context is made, so an invalid define fails the test even if it never reads `values`. The message names `test_values` and says it is not a JSON object of strings |
| OQ3 | `{}`, and a define of spaces only | `{}` gives an empty map; spaces only are invalid |
| OQ4 | Version | 0.6.0 |
| OQ5 | The plugin side | Nothing is needed there before this is released: without the define the map is empty. The plugin's change is planned separately. The developer confirms |
| OQ6 | Warn users | The user guide says to use test accounts only, because the values are in the app and the build files, and a screenshot shows what a test types into a visible field |
| OQ7 | Issue 23 | Add the requirement files and IDs to it |
| OQ8 | Devices | Changed by the developer on 2026-12-07 to a lighter check: a host test for the characters, and one run on an iPhone simulator |

## STEP-10 results (2026-12-07)

- [Pull request 24](https://github.com/anntech-dev/ann-store-screenshots/pull/24) was merged by an
  administrator.
- The [publish workflow](../../releasing.md) published 0.6.0 to
  [pub.dev](https://pub.dev/packages/ann_store_screenshots) and tagged `v0.6.0` on commit `756f28b`.

## Approach

- The context gets `values`. A function decodes `const String.fromEnvironment('test_values')`; it
  catches every decoding error and fails with a fixed message.
- Nothing else reads the map, so no value can reach the manifest, the response data or a log.

## Files to change

| Area | Files |
|---|---|
| Test side | `lib/src/capture/context.dart` |
| Driver | none |
| Tests | `test/capture/context_test.dart` |
| Example | `example/integration_test/app_test.dart`, `example/README.md`: a flavor `values` with made-up values |
| Documents | requirements CAPT and CONT, `docs/04-userguide/`, `README.md`, `CHANGELOG.md`, `pubspec.yaml` |

## Impacted tests

Tests are added; the expectations of the existing ones stay.

## Implementation order

```
STEP-00  Probe: a value with quotes, commas, braces, #, = and non-Latin text arrives unchanged (on the host, not on devices). Record the results here ✅ Implemented
STEP-01  Settle the open questions; requirements to req:review, then req:approved ✅ Implemented
STEP-02  Tests first (failing) ✅ Implemented
STEP-03  Context: values ✅ Implemented
STEP-04  Example app coverage: the flavor values ✅ Implemented
STEP-05  One real run with flutter drive on an iPhone simulator; search the screenshot folder, the response file and the output for the values ✅ Implemented
STEP-06  Gap check against the requirements and the issue's acceptance criteria ✅ Implemented
STEP-07  User guide review: private values and the warning, problems table, README ✅ Implemented
STEP-08  Version 0.6.0, changelog, README and user guide install snippets ✅ Implemented
STEP-09  make check ✅ Implemented
⏸ GATE   Developer reviews the results ✅ Approved (2026-12-07)
STEP-10  Pull request; merging it publishes 0.6.0, so it is merged only when the developer asks for the release ✅ Implemented
```

## Breaking changes

None: without the define nothing changes.

## Risks

- Flutter, not this package, may print a define in verbose output; the search in STEP-05 shows what an
  ordinary run prints.
- A test that prints a value, or fails an expectation on one, puts it in the output. The user guide
  says so.
