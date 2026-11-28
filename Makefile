VERSION := $(shell sed -n 's/^version:[[:space:]]*//p' pubspec.yaml)

.PHONY: setup format-check analyze test docs-check sync-docs-status check \
	publish-check release-check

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

# Whether the version is ready to release. Publishing itself is done only by
# .github/workflows/publish.yml, after the tests, when the version reaches main.
release-check:
	@echo "$(VERSION)" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$$' \
		|| { echo "Version $(VERSION) is not a release version (X.Y.Z)"; exit 1; }
	@grep -qx "## $(VERSION)" CHANGELOG.md \
		|| { echo "CHANGELOG.md has no '## $(VERSION)' entry"; exit 1; }
	@! grep -q '^publish_to: *none' pubspec.yaml \
		|| { echo "Remove 'publish_to: none' from pubspec.yaml"; exit 1; }
	@$(MAKE) check publish-check
