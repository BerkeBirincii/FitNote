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
    func testAnalyticsEmptyStateCTAOpensCreationFlow() throws {
        let app = launchApp()
        navigate(to: .analytics, in: app)

        let emptyStateTitle = app.staticTexts["Gösterilecek veri yok"]
        XCTAssertTrue(emptyStateTitle.waitForExistence(timeout: 5))

        let startWorkoutButton = app.buttons["Yeni antrenman başlat"]
        XCTAssertTrue(startWorkoutButton.waitForExistence(timeout: 5))
        startWorkoutButton.tap()

        XCTAssertTrue(app.navigationBars["Yeni Antrenman"].waitForExistence(timeout: 5))
        attachScreenshot(from: app, named: "analytics-empty-cta")
    }

    @MainActor
    func testDraftIsRestoredAfterSaveAndClose() throws {
        let app = launchApp()
        waitForHomeScreen(in: app)

        app.buttons["Yeni antrenman başlat"].tap()
        XCTAssertTrue(app.navigationBars["Yeni Antrenman"].waitForExistence(timeout: 5))

        app.buttons["creation.mode.manualAdd"].tap()
        XCTAssertTrue(app.staticTexts["Antrenman türü seç"].waitForExistence(timeout: 5))

        app.buttons["creation.type.push"].tap()
        XCTAssertTrue(app.navigationBars["İtiş"].waitForExistence(timeout: 5))

        let addExerciseButton = app.buttons["editor.addExercise"]
        XCTAssertTrue(addExerciseButton.waitForExistence(timeout: 5))
        addExerciseButton.tap()

        let draftExerciseName = "Codex Draft Move"
        let nameField = app.textFields["exercise.name.0"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText(draftExerciseName)
        app.toolbars.buttons["Bitti"].tap()

        let closeButton = app.buttons["creation.close"]
        XCTAssertTrue(closeButton.waitForExistence(timeout: 5))
        closeButton.tap()
        let saveDraftButton = app.buttons["Taslağı Sakla ve Kapat"]
        XCTAssertTrue(saveDraftButton.waitForExistence(timeout: 5))
        saveDraftButton.tap()

        waitForHomeScreen(in: app)

        app.buttons["Yeni antrenman başlat"].tap()
        XCTAssertTrue(app.navigationBars["İtiş"].waitForExistence(timeout: 5))

        let restoredNameField = app.textFields["exercise.name.0"]

        XCTAssertTrue(restoredNameField.waitForExistence(timeout: 5))
        XCTAssertEqual(restoredNameField.value as? String, draftExerciseName)

        attachScreenshot(from: app, named: "draft-restored")
    }

    @MainActor
    func testEditorDateChangeAppearsInPreview() throws {
        let app = launchApp()
        waitForHomeScreen(in: app)

        app.buttons["Yeni antrenman başlat"].tap()
        XCTAssertTrue(app.navigationBars["Yeni Antrenman"].waitForExistence(timeout: 5))

        app.buttons["creation.mode.manualAdd"].tap()
        XCTAssertTrue(app.staticTexts["Antrenman türü seç"].waitForExistence(timeout: 5))

        app.buttons["creation.type.push"].tap()
        XCTAssertTrue(app.navigationBars["İtiş"].waitForExistence(timeout: 5))

        let expectedDate = Calendar(identifier: .gregorian).date(byAdding: .day, value: -1, to: Date()) ?? Date()
        let expectedDateText = turkishMediumDate(expectedDate)

        let changeDateButton = app.buttons["editor.changeDate"]
        XCTAssertTrue(changeDateButton.waitForExistence(timeout: 5))
        changeDateButton.tap()

        let dateCalendar = app.otherElements["editor.dateCalendar"]
        XCTAssertTrue(dateCalendar.waitForExistence(timeout: 5))

        let expectedDay = String(Calendar(identifier: .gregorian).component(.day, from: expectedDate))
        let dayButton = dateCalendar.buttons[expectedDay]
        XCTAssertTrue(dayButton.waitForExistence(timeout: 5))
        dayButton.tap()

        let calendarDismissed = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "exists == false"),
            object: dateCalendar
        )
        XCTAssertEqual(XCTWaiter().wait(for: [calendarDismissed], timeout: 5), .completed)

        let dateSummary = app.staticTexts["editor.dateSummary"]
        XCTAssertTrue(dateSummary.waitForExistence(timeout: 5))
        XCTAssertEqual(dateSummary.label, expectedDateText)

        let addExerciseButton = app.buttons["editor.addExercise"]
        XCTAssertTrue(addExerciseButton.waitForExistence(timeout: 5))
        addExerciseButton.tap()

        let nameField = app.textFields["exercise.name.0"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Bench Press")
        app.toolbars.buttons["Bitti"].tap()

        let weightField = app.textFields["exercise.weight.0"]
        XCTAssertTrue(weightField.waitForExistence(timeout: 5))
        weightField.tap()
        weightField.typeText("20")
        app.toolbars.buttons["Bitti"].tap()

        let previewButton = app.buttons["editor.primaryAction"]
        scrollUntilVisible(previewButton, in: app)
        XCTAssertTrue(previewButton.waitForExistence(timeout: 5))
        previewButton.tap()

        XCTAssertTrue(app.navigationBars["Önizleme"].waitForExistence(timeout: 5))
        let previewDate = app.staticTexts["creation.preview.date"]
        XCTAssertTrue(previewDate.waitForExistence(timeout: 5))
        XCTAssertEqual(previewDate.label, expectedDateText)

        attachScreenshot(from: app, named: "editor-date-preview")
    }

    @MainActor
    func testWorkoutDetailEditShowsDateCalendar() throws {
        let app = launchApp(seedSampleData: true)
        waitForHomeScreen(in: app)

        let todayWorkoutButton = app.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@", localizedShortDate(Date()))
        ).firstMatch

        XCTAssertTrue(todayWorkoutButton.waitForExistence(timeout: 5))
        todayWorkoutButton.tap()
        XCTAssertTrue(app.navigationBars["Antrenman Detayı"].waitForExistence(timeout: 5))

        let editButton = app.buttons["Düzenle"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 5))
        editButton.tap()

        let changeDateButton = app.buttons["editor.changeDate"]
        let dateSummary = app.staticTexts["editor.dateSummary"]

        XCTAssertTrue(changeDateButton.waitForExistence(timeout: 5))
        XCTAssertTrue(dateSummary.waitForExistence(timeout: 5))
        changeDateButton.tap()

        let dateCalendar = app.otherElements["editor.dateCalendar"]
        XCTAssertTrue(dateCalendar.waitForExistence(timeout: 5))

        attachScreenshot(from: app, named: "workout-detail-date-calendar")
    }

    @MainActor
    func testAppLaunchRecoversFromCorruptedStore() throws {
        let app = launchApp(extraLaunchArguments: ["UITEST_FORCE_STORE_RECOVERY"])
        waitForHomeScreen(in: app)

        let launchNotice = app.staticTexts["app.launchNotice"]
        XCTAssertTrue(launchNotice.waitForExistence(timeout: 5))
        XCTAssertEqual(
            launchNotice.label,
            "Yerel veri dosyası açılamadı. Uygulama temiz veriyle açıldı; eski dosya güvenliğe alındı."
        )

        attachScreenshot(from: app, named: "app-launch-recovery")
    }

    @MainActor
    func testSettingsBackupPreparationShowsShareAction() throws {
        let app = launchApp(seedSampleData: true)
        waitForHomeScreen(in: app)

        let settingsButton = app.buttons["home.openSettings"]
        XCTAssertTrue(settingsButton.waitForExistence(timeout: 5))
        settingsButton.tap()

        XCTAssertTrue(app.navigationBars["Ayarlar"].waitForExistence(timeout: 5))

        let prepareBackupButton = app.buttons["settings.prepareBackup"]
        XCTAssertTrue(prepareBackupButton.waitForExistence(timeout: 5))
        prepareBackupButton.tap()

        let backupReadyTitle = app.staticTexts["Yedek dosyası hazır"]
        XCTAssertTrue(backupReadyTitle.waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Yedeği Paylaş"].waitForExistence(timeout: 5))

        attachScreenshot(from: app, named: "settings-backup-ready")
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

    private func launchApp(seedSampleData: Bool = false, extraLaunchArguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["UITEST_MODE", "UITEST_RESET_DATA"]

        if seedSampleData {
            app.launchArguments.append("UITEST_SEED_SAMPLE_DATA")
        }

        app.launchArguments.append(contentsOf: extraLaunchArguments)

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

    @MainActor
    private func scrollUntilVisible(_ element: XCUIElement, in app: XCUIApplication, maxSwipes: Int = 6) {
        for _ in 0..<maxSwipes {
            if element.exists {
                return
            }

            app.swipeUp()
        }
    }

    private func localizedShortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    private func turkishMediumDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateStyle = .medium
        return formatter.string(from: date)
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
