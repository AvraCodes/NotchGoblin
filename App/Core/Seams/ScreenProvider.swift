// ScreenProvider.swift
//
// Big picture: the notch geometry (NotchGeometry, #7) needs to know each screen's size,
// whether it has a notch, and where the notch is. It reads plain ScreenInfo values from a
// ScreenProvider, so tests can describe a 14" or 16" MacBook, an external display or a
// screen with no notch without owning that hardware.
//
// Input:  NSScreen.screens (real) or fixtures (tests)
// Output: [ScreenInfo]

import AppKit

/// Everything NotchGoblin needs to know about one screen, as plain values.
struct ScreenInfo: Sendable, Equatable {
    /// CGDirectDisplayID: stable while the display stays connected.
    let displayID: UInt32
    /// The whole screen, in global screen coordinates (points, origin bottom-left).
    let frame: CGRect
    /// Height of the area the notch covers at the top (0 on screens with no notch).
    let topSafeAreaInset: CGFloat
    /// The menu bar areas left and right of the notch; nil on screens with no notch.
    let auxiliaryTopLeftArea: CGRect?
    let auxiliaryTopRightArea: CGRect?
    let backingScaleFactor: CGFloat
    let isBuiltIn: Bool

    var hasNotch: Bool { topSafeAreaInset > 0 }
}

protocol ScreenProvider: Sendable {
    @MainActor var screens: [ScreenInfo] { get }
}

/// The real provider: reads NSScreen on the main thread each time it is asked.
struct SystemScreenProvider: ScreenProvider {
    @MainActor var screens: [ScreenInfo] {
        NSScreen.screens.map(Self.info(for:))
    }

    @MainActor private static func info(for screen: NSScreen) -> ScreenInfo {
        let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber
        let displayID = number?.uint32Value ?? 0
        return ScreenInfo(
            displayID: displayID,
            frame: screen.frame,
            topSafeAreaInset: screen.safeAreaInsets.top,
            auxiliaryTopLeftArea: screen.auxiliaryTopLeftArea,
            auxiliaryTopRightArea: screen.auxiliaryTopRightArea,
            backingScaleFactor: screen.backingScaleFactor,
            isBuiltIn: CGDisplayIsBuiltin(displayID) != 0
        )
    }
}
