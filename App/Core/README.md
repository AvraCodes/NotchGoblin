# Core

The app entry point and the shared basics every other folder may use:
- `SessionState`: awake or asleep, locked or unlocked, screen changes.
- The test seams: `Clock`, `SecureStore`, `ScreenProvider` (M0), with more added when first
  needed. ARCHITECTURE.md §9 lists them.

**Never here:** feature logic or views. Core must not import any other App folder.
