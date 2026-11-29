---
status: plan:complete
feature: Keep the Android system bars hidden for the whole test
---

# Planning: 004 — Keeping the system bars hidden

| | |
|---|---|
| **Status** | `plan:complete` |
| **Requirements** | [CAPT](../../01-requirements/001-capture.md): REQ-CAPT-00020 (changed) |
| **GitHub Issue** | [DEF-012](https://github.com/anntech-dev/ann-store-screenshots/issues/12) |
| **Last updated** | 2026-11-29 |

## Plan basis

[ADR-004](../../02-decisions/004-release-on-pubspec-change.md) applies: merging the version change
releases it.

Facts from the package and the Flutter 3.50.1 sources:

- `startApp` hides the bars once on Android, after the app has started. A later request from the app
  brings them back, and a screenshot then leaves out the area they take.
- An app asks with `SystemChrome.setEnabledSystemUIMode`, which sends
  `SystemChrome.setEnabledSystemUIOverlays` for `SystemUiMode.manual` and
  `SystemChrome.setEnabledSystemUIMode` for the other modes, both on `SystemChannels.platform`.
- In a test these calls pass through the test binary messenger. Its `allMessagesHandler` sees every
  message and is given the mock handler a test may have set for the channel.
- A request made by native code does not pass through it.

| REQ ID | Summary | Test |
|---|---|---|
| REQ-CAPT-00020 | The app covers the whole screen until the test ends | widget tests: requests dropped, other calls and a test's own mock unchanged, handler restored; real runs |

## STEP-00 results (2026-11-29)

A temporary probe with `flutter drive` on Android 14 emulators. Its app asked for a system UI mode at
every rebuild, and the probe tried the approach below. Screenshot sizes after the app asked for
`manual` with all bars:

| Emulator | Without the handler | With the handler |
|---|---|---|
| Phone, 1080×2220 | 1080×2154 | 1080×2220 |
| Tablet with a taskbar, 2560×1440 | 2560×1320 | 2560×1440 |

- Without the handler these screenshots also showed a darkened strip in place of the status bar.
- `edgeToEdge`, `leanBack` and `immersive` gave screenshots of the screen's size with and without the
  handler. The probe asked for them after `manual`, in that order.
- A clipboard write and read on the same channel worked with the handler on the phone. On the tablet
  the read returned nothing with and without it.
- The handler was gone after the test.

## STEP-05 and STEP-06 results (2026-11-29)

Example app with `drive`:

| Check | Android phone (API 34, 1080×2220) | Android tablet with a taskbar (API 34, 2560×1440) | iPhone 17 simulator (iOS 27.0) | Apple TV simulator (tvOS 27.0, 1080p) |
|---|---|---|---|---|
| Flavor `bars`: every screenshot has the size of the screen | passes | passes | passes | passes |
| The same with 0.3.0, to show the problem | list and activity 1080×2154 | list and activity 2560×1320 | not run | not run |
| The STEP-00 probe, four modes asked for after `startApp` | all of the screen's size | all of the screen's size | not run | not run |
| Flavor `free`: home and list identical to earlier releases | passes | not run | passes | identical; see below |

On the phone, flavor `busy` also passed, and `flutter test` of flavor `bars` passed and saved
nothing. After the probe no handler was left. A clipboard write and read worked on the phone; on the
tablet the read again returned nothing, as it did without the handler in STEP-00.

On Apple TV the `free` run failed in 2 of 3 tries with `A SemanticsHandle was active at the end of
the test`, after saving its screenshots. With the released 0.3.0 code it failed the same way in 1 of
4 tries, so this change does not cause it. A likely reason, from the Flutter sources and not
confirmed: the simulator turns semantics on while the test runs. It is outside this plan.

Gap check: the requirement is covered by tests and by the runs above. The issue's criteria 1 to 5 are
met: other modes and `fullScreen: false` by widget tests and the probe, iPhone and Apple TV
screenshots unchanged. No gap in the code was found.

## STEP-10 results (2026-11-29)

- [Pull request 14](https://github.com/anntech-dev/ann-store-screenshots/pull/14) was merged by an
  administrator.
- The [publish workflow](../../releasing.md) published 0.4.0 to
  [pub.dev](https://pub.dev/packages/ann_store_screenshots) and tagged `v0.4.0` on commit `7057149`.

## Approach

On Android with `fullScreen: true`, as soon as `startApp` has sent its own request to hide the bars,
it sets an `allMessagesHandler` that:

- answers the two system UI requests with success, without passing them on;
- passes every other message to the handler that was there before, or else to the channel's mock
  handler, or else to the platform.

`addTearDown` puts the earlier handler back.

Alternatives not chosen: replacing the platform channel's mock handler, which would discard one the
test had set; hiding the bars again before each screenshot, which leaves the app to bring them back
at the next rebuild and takes a second each time, as the bars animate.

## Decisions (developer, 2026-11-29)

The developer approved the plan and the requirement with every default below.

| # | Question | Decision |
|---|---|---|
| OQ1 | How long are the requests dropped? | from `startApp` until the test ends |
| OQ2 | A new parameter? | none; `fullScreen: false` lets the app's requests take effect |
| OQ3 | Say that a request was dropped? | no; the user guide describes it |
| OQ4 | Version | 0.4.0, as the app's requests no longer take effect |
| OQ5 | Devices | Android phone emulator and tablet emulator with a taskbar; iPhone and Apple TV simulators to show their screenshots do not change |

## Files to change

| Area | Files |
|---|---|
| Test side | `lib/src/capture/context.dart` |
| Driver | none |
| Tests | `test/capture/context_test.dart` |
| Example | `example/lib/main.dart`, `example/integration_test/app_test.dart`, `example/README.md`: a flavor `bars` whose app asks for the bars at every rebuild |
| Documents | requirement CAPT, `docs/04-userguide/`, `README.md`, `CHANGELOG.md`, `pubspec.yaml` |

The agreement with the Fastlane plugin (REQ-CONT) does not change.

## Impacted tests

`test/capture/context_test.dart`: tests are added; the expectations of the existing ones stay.

## Implementation order

```
STEP-00  Probe on a phone and a tablet emulator. Record the results here ✅ Implemented
STEP-01  Settle the open questions; requirement to req:review, then req:approved ✅ Implemented
STEP-02  Tests first (failing) ✅ Implemented
STEP-03  startApp ✅ Implemented
STEP-04  Example app coverage: the flavor bars ✅ Implemented
STEP-05  Real runs: flutter drive and flutter test; earlier screenshots unchanged ✅ Implemented
STEP-06  Gap check against the requirement and the issue's acceptance criteria ✅ Implemented
STEP-07  User guide review: Android system bars, problems, README ✅ Implemented
STEP-08  Version 0.4.0, changelog, README and user guide install snippets ✅ Implemented
STEP-09  make check ✅ Implemented
⏸ GATE   Developer reviews the screenshots ✅ Approved (2026-11-29)
STEP-10  Pull request; merging it publishes 0.4.0, so it is merged only when the developer asks for the release ✅ Implemented
```

## Breaking changes

With the default `fullScreen: true`, an app's later requests for system bars, and a test's own, no
longer take effect on Android. An app that asked for them is laid out without system bar padding in
its screenshots.

## Risks

- A test or package that sets `allMessagesHandler` after `startApp` without calling the earlier one
  lets the bars come back.
- Native code that shows the bars is not covered.
- Android 15 or newer is not tried; Flutter's documentation says that for apps targeting API 35 or
  higher the other system UI modes may not work there.
