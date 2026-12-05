// NotchGoblinApp.swift
//
// Big picture: the app's entry point. NotchGoblin is an agent app: it has no Dock icon and
// no main window (LSUIElement in Info.plist). For M0 it only shows a menu bar item so you
// can see it is running and quit it. The notch panel arrives in M1 (NotchController).
// At launch it builds the live AppEnvironment: the one place the real seams are chosen.
//
// Input:  app launch
// Output: the live AppEnvironment, and a menu bar extra with a Quit item

import SwiftUI

@main
struct NotchGoblinApp: App {
    // The real clock, Keychain, screens and session events, created once for the app's life.
    // Unused until M1's NotchController reads it.
    private let live = AppEnvironment.live()

    var body: some Scene {
        // A temporary way in and out while there is no notch panel yet. It goes away (or
        // moves into Settings) once the shelf exists.
        MenuBarExtra("NotchGoblin", systemImage: "sparkles") {
            Button("Quit NotchGoblin") {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}
