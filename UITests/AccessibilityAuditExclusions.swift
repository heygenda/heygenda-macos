import XCTest

/// Exact exclusions of the Mac accessibility audit (owner decision 2026-12-15, SET-ACC-01). Each entry matches one
/// finding: screen, audit type and element (label 'x', value v'x', or role and frame t<type>@x,y,wxh on the CI display;
/// "-" with the audit's description when the audit gives no element). A new element with the same problem still fails.
struct AuditExclusion {
    let screen: String
    let type: XCUIAccessibilityAuditType
    let element: String
    var description: String? = nil
    let reason: String

    func matches(_ screen: String, _ issue: XCUIAccessibilityAuditIssue, _ element: String) -> Bool {
        self.screen == screen && type == issue.auditType && self.element == element
            && (description == nil || description == issue.compactDescription)
    }
}

extension AccessibilityAuditTests {
    static func drawn(_ screen: String, _ type: XCUIAccessibilityAuditType, _ element: String, _ what: String,
                      description: String? = nil) -> AuditExclusion {
        AuditExclusion(screen: screen, type: type, element: element, description: description,
                       reason: "system-drawn (SwiftUI/AppKit): " + what)
    }

    static func contrast(_ screen: String, _ element: String, _ tokens: String) -> AuditExclusion {
        AuditExclusion(screen: screen, type: .contrast, element: element,
                       reason: "contrast: false reading, tokens pass (\(tokens)), see strategy DOCUMENTATION_GAPS")
    }

    static let todoScreens = ["my-day", "planned"]
    static let settingsScreens = ["features", "account", "about"]

    static let exclusions: [AuditExclusion] = everyScreen + todoPanes + settingsColumns + single + weekdays + settingsTexts

    // Containers SwiftUI and AppKit create around our views; a name set on the views inside does not reach them.
    static let everyScreen: [AuditExclusion] = (todoScreens + settingsScreens).flatMap { s -> [AuditExclusion] in [
            drawn(s, .sufficientElementDescription, "t3@0,25,1024x681", "the window's hosting view"),
            contrast(s, "v'Development version'", "accent on selected 4.6:1 light, 5.1:1 dark"),
            contrast(s, "v'Sync: On this device'", "text-muted on chrome 5.4:1 light, 9.1:1 dark"),
        ] }
    static let todoPanes: [AuditExclusion] = todoScreens.flatMap { s -> [AuditExclusion] in [
            drawn(s, .sufficientElementDescription, "t3@10,117,324x579", "HSplitView pane hosting the sidebar"),
            drawn(s, .sufficientElementDescription, "t3@335,117,679x579", "HSplitView pane hosting the task list"),
            drawn(s, .sufficientElementDescription, "t3@24,254,304x24", "sidebar List section-header row (My lists)"),
            drawn(s, .sufficientElementDescription, "t3@24,519,304x19", "sidebar List section-header row (Shared lists)"),
        ] }
    static let settingsColumns: [AuditExclusion] = settingsScreens.flatMap { s -> [AuditExclusion] in [
            drawn(s, .sufficientElementDescription, "t3@10,127,230x569", "NavigationSplitView sidebar column"),
            drawn(s, .sufficientElementDescription, "t3@241,127,773x569", "NavigationSplitView detail column"),
        ] }
    static let single: [AuditExclusion] = [
            // Native menu pickers: the pop-up AppKit draws offers its menu but no press action.
            drawn("my-day", .action, "'Sort'", "menu-style Picker pop-up without a press action"),
            drawn("planned", .action, "'Filter by list'", "menu-style Picker pop-up without a press action"),
            drawn("planned", .action, "'Filter by tag'", "menu-style Picker pop-up without a press action"),
            drawn("my-day", .parentChild, "-", "parent/child mismatch reported without an element",
                  description: "Parent/Child mismatch"),
            drawn("account", .contrast, "v'Email address'", "text field placeholder color"),

            contrast("my-day", "v'3 open'", "text-muted on panel 5.8:1 light, 7.9:1 dark"),
            contrast("my-day", "v'Monday, November 23'", "text-muted on panel 5.8:1 light, 7.9:1 dark"),
            contrast("planned", "v'· Today'", "accent on panel 5.6:1 light, 8.4:1 dark"),
        ]
    static let weekdays: [AuditExclusion] = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"].map {
            contrast("planned", "v'\($0)'", "text-muted on panel 5.8:1 light, 7.9:1 dark") // the month's weekday row
        }
    static let settingsTexts: [AuditExclusion] = [
            contrast("features", "v'Choose which tools are available on this Mac. Your choice stays on this Mac and is not synced.'",
                     "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("features", "v'To-do'", "text on raised 10.9:1 light, 11.1:1 dark"),
            contrast("features", "v'Mail'", "text on raised 10.9:1 light, 11.1:1 dark"),
            contrast("features", "v'Notes'", "text on raised 10.9:1 light, 11.1:1 dark"),
            contrast("features", "v'Organize your tasks, lists and daily plans.'", "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("features", "v'Manage your email from Todelora. Email is not available on the Mac yet: Mail shows a page that says so.'",
                     "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("features", "v'Create and organize standalone notes.'", "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("account", "v'Todelora works fully on this device. Sign in to sync with your other devices and to use Plan for me. There is no password: we email you a 6-digit code.'",
                     "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("account", "v'By continuing you agree to the Terms of Service and acknowledge the Privacy Policy.'",
                     "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("account", "v'Development build: connects to the Todelora Dev cloud only.'", "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("about", "v'Development and test version'", "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("about", "v'Version'", "text on raised 10.9:1 light, 11.1:1 dark"),
            contrast("about", "v'Environment'", "text on raised 10.9:1 light, 11.1:1 dark"),
            contrast("about", "v'0.1.0'", "text-muted on raised 5.2:1 light, 6.9:1 dark"),
            contrast("about", "v'dev'", "text-muted on raised 5.2:1 light, 6.9:1 dark"),
        ]
}
