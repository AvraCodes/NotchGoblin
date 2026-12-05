// Clock.swift
//
// Big picture: anything that depends on time (the 72-hour trial above all) asks a Clock
// instead of calling Date() directly. The trial clock needs three readings: wall time
// (which the user can change), time since boot (which they can't), and an ID for the
// current boot, so it can tell a reboot (time since boot starts again) from a clock change.
// Tests use a fake clock they can move forward and "reboot" (AppTests/Core/FakeClock.swift).
//
// Input:  the system clocks
// Output: now, timeSinceBoot, bootSessionID

import Foundation

protocol Clock: Sendable {
    /// Wall-clock time. The user can change it, so never trust it alone.
    var now: Date { get }
    /// Seconds since the Mac booted, including time asleep. Only moves forward until a reboot.
    var timeSinceBoot: TimeInterval { get }
    /// Different after every reboot, so a reset `timeSinceBoot` can be recognised.
    var bootSessionID: String { get }
}

/// The real clock, used by the running app.
struct SystemClock: Clock {
    var now: Date { Date() }

    // CLOCK_MONOTONIC on macOS keeps counting while the Mac sleeps, unlike
    // ProcessInfo.systemUptime, so a long sleep can't be used to stretch the trial.
    var timeSinceBoot: TimeInterval {
        TimeInterval(clock_gettime_nsec_np(CLOCK_MONOTONIC)) / 1_000_000_000
    }

    // kern.bootsessionuuid is a fresh UUID for every boot.
    var bootSessionID: String {
        var size = 0
        guard sysctlbyname("kern.bootsessionuuid", nil, &size, nil, 0) == 0, size > 0 else {
            return "unknown"
        }
        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname("kern.bootsessionuuid", &buffer, &size, nil, 0) == 0 else {
            return "unknown"
        }
        let bytes = buffer.prefix { $0 != 0 }.map { UInt8(bitPattern: $0) }
        return String(bytes: bytes, encoding: .utf8) ?? "unknown"
    }
}
