//
//  OnboardingScreenshotTests.swift
//  KontrolkaUITests
//
//  Projde onboarding jako uživatel a na každém kroku uloží snímek obrazovky
//  (podklady pro portfolio). Spouští se jen přes workflow Onboarding Screenshots,
//  který nastaví SCREENSHOT_DIR. Bez něj se test přeskočí.
//

import XCTest

final class OnboardingScreenshotTests: XCTestCase {

    private var dir: URL?

    override func setUpWithError() throws {
        continueAfterFailure = true
        guard let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("SCREENSHOT_DIR není nastavené, snímky se nedělají.")
        }
        dir = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: dir!, withIntermediateDirectories: true)
    }

    @MainActor
    func testOnboardingScreens() throws {
        let app = XCUIApplication()
        // Čistý start: onboarding se ukáže jen bez dokončeného příznaku
        app.launchArguments += ["-hasCompletedOnboarding", "NO"]
        app.launch()

        // 1. Uvítání
        XCTAssertTrue(app.buttons["Další"].waitForExistence(timeout: 15))
        sleep(1)
        shot("01-uvitani")
        app.buttons["Další"].tap()

        // 2. Hodnota: animace kamery do dashboardu, snímky v průběhu a na konci
        XCTAssertTrue(app.buttons["Pokračovat"].waitForExistence(timeout: 10))
        usleep(400_000); shot("02a-hodnota-zacatek")
        sleep(1); shot("02b-hodnota-prubeh")
        sleep(3); shot("02c-hodnota-konec")
        app.buttons["Pokračovat"].tap()

        // Systémový dotaz na notifikace
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allow = springboard.buttons.matching(NSPredicate(format: "label IN %@", ["Allow", "Povolit"])).firstMatch
        if allow.waitForExistence(timeout: 6) {
            sleep(1)
            shot("03-notifikace")
            allow.tap()
        }

        // 3. Profil
        let name = app.textFields["Zadej jméno"]
        if name.waitForExistence(timeout: 10) {
            sleep(1)
            shot("04-profil")
            name.tap()
            name.typeText("Tomáš")
            app.staticTexts["A ještě něco o tobě"].tap()
            sleep(1)
            shot("05-profil-vyplneny")
        }
        app.buttons["Pokračovat"].tap()

        // 4. První položka
        XCTAssertTrue(app.buttons["Zatím přeskočit"].waitForExistence(timeout: 10))
        sleep(1)
        shot("06-prvni-polozka")
        app.buttons["Zatím přeskočit"].tap()

        // Dashboard po dokončení
        sleep(2)
        shot("07-dashboard")
    }

    private func shot(_ name: String) {
        guard let dir else { return }
        let png = XCUIScreen.main.screenshot().pngRepresentation
        try? png.write(to: dir.appendingPathComponent("\(name).png"))
        let attachment = XCTAttachment(data: png, uniformTypeIdentifier: "public.png")
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
