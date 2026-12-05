// NotchGeometryTests.swift
//
// Big picture: NotchGeometry must put the shape exactly over the hardware notch on 14" and
// 16" MacBook Pros, and fall back to a centred island on screens without one. Fixtures
// live in AppTests/Core/ScreenFixtures.swift.

import CoreGraphics
import Testing

@testable import NotchGoblin

struct NotchGeometryTests {
    // Real numbers measured from a 13.6" MacBook Air: the notch is 179 pt wide, 32 pt tall.
    @Test func measuredMacBookAirNotchMatchesTheHardware() {
        let shape = NotchGeometry.shape(for: ScreenFixtures.macBookAir13)
        #expect(shape.kind == .notch)
        #expect(shape.rect == CGRect(x: 645.5, y: 924, width: 179, height: 32))
    }

    @Test func fourteenInchNotchSitsBetweenTheMenuBarAreas() {
        let shape = NotchGeometry.shape(for: ScreenFixtures.macBookPro14)
        #expect(shape.kind == .notch)
        #expect(shape.rect == CGRect(x: 661, y: 950, width: 190, height: 32))
        #expect(shape.hotZone == shape.rect)
    }

    @Test func sixteenInchNotchSitsBetweenTheMenuBarAreas() {
        let shape = NotchGeometry.shape(for: ScreenFixtures.macBookPro16)
        #expect(shape.kind == .notch)
        #expect(shape.rect == CGRect(x: 769, y: 1085, width: 190, height: 32))
    }

    @Test func externalDisplayGetsACentredIslandInItsOwnCoordinates() {
        let screen = ScreenFixtures.external27
        let shape = NotchGeometry.shape(for: screen)
        #expect(shape.kind == .island)
        #expect(shape.rect.midX == screen.frame.midX)
        #expect(shape.rect.maxY == screen.frame.maxY)
    }

    @Test func noNotchScreenGetsAnIslandWithAThinTopHotZone() {
        let screen = ScreenFixtures.noNotchBuiltIn
        let shape = NotchGeometry.shape(for: screen)
        #expect(shape.kind == .island)
        #expect(shape.rect == CGRect(x: 625, y: 868, width: 190, height: 32))
        #expect(shape.hotZone == CGRect(x: 625, y: 896, width: 190, height: 4))
    }

    @Test func forceIslandOverridesARealNotch() {
        let shape = NotchGeometry.shape(for: ScreenFixtures.macBookPro14, forceIsland: true)
        #expect(shape.kind == .island)
        #expect(NotchGeometry.notchRect(for: ScreenFixtures.macBookPro14) != nil)
    }

    @Test func overlappingMenuBarAreasMeanNoNotch() {
        let base = ScreenFixtures.macBookPro14
        let broken = ScreenInfo(
            displayID: base.displayID, frame: base.frame, topSafeAreaInset: 32,
            auxiliaryTopLeftArea: CGRect(x: 0, y: 950, width: 900, height: 32),
            auxiliaryTopRightArea: base.auxiliaryTopRightArea,
            backingScaleFactor: 2, isBuiltIn: true)
        #expect(NotchGeometry.notchRect(for: broken) == nil)
        #expect(NotchGeometry.shape(for: broken).kind == .island)
    }
}
