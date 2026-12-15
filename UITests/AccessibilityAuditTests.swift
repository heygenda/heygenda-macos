import XCTest

/// Automated accessibility audits (FEATURE-MAP SET-ACC-01, BL-070; AL1-SPEC-0014 UI quality gate "accessibility"):
/// `performAccessibilityAudit()` with every audit type on the main window in To-do (My Day, Planned) and Settings
/// (Features, Account, About), in the light and the dark theme, on the synthetic fixtures (HEYGENDA_FIXTURES=1: fixed
/// clock, temporary data, in-memory secrets). The issues of each screen are collected and reported in one failure per
/// test, so a CI run names all of them at once (screen, audit type, element).
final class AccessibilityAuditTests: XCTestCase {
    struct Screen {
        let name: String
        let env: [String: String]
        /// An element that shows the screen is ready to audit.
        let ready: (XCUIApplication) -> XCUIElement
    }

    static let todo: [Screen] = [
        Screen(name: "my-day", env: ["HEYGENDA_MODULE": "todo", "HEYGENDA_SELECT": "My Day"]) { $0.taskCard("Send the workshop agenda") },
        Screen(name: "planned", env: ["HEYGENDA_MODULE": "todo", "HEYGENDA_SELECT": "Planned"]) { $0.buttons["Previous month"] },
    ]
    static let settings: [Screen] = [
        Screen(name: "features", env: ["HEYGENDA_MODULE": "todo", "HEYGENDA_SETTINGS": "features"]) { $0.descendants(matching: .any)["FeatureMail"] },
        Screen(name: "account", env: ["HEYGENDA_MODULE": "todo", "HEYGENDA_SETTINGS": "account"]) { $0.descendants(matching: .any)["settings-page-Account & Cloud"] },
        Screen(name: "about", env: ["HEYGENDA_MODULE": "todo", "HEYGENDA_SETTINGS": "about"]) { $0.descendants(matching: .any)["settings-page-About"] },
    ]

    static func typeName(_ t: XCUIAccessibilityAuditType) -> String {
        let names: [(XCUIAccessibilityAuditType, String)] = [(.contrast, "contrast"), (.elementDetection, "detection"), (.hitRegion, "hitRegion"),
                                                             (.sufficientElementDescription, "description"), (.parentChild, "parentChild"), (.action, "action")]
        return names.first { t.contains($0.0) }?.1 ?? "type\(t.rawValue)"
    }

    /// Short: the label, else the value, else type and frame (an element without either is found by its frame).
    static func describe(_ el: XCUIElement?) -> String {
        guard let el else { return "-" }
        if !el.label.isEmpty { return "'\(el.label)'" }
        if let v = el.value as? String, !v.isEmpty { return "v'\(v)'" }
        let f = el.frame
        return "t\(el.elementType.rawValue)@\(Int(f.minX)),\(Int(f.minY)),\(Int(f.width))x\(Int(f.height))"
    }

    /// The standard close, minimise and zoom buttons: the top-left corner of the window (left 90 pt, top 32 pt).
    static func isWindowButtonsArea(_ f: CGRect, in app: XCUIApplication) -> Bool {
        let w = app.windows.firstMatch.frame
        return f.minX >= w.minX && f.maxX <= w.minX + 90 && f.minY >= w.minY && f.maxY <= w.minY + 32
    }

    override func setUp() { continueAfterFailure = true }

    func testAccessibilityAuditTodoLight() throws { try audit(Self.todo, theme: "light") }
    func testAccessibilityAuditTodoDark() throws { try audit(Self.todo, theme: "dark") }
    func testAccessibilityAuditSettingsLight() throws { try audit(Self.settings, theme: "light") }
    func testAccessibilityAuditSettingsDark() throws { try audit(Self.settings, theme: "dark") }

    func audit(_ screens: [Screen], theme: String) throws {
        var issues: [String] = []
        for screen in screens {
            let app = XCUIApplication()
            app.launchEnvironment["HEYGENDA_FIXTURES"] = "1"
            app.launchEnvironment["HEYGENDA_THEME"] = theme
            screen.env.forEach { app.launchEnvironment[$0] = $1 }
            app.launch()
            XCTAssertTrue(screen.ready(app).waitForExistence(timeout: 30), "\(theme)/\(screen.name) is shown")
            Thread.sleep(forTimeInterval: 1) // let animations and the first layout settle before auditing
            // .all: every audit type macOS offers (contrast, element detection, hit region, element description,
            // parent/child, action). No type is excluded.
            try app.performAccessibilityAudit(for: .all) { issue in
                // Two elements AppKit creates for the window, not the app, are excluded by identity: the Touch Bar
                // element (no description; the app defines no Touch Bar) and the title-bar group of the standard window
                // buttons (parent/child mismatch).
                if let el = issue.element {
                    if el.elementType == .touchBar && issue.auditType == .sufficientElementDescription { return true }
                    if issue.auditType == .parentChild && el.elementType == .group && Self.isWindowButtonsArea(el.frame, in: app) { return true }
                }
                // Then the exact exclusions with their reasons (AccessibilityAuditExclusions.swift); nothing broader.
                let element = Self.describe(issue.element)
                if Self.exclusions.contains(where: { $0.matches(screen.name, issue, element) }) { return true }
                let line = "\(screen.name) \(Self.typeName(issue.auditType)): \(issue.compactDescription) \(Self.describe(issue.element))"
                if !issues.contains(line) { issues.append(line) }
                return true // reported below, together with the other issues of these screens
            }
            app.terminate()
        }
        XCTAssertTrue(issues.isEmpty, "\(theme): \(issues.count) accessibility issue(s): " + issues.joined(separator: " | "))
    }
}
