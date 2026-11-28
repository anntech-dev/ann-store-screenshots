PACKAGE := ann_store_screenshots
VERSION := $(shell sed -n 's/^version:[[:space:]]*//p' pubspec.yaml)
TAG := v$(VERSION)

.PHONY: setup format-check analyze test docs-check sync-docs-status check \
	publish-check release-check publish

setup:
	git config core.hooksPath .githooks
	flutter pub get

format-check:
	dart format --output=none --set-exit-if-changed lib test \
		example/lib example/integration_test example/test_driver

analyze:
	flutter analyze

test:
	flutter test

docs-check:
	python3 tools/sync_docs_status/sync_docs_status.py --check

sync-docs-status:
	python3 tools/sync_docs_status/sync_docs_status.py

check: format-check analyze test docs-check

publish-check:
	@if grep -q '^publish_to: *none' pubspec.yaml; then \
		echo "publish_to is none: skipping the pub.dev dry run"; \
	else \
		flutter pub publish --dry-run; \
	fi

release-check:
	@echo "$(VERSION)" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' \
		|| { echo "Version $(VERSION) is not a release version (X.Y.Z)"; exit 1; }
	@grep -qx "## $(VERSION)" CHANGELOG.md \
		|| { echo "CHANGELOG.md has no '## $(VERSION)' entry"; exit 1; }
	@! grep -q '^publish_to: *none' pubspec.yaml \
		|| { echo "Remove 'publish_to: none' from pubspec.yaml"; exit 1; }
	@test "$$(git branch --show-current)" = main \
		|| { echo "Release from main"; exit 1; }
	@test -z "$$(git status --porcelain)" \
		|| { echo "Commit or discard local changes first"; exit 1; }
	@git fetch --quiet origin main
	@test "$$(git rev-parse HEAD)" = "$$(git rev-parse origin/main)" \
		|| { echo "main differs from origin/main"; exit 1; }
	@! git rev-parse --quiet --verify refs/tags/$(TAG) >/dev/null \
		|| { echo "Tag $(TAG) already exists here"; exit 1; }
	@remote=$$(git ls-remote --tags origin refs/tags/$(TAG)) && test -z "$$remote" \
		|| { echo "Tag $(TAG) exists on origin, or origin cannot be read"; exit 1; }
	@$(MAKE) check publish-check

# pub asks for confirmation. Cancelling or failing stops here, so no tag is made.
# dart, not flutter: flutter pub publish may not pass the answer on to pub.
publish: release-check
	dart pub publish
	git tag -a $(TAG) -m "$(PACKAGE) $(VERSION)"
	git push origin $(TAG)
