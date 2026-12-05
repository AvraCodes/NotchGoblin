// AppEnvironment.swift
//
// Big picture: the one place where the real system pieces (clock, Keychain, screens,
// session events) are chosen. Everything else receives them from here, so tests can build
// an AppEnvironment from fakes instead (ARCHITECTURE.md §9). New seams join this struct
// when they are first needed (PasteboardSource in M3, LicenseTransport in M5).
//
// Input:  nothing (live) or fakes (tests)
// Output: the seams every feature uses

import Foundation

@MainActor
struct AppEnvironment {
    let clock: any Clock
    let secureStore: any SecureStore
    let screens: any ScreenProvider
    let session: SessionState

    /// The real wiring, built once at launch. It also starts the session event source,
    /// which lives as long as the returned environment's owner keeps it.
    static func live() -> (AppEnvironment, SessionEventSource) {
        let session = SessionState()
        let events = SessionEventSource()
        events.start(forwardingTo: session)
        let environment = AppEnvironment(
            clock: SystemClock(),
            secureStore: KeychainStore(),
            screens: SystemScreenProvider(),
            session: session
        )
        return (environment, events)
    }
}
