# Modules

One folder per module (`Modules/<Name>/`). Each has a `<Name>Module.swift` conforming to
`ShelfModule`, plus its own model and service. Use the `add-module` skill for a new one.

**Never here:** imports from one module to another, or background work while the shelf is
closed (only Clipboard runs then, and it pauses while the Mac is locked or asleep).
