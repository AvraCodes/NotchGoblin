// NotchGeometry.swift
//
// Big picture: before NotchGoblin can draw anything, it must know where the notch is on
// each screen, or, on a screen without one, where the island goes. This is a pure function
// of ScreenInfo: no AppKit calls, no side effects, so it is fully covered by unit tests with
// screen fixtures. NotchController (M1) asks it for the shape and the hover hot zone.
//
// The notch is the gap between the two menu bar areas macOS reports either side of it
// (auxiliaryTopLeftArea / auxiliaryTopRightArea), as tall as the top safe-area inset. A
// screen without that gap gets an island: a pill centred at the top edge. Island sizes are
// parameters because the real numbers come from the design spec (notch-and-island.md, M1).
//
// Input:  ScreenInfo (from ScreenProvider), island size, settings
// Output: NotchShape: where the closed shape sits and where hovering should open it

import CoreGraphics

/// Where the closed notch or island sits on one screen, in global screen coordinates.
struct NotchShape: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case notch
        case island
    }

    let kind: Kind
    /// The closed shape: the hardware notch, or the island pill.
    let rect: CGRect
    /// Where the pointer opens the shelf. For the notch it is the notch itself; for the
    /// island it is a thin strip at the very top, so it never covers app menus.
    let hotZone: CGRect
}

enum NotchGeometry {
    /// Size of the closed island pill and how tall its hover strip is. Placeholders until
    /// the M1 design spec sets them.
    struct IslandMetrics: Equatable, Sendable {
        var size = CGSize(width: 190, height: 32)
        var hotZoneHeight: CGFloat = 4
    }

    /// The shape for `screen`. With `forceIsland` (a setting, and how island mode is tested
    /// on a notched MacBook) a notched screen gets an island too.
    static func shape(
        for screen: ScreenInfo, island: IslandMetrics = IslandMetrics(), forceIsland: Bool = false
    ) -> NotchShape {
        if !forceIsland, let notch = notchRect(for: screen) {
            return NotchShape(kind: .notch, rect: notch, hotZone: notch)
        }
        return islandShape(for: screen, metrics: island)
    }

    /// The hardware notch rectangle, or nil when the screen has none (or reports a gap that
    /// makes no sense, which we treat as "no notch" rather than drawing in the wrong place).
    static func notchRect(for screen: ScreenInfo) -> CGRect? {
        guard screen.hasNotch,
            let left = screen.auxiliaryTopLeftArea,
            let right = screen.auxiliaryTopRightArea,
            right.minX > left.maxX
        else { return nil }
        let height = screen.topSafeAreaInset
        return CGRect(
            x: left.maxX, y: screen.frame.maxY - height, width: right.minX - left.maxX, height: height)
    }

    // The island hangs from the top edge, centred, with a thin hover strip above it that
    // touches the very top of the screen.
    private static func islandShape(for screen: ScreenInfo, metrics: IslandMetrics) -> NotchShape {
        let frame = screen.frame
        let pill = CGRect(
            x: frame.midX - metrics.size.width / 2, y: frame.maxY - metrics.size.height,
            width: metrics.size.width, height: metrics.size.height)
        let hotZone = CGRect(
            x: pill.minX, y: frame.maxY - metrics.hotZoneHeight,
            width: pill.width, height: metrics.hotZoneHeight)
        return NotchShape(kind: .island, rect: pill, hotZone: hotZone)
    }
}
