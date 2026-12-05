# Makefile: one-word commands (CLAUDE.md §9). Each target says what it does.

# With no DEVELOPMENT_TEAM (CI, or a Mac not signed in to Xcode), sign "to run locally"
# (ad hoc) so the build still works. With Avra's Personal Team set, Xcode signs normally
# (creating the free development certificate the first time) and permission grants survive
# rebuilds.
# A local .env (git-ignored) may set DEVELOPMENT_TEAM, so you don't type it every time.
-include .env
export DEVELOPMENT_TEAM

SIGNING := $(if $(DEVELOPMENT_TEAM),-allowProvisioningUpdates,CODE_SIGN_IDENTITY=- CODE_SIGN_STYLE=Manual DEVELOPMENT_TEAM=)

.PHONY: setup project build run test test-integration lint format clean

# Install the command-line tools the build needs (Xcode itself comes from the App Store).
setup:
	brew install xcodegen swiftlint swift-format

# Generate NotchGoblin.xcodeproj from project.yml (the .xcodeproj is git-ignored).
project:
	xcodegen generate

# Build the Debug app into build/ (a local folder, git-ignored).
build: project
	xcodebuild -project NotchGoblin.xcodeproj -scheme NotchGoblin -configuration Debug \
		-derivedDataPath build -quiet $(SIGNING) build

# Build, quit any running copy, and launch the fresh Debug build.
run: build
	-pkill -x NotchGoblin
	open build/Build/Products/Debug/NotchGoblin.app

# Unit tests: offline, no real Keychain, no permission prompts.
test: project
	xcodebuild -project NotchGoblin.xcodeproj -scheme NotchGoblin -configuration Debug \
		-derivedDataPath build -quiet $(SIGNING) test

# Integration tests that touch the real system (Keychain, displays). Run by hand, never in CI.
# Empty until the first integration test exists.
test-integration:
	@echo "No integration tests yet."

# SwiftLint (including the no-imitated-glass rule) and swift-format in lint mode.
lint:
	swiftlint lint --strict --quiet
	swift-format lint --strict --recursive App AppTests

# Rewrite Swift files in place with swift-format.
format:
	swift-format format --in-place --recursive App AppTests

clean:
	rm -rf build NotchGoblin.xcodeproj
