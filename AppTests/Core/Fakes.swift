// Fakes.swift
//
// Big picture: test stand-ins for the seams in App/Core/Seams. They hold their state in
// memory, never touch the real Keychain, clock or displays, and let a test script exactly
// what happens (move time forward, reboot, swap screens).

import Foundation
import Synchronization

@testable import NotchGoblin

/// A clock a test controls. `advance` moves wall time and time since boot together;
/// `setWallTime` mimics the user changing the clock; `reboot` resets time since boot.
final class FakeClock: Clock {
    private struct State {
        var now: Date
        var timeSinceBoot: TimeInterval
        var bootSessionID: String
        var boots = 1
    }
    private let state: Mutex<State>

    init(now: Date = Date(timeIntervalSince1970: 1_800_000_000), timeSinceBoot: TimeInterval = 600) {
        state = Mutex(State(now: now, timeSinceBoot: timeSinceBoot, bootSessionID: "boot-1"))
    }

    var now: Date { state.withLock { $0.now } }
    var timeSinceBoot: TimeInterval { state.withLock { $0.timeSinceBoot } }
    var bootSessionID: String { state.withLock { $0.bootSessionID } }

    func advance(by seconds: TimeInterval) {
        state.withLock {
            $0.now += seconds
            $0.timeSinceBoot += seconds
        }
    }

    func setWallTime(_ date: Date) {
        state.withLock { $0.now = date }
    }

    func reboot(after seconds: TimeInterval = 30) {
        state.withLock {
            $0.now += seconds
            $0.timeSinceBoot = 0
            $0.boots += 1
            $0.bootSessionID = "boot-\($0.boots)"
        }
    }
}

/// A SecureStore that keeps everything in a dictionary.
final class InMemorySecureStore: SecureStore {
    private let items = Mutex<[String: Data]>([:])

    func data(forKey key: String) throws -> Data? { items.withLock { $0[key] } }
    func set(_ data: Data, forKey key: String) throws { items.withLock { $0[key] = data } }
    func removeData(forKey key: String) throws { items.withLock { $0[key] = nil } }
}

/// A ScreenProvider that returns whatever screens the test gives it.
struct FakeScreenProvider: ScreenProvider {
    let screens: [ScreenInfo]
}
