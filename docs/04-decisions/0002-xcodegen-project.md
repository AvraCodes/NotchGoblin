# ADR-0002: Generate the Xcode project with XcodeGen

Status: Proposed

**Context:** `.pbxproj` files are unreadable in a diff and conflict whenever two branches add
files. Agents edit files from the command line.
**Decision:** keep a small `project.yml`. `make project` generates `NotchGoblin.xcodeproj`,
which is git-ignored.
**Alternatives:** a committed `.xcodeproj` (conflicts); Tuist (more powerful, heavier); a pure
Swift package (awkward for an app bundle with entitlements).
**Consequences:** one Homebrew tool (`xcodegen`). Avra opens the generated project in Xcode as
normal.
