import XCTest

final class FitnessTrackerUITests: XCTestCase {
    private static let captureRequestFileURL = URL(fileURLWithPath: "/tmp/fitnesstracker-ui-proof/request.env")

    private enum CaptureScenario: String, CaseIterable {
        case home
        case templates
        case analytics
        case creationMode = "creation-mode"
        case workoutEditor = "workout-editor"

        var attachmentName: String {
            switch self {
            case .home:
                return "home"
            case .templates:
                return "templates-screen"
            case .analytics:
                return "analytics-empty"
            case .creationMode:
                return "creation-mode"
            case .workoutEditor:
                return "workout-editor"
            }
        }

        var seedsSampleData: Bool {
            switch self {
            case .home:
                return true
            case .templates, .analytics, .creationMode, .workoutEditor:
                return false
            }
        }
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testHomeEmptyStateAndTemplatesScreenOpen() throws {
        let app = launchApp()
        navigate(to: .templates, in: app)
        attachScreenshot(from: app, named: CaptureScenario.templates.attachmentName)
    }

    @MainActor
    func testCreateFlowOpensModeAndTypeSelection() throws {
        let app = launchApp()
        navigate(to: .workoutEditor, in: app)
        attachScreenshot(from: app, named: CaptureScenario.workoutEditor.attachmentName)
    }

    @MainActor
    func testAnalyticsEmptyStateRenders() throws {
        let app = launchApp()
        navigate(to: .analytics, in: app)
        attachScreenshot(from: app, named: CaptureScenario.analytics.attachmentName)
    }

    @MainActor
    func testPluginRequestedScenarioCapture() throws {
        guard let request = captureRequest() else {
            throw XCTSkip("UI proof capture scenario not requested.")
        }

        guard let scenario = CaptureScenario(rawValue: request.scenarioName) else {
            XCTFail("Unsupported capture scenario '\(request.scenarioName)'. Supported scenarios: \(CaptureScenario.allCases.map(\.rawValue).joined(separator: ", "))")
            return
        }

        let app = launchApp(seedSampleData: scenario.seedsSampleData)
        navigate(to: scenario, in: app)
        let attachmentName = request.screenshotName ?? scenario.attachmentName
        attachScreenshot(from: app, named: attachmentName)
    }

    private func launchApp(seedSampleData: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["UITEST_MODE", "UITEST_RESET_DATA"]

        if seedSampleData {
            app.launchArguments.append("UITEST_SEED_SAMPLE_DATA")
        }

        app.launch()
        return app
    }

    @MainActor
    private func navigate(to scenario: CaptureScenario, in app: XCUIApplication) {
        waitForHomeScreen(in: app)

        switch scenario {
        case .home:
            app.swipeUp()
            app.swipeUp()
            app.swipeUp()
            app.swipeUp()
            return
        case .templates:
            let templatesTabButton = app.tabBars.buttons["Şablonlar"]

            if templatesTabButton.waitForExistence(timeout: 2) {
                templatesTabButton.tap()
            } else {
                app.buttons["Şablonları Düzenle"].tap()
            }
            XCTAssertTrue(app.navigationBars["Şablonlar"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.staticTexts["İtiş"].waitForExistence(timeout: 5))
        case .analytics:
            app.tabBars.buttons["Analizler"].tap()
            XCTAssertTrue(app.segmentedControls.buttons["Tüm"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.segmentedControls.buttons["Haftalık"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.segmentedControls.buttons["Aylık"].waitForExistence(timeout: 5))
        case .creationMode:
            app.buttons["Yeni antrenman başlat"].tap()
            XCTAssertTrue(app.navigationBars["Yeni Antrenman"].waitForExistence(timeout: 5))
        case .workoutEditor:
            app.buttons["Yeni antrenman başlat"].tap()
            XCTAssertTrue(app.navigationBars["Yeni Antrenman"].waitForExistence(timeout: 5))
            app.buttons["creation.mode.quickAdd"].tap()
            XCTAssertTrue(app.staticTexts["Antrenman türü seç"].waitForExistence(timeout: 5))
            app.buttons["creation.type.push"].tap()
            XCTAssertTrue(app.navigationBars["İtiş"].waitForExistence(timeout: 5))
        }
    }

    @MainActor
    private func waitForHomeScreen(in app: XCUIApplication) {
        XCTAssertTrue(app.navigationBars["Ana Sayfa"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Son Antrenmanlar"].waitForExistence(timeout: 5))
    }

    private func attachScreenshot(from app: XCUIApplication, named name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func captureRequest() -> (scenarioName: String, screenshotName: String?)? {
        if let scenarioName = ProcessInfo.processInfo.environment["UITEST_CAPTURE_SCENARIO"] {
            return (scenarioName, ProcessInfo.processInfo.environment["UITEST_SCREENSHOT_NAME"])
        }

        guard
            let contents = try? String(contentsOf: Self.captureRequestFileURL, encoding: .utf8),
            !contents.isEmpty
        else {
            return nil
        }

        var values: [String: String] = [:]
        contents
            .split(whereSeparator: \.isNewline)
            .forEach { line in
                let parts = line.split(separator: "=", maxSplits: 1).map(String.init)
                guard parts.count == 2 else { return }
                values[parts[0]] = parts[1]
            }

        guard let scenarioName = values["SCENARIO"] else {
            return nil
        }

        return (scenarioName, values["SCREENSHOT_NAME"])
    }
}
