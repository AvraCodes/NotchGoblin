# NotchGoblin

A macOS notch shelf in native Liquid Glass: files, clipboard, Now Playing, HUDs, calendar.
A 72-hour trial, then a lifetime licence.

**Status:** planning. Start with `CLAUDE.md`, then `RESUME.md`.

## Build (after M0)
```
make setup && make project && make run
```
Requirements: macOS 26+, Xcode 26+, Homebrew.

## Claude skills on a new machine
Project skills live in `.claude/skills/`. The website-only taste skill is too large to vendor;
install it user-level once (pinned commit, ADR-0006):
```
git clone https://github.com/Leonxlnx/taste-skill /tmp/taste && git -C /tmp/taste checkout 952435f
mkdir -p ~/.claude/skills/design-taste-frontend
cp -R /tmp/taste/skills/taste-skill/. ~/.claude/skills/design-taste-frontend/
```
