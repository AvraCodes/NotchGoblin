// SeamTests.swift
//
// Big picture: proves the test seams behave the way later tests (the trial clock, the notch
// geometry, clipboard pausing) will rely on, and that an AppEnvironment can be built from
// fakes alone. Nothing here touches the real Keychain, displays or notifications.

import Foundation
import Testing

@testable import NotchGoblin

struct FakeClockTests {
    @Test func advanceMovesWallTimeAndTimeSinceBootTogether() {
        let clock = FakeClock()
        let start = clock.now
        clock.advance(by: 3600)
        #expect(clock.now == start + 3600)
        #expect(clock.timeSinceBoot == 600 + 3600)
    }

    @Test func changingTheWallClockLeavesTimeSinceBootAlone() {
        let clock = FakeClock()
        clock.setWallTime(Date(timeIntervalSince1970: 0))
        #expect(clock.timeSinceBoot == 600)
    }

    @Test func rebootResetsTimeSinceBootAndChangesTheBootID() {
        let clock = FakeClock()
        let firstBoot = clock.bootSessionID
        clock.reboot()
        #expect(clock.timeSinceBoot == 0)
        #expect(clock.bootSessionID != firstBoot)
    }
}

struct SystemClockTests {
    // Reads the real clocks, which is safe and offline: no prompts, no network.
    @Test func timeSinceBootMovesForwardAndBootIDIsStable() {
        let clock = SystemClock()
        let first = clock.timeSinceBoot
        #expect(first > 0)
        #expect(clock.timeSinceBoot >= first)
        #expect(clock.bootSessionID == clock.bootSessionID)
        #expect(clock.bootSessionID != "unknown")
    }
}

struct InMemorySecureStoreTests {
    @Test func storesReplacesAndRemoves() throws {
        let store = InMemorySecureStore()
        #expect(try store.data(forKey: "trial") == nil)
        try store.set(Data([1]), forKey: "trial")
        try store.set(Data([2]), forKey: "trial")
        #expect(try store.data(forKey: "trial") == Data([2]))
        try store.removeData(forKey: "trial")
        #expect(try store.data(forKey: "trial") == nil)
    }
}

@MainActor
struct SessionStateTests {
    @Test func activeOnlyWhenAwakeAndUnlocked() {
        let session = SessionState()
        #expect(session.isActive)
        session.handle(.screenLocked)
        #expect(!session.isActive)
        session.handle(.willSleep)
        session.handle(.screenUnlocked)
        #expect(!session.isActive)
        session.handle(.didWake)
        #expect(session.isActive)
    }

    @Test func countsScreenChanges() {
        let session = SessionState()
        session.handle(.screensChanged)
        session.handle(.screensChanged)
        #expect(session.screenChangeCount == 2)
    }
}

@MainActor
struct AppEnvironmentTests {
    @Test func buildsFromFakesAlone() throws {
        let environment = AppEnvironment(
            clock: FakeClock(),
            secureStore: InMemorySecureStore(),
            screens: FakeScreenProvider(screens: [ScreenFixtures.macBookPro14, ScreenFixtures.external27]),
            session: SessionState()
        )
        #expect(environment.screens.screens.map(\.hasNotch) == [true, false])
        try environment.secureStore.set(Data([7]), forKey: "k")
        #expect(try environment.secureStore.data(forKey: "k") == Data([7]))
    }
}
