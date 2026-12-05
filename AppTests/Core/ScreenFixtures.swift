// ScreenFixtures.swift
//
// Big picture: plain descriptions of the screens NotchGoblin must handle, so tests can run
// on any Mac. Values are what NSScreen reports in points at the default "Looks like"
// setting. The 13.6" Air is measured; VERIFY the 14" and 16" MacBook Pro values on real
// hardware in spike S1 (#9) and update them.

import CoreGraphics

@testable import NotchGoblin

enum ScreenFixtures {
    /// 13.6" MacBook Air (M2, Mac14,2) at default scaling. MEASURED from NSScreen on Avra's
    /// Mac on 2026-12-05, so these numbers are real, not estimates.
    static let macBookAir13 = ScreenInfo(
        displayID: 1,
        frame: CGRect(x: 0, y: 0, width: 1470, height: 956),
        topSafeAreaInset: 32,
        auxiliaryTopLeftArea: CGRect(x: 0, y: 924, width: 645.5, height: 32),
        auxiliaryTopRightArea: CGRect(x: 824.5, y: 924, width: 645.5, height: 32),
        backingScaleFactor: 2,
        isBuiltIn: true
    )

    /// 14" MacBook Pro, default scaling 1512 × 982, notch 32 pt tall.
    static let macBookPro14 = ScreenInfo(
        displayID: 1,
        frame: CGRect(x: 0, y: 0, width: 1512, height: 982),
        topSafeAreaInset: 32,
        auxiliaryTopLeftArea: CGRect(x: 0, y: 950, width: 661, height: 32),
        auxiliaryTopRightArea: CGRect(x: 851, y: 950, width: 661, height: 32),
        backingScaleFactor: 2,
        isBuiltIn: true
    )

    /// 16" MacBook Pro, default scaling 1728 × 1117, notch 32 pt tall.
    static let macBookPro16 = ScreenInfo(
        displayID: 1,
        frame: CGRect(x: 0, y: 0, width: 1728, height: 1117),
        topSafeAreaInset: 32,
        auxiliaryTopLeftArea: CGRect(x: 0, y: 1085, width: 769, height: 32),
        auxiliaryTopRightArea: CGRect(x: 959, y: 1085, width: 769, height: 32),
        backingScaleFactor: 2,
        isBuiltIn: true
    )

    /// A 27" external display placed above the laptop: no notch.
    static let external27 = ScreenInfo(
        displayID: 2,
        frame: CGRect(x: -192, y: 982, width: 2560, height: 1440),
        topSafeAreaInset: 0,
        auxiliaryTopLeftArea: nil,
        auxiliaryTopRightArea: nil,
        backingScaleFactor: 1,
        isBuiltIn: false
    )

    /// A MacBook Air (M1) built-in screen: no notch.
    static let noNotchBuiltIn = ScreenInfo(
        displayID: 3,
        frame: CGRect(x: 0, y: 0, width: 1440, height: 900),
        topSafeAreaInset: 0,
        auxiliaryTopLeftArea: nil,
        auxiliaryTopRightArea: nil,
        backingScaleFactor: 2,
        isBuiltIn: true
    )
}
