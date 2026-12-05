// SessionEventSource.swift
//
// Big picture: turns the system's sleep, wake, lock, unlock and display-change
// notifications into SessionEvent values for SessionState. This is the only file that
// listens to those notifications, so tests can skip it and script the events instead.
//
// Input:  NSWorkspace and distributed notifications
// Output: SessionState.handle(_:)

import AppKit

@MainActor
final class SessionEventSource {
    private var observers: [(NotificationCenter, NSObjectProtocol)] = []

    // Each system notification and the event it becomes. Lock and unlock are only sent as
    // distributed notifications; sleep and wake come from NSWorkspace.
    private static let workspaceEvents: [(Notification.Name, SessionEvent)] = [
        (NSWorkspace.willSleepNotification, .willSleep),
        (NSWorkspace.didWakeNotification, .didWake),
    ]
    private static let distributedEvents: [(Notification.Name, SessionEvent)] = [
        (Notification.Name("com.apple.screenIsLocked"), .screenLocked),
        (Notification.Name("com.apple.screenIsUnlocked"), .screenUnlocked),
    ]

    /// Starts forwarding events to `state` until this object is released.
    func start(forwardingTo state: SessionState) {
        let workspace = NSWorkspace.shared.notificationCenter
        let distributed = DistributedNotificationCenter.default()
        for (name, event) in Self.workspaceEvents {
            observe(name, on: workspace, event: event, state: state)
        }
        for (name, event) in Self.distributedEvents {
            observe(name, on: distributed, event: event, state: state)
        }
        observe(
            NSApplication.didChangeScreenParametersNotification, on: .default,
            event: .screensChanged, state: state)
    }

    private func observe(
        _ name: Notification.Name, on center: NotificationCenter, event: SessionEvent,
        state: SessionState
    ) {
        let token = center.addObserver(forName: name, object: nil, queue: .main) { [weak state] _ in
            MainActor.assumeIsolated { state?.handle(event) }
        }
        observers.append((center, token))
    }

    isolated deinit {
        for (center, token) in observers { center.removeObserver(token) }
    }
}
