// SessionState.swift
//
// Big picture: NotchGoblin must go quiet when nobody can see it (CLAUDE.md rule 13). Every
// module reads SessionState to know whether the Mac is awake and unlocked, and when the
// set of screens changes. SessionState only holds the state and applies events; the real
// events come from SessionEventSource (NSWorkspace and distributed notifications), and
// tests send scripted events straight to `handle(_:)`.
//
// Input:  SessionEvent values
// Output: isAwake, isLocked, isActive, screenChangeCount (observable)

import Observation

/// Something that changes whether the app should be doing background work.
enum SessionEvent: Sendable, Equatable {
    case willSleep, didWake
    case screenLocked, screenUnlocked
    case screensChanged
}

@MainActor
@Observable
final class SessionState {
    private(set) var isAwake = true
    private(set) var isLocked = false
    /// Goes up by one on every display change, so views can react to it.
    private(set) var screenChangeCount = 0

    /// True when background work (like clipboard polling) may run.
    var isActive: Bool { isAwake && !isLocked }

    func handle(_ event: SessionEvent) {
        switch event {
        case .willSleep: isAwake = false
        case .didWake: isAwake = true
        case .screenLocked: isLocked = true
        case .screenUnlocked: isLocked = false
        case .screensChanged: screenChangeCount += 1
        }
    }
}
