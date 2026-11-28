# Releasing to pub.dev

Publishing is manual. Only the developer publishes, from their own computer. No workflow publishes,
and no publishing credential is stored in this repository or on GitHub.

A published version cannot be deleted. It can only be retracted, within seven days. pub.dev does not
allow publishing a package just to reserve its name, so the first publication waits until the package
works.

## Steps

1. Set the version (`X.Y.Z`) in `pubspec.yaml`.
2. Add `## X.Y.Z` to `CHANGELOG.md`.
3. Update the install snippet in `README.md`.
4. Merge these changes into `main` through a pull request, then update your local `main`.
5. Check the release without publishing:

   ```bash
   make release-check
   ```

6. Publish:

   ```bash
   make publish
   ```

   This repeats the checks, then runs `dart pub publish`, which lists the files and asks for
   confirmation. Answer `n` to stop: nothing is published or tagged. After a successful upload it
   pushes the tag `vX.Y.Z`.

   Use `dart pub publish`, not `flutter pub publish`: with Flutter 3.50.1 the latter does not receive
   the answer and waits forever.

The checks cover the version, the changelog, a clean `main` equal to `origin/main`, an unused tag,
the tests and a pub.dev dry run.

## pub.dev settings

On `https://pub.dev/packages/ann_store_screenshots/admin`, available after the first publication:

- Keep **Enable manual publishing** on.
- Leave automated publishing off.
- Optionally move the package to a verified publisher. This cannot be undone.

## When it fails

| What happened | What to do |
|---|---|
| A check or the upload failed | Fix the cause, through a pull request if files change, and run `make publish` again |
| Published, but the tag was not pushed | Create it on the published commit with `git tag -a vX.Y.Z` and push it |
| A wrong version was published | Retract it within seven days, or release a higher one |
