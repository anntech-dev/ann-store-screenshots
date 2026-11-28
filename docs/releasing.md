# Releasing to pub.dev

The [Test and publish workflow](../.github/workflows/publish.yml) releases the package. It tests every
push to `main`. It also publishes when the tests pass, the push changed `pubspec.yaml` and the version
there is not on pub.dev yet. **Merging a version change is the release**
([ADR-003](02-decisions/003-publishing-workflow.md),
[ADR-004](02-decisions/004-release-on-pubspec-change.md)).

A published version cannot be deleted. It can only be retracted, within seven days.

## Steps

1. On a branch, set the version (`X.Y.Z`) in `pubspec.yaml`.
2. Add `## X.Y.Z` to `CHANGELOG.md`.
3. Update the install snippets in `README.md` and the user guide.
4. Check the release without publishing:

   ```bash
   make release-check
   ```

5. Open a pull request. Approving it approves the release. An administrator can merge it without
   approval, once its check passes.
6. Merge it. In the repository's **Actions** tab, the **Test and publish** run tests the commit,
   publishes the version and tags the commit `vX.Y.Z`.
7. Check the package page on pub.dev. A new version can take some minutes to appear.

A version with a suffix, such as `X.Y.Z-dev`, is not published.

## The sign-in secret

The workflow signs in to pub.dev with the repository secret `PUB_CREDENTIALS`, which holds the
sign-in file of a person who may publish the package. It can publish every package that person can,
and anyone with write access to the repository can use it in a workflow.

To set or renew it on macOS:

```bash
dart pub login
```

```bash
gh secret set PUB_CREDENTIALS --repo anntech-dev/ann-store-screenshots < "$HOME/Library/Application Support/dart/pub-credentials.json"
```

Never commit that file or paste its contents anywhere.

## pub.dev settings

On `https://pub.dev/packages/ann_store_screenshots/admin`:

- Keep **Enable manual publishing** on: the workflow publishes as a signed-in person.
- Leave automated publishing off.

## When it fails

| What happened | What to do |
|---|---|
| A check failed | Fix it through a pull request. If that does not change `pubspec.yaml`, then run **Test and publish** on `main` from the Actions tab |
| Signing in failed, or the publish job timed out | Renew the secret, then run **Test and publish** on `main` from the Actions tab |
| Published, but the tag job failed | Use **Re-run failed jobs** on that run |
| A wrong version was published | Retract it within seven days, or release a higher one |
