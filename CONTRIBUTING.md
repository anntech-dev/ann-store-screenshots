# Contributing

Fixes and suggestions are welcome. The maintainers review every pull request and may ask for
changes, accept it or close it.

## Report a problem or suggest a feature

[Open an issue](https://github.com/anntech-dev/ann-store-screenshots/issues/new/choose). For a new
feature, or a change to what the [requirements](docs/01-requirements/README.md) describe, wait for a
maintainer to agree before writing code. Features need approved requirements and a plan first.

## Send a fix

You need Flutter, Python 3 and `make`.

1. Fork the repository.
2. In your fork, create a branch from `main`, named `fix/short-title` or `docs/short-title`.
3. Install the dependencies and the pre-commit hook:

   ```bash
   make setup
   ```

4. Make the change, with a test for any change in behaviour.
5. Run all checks:

   ```bash
   make check
   ```

6. Open a pull request into `main`. Fill in the parts of the template that apply.

## Rules for changes

- `ann_store_screenshots.dart` and `driver.dart` never import each other.
- A new dependency needs a [decision record](docs/02-decisions/README.md).
- Leave the version and `CHANGELOG.md` to the maintainers, who publish releases.
- Everything here is public. Do not commit secrets, personal details or local file paths.

## Review

The automated check may wait until a maintainer allows it to run. A pull request is merged after the
check passes and a maintainer approves it.

Contributions are accepted under the [MIT license](LICENSE) of this repository.
