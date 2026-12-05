// LaunchSmokeTests.swift
//
// Big picture: the first test, so `make test` has something to run before the test seams
// land (#6). It proves the test bundle builds against the app and that Info.plist marks
// the app as an agent app (no Dock icon).

import Foundation
import Testing

@testable import NotchGoblin

struct LaunchSmokeTests {
    @Test func appIsAnAgentAppWithNoDockIcon() {
        let isAgent = Bundle.main.object(forInfoDictionaryKey: "LSUIElement") as? Bool
        #expect(isAgent == true)
    }
}
