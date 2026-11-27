.PHONY: setup format-check analyze test docs-check sync-docs-status check

setup:
	git config core.hooksPath .githooks
	flutter pub get

format-check:
	dart format --output=none --set-exit-if-changed lib test

analyze:
	flutter analyze

test:
	flutter test

docs-check:
	python3 tools/sync_docs_status/sync_docs_status.py --check

sync-docs-status:
	python3 tools/sync_docs_status/sync_docs_status.py

check: format-check analyze test docs-check
