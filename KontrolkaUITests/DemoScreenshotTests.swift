//
//  DemoScreenshotTests.swift
//  KontrolkaUITests
//
//  Spustí aplikaci s ukázkovými daty (`-demoData`) a nafotí hlavní obrazovky
//  včetně spodní lišty (podklady pro portfolio). Spouští se jen přes workflow
//  Onboarding Screenshots, který nastaví SCREENSHOT_DIR. Bez něj se test přeskočí.
//  Každý krok je nepovinný: když prvek nenajde, snímek vynechá a jde dál.
//

import XCTest

final class DemoScreenshotTests: XCTestCase {

    private var dir: URL?
    private let app = XCUIApplication()

    override func setUpWithError() throws {
        continueAfterFailure = true
        executionTimeAllowance = 240
        guard let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty else {
            throw XCTSkip("SCREENSHOT_DIR není nastavené, snímky se nedělají.")
        }
        dir = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: dir!, withIntermediateDirectories: true)
    }

    @MainActor
    func testDemoScreens() throws {
        app.launchArguments += [
            "-demoData",
            "-hasCompletedOnboarding", "YES",
            "-profileName", "Tomáš",
            "-AppleLanguages", "(cs)",
            "-AppleLocale", "cs_CZ",
        ]
        app.launch()

        // 1. Domů se spodní lištou
        let homeTab = app.tabBars.buttons["Domů"]
        _ = homeTab.waitForExistence(timeout: 20)
        sleep(3) // doběhnou animace vstupu widgetů
        shot("10-domu")

        // 2. Vozidlo → detail termínu. Po klepnutí počkat na správnou obrazovku
        // (první klepnutí po spuštění občas nezabere, dokud doběhne animace vstupu).
        if tap(app.staticTexts["Škoda Octavia"].firstMatch, until: app.navigationBars["Škoda Octavia"]) {
            sleep(1)
            shot("11-vozidlo")
            if tap(app.staticTexts["STK"].firstMatch, until: app.navigationBars["Detail"]) {
                sleep(1)
                shot("12-detail-terminu")
                back()
            }
            back()
        }

        // 3. Osobní karta s doklady
        if tap(app.staticTexts["Osobní karta"].firstMatch) {
            sleep(2)
            shot("14-osobni-karta")
            back()
        }

        // 4. Domácnost a mazlíček
        if tap(app.staticTexts["Byt"].firstMatch) {
            sleep(2)
            shot("15-domacnost")
            back()
        }

        // 5. Přehled
        if tap(app.tabBars.buttons["Přehled"]) {
            sleep(2)
            shot("16-prehled")
        }

        // 6. Profil
        if tap(app.tabBars.buttons["Profil"]) {
            sleep(2)
            shot("17-profil")
        }

        // 7. Karusel vozidel: swipe na stránku „+“ (Přidat vozidlo). Až na konci,
        // protože karusel stránky zdvojuje a zpětný swipe nejde spolehlivě trefit.
        tap(homeTab)
        sleep(2)
        let car = app.staticTexts["Škoda Octavia"].firstMatch
        if car.waitForExistence(timeout: 5) {
            // Pomalý tah o jednu stránku (rychlý swipe přeskočí o dvě a vrátí se na začátek)
            let y = car.frame.midY / app.frame.height
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: y))
            let to = app.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: y))
            from.press(forDuration: 0.05, thenDragTo: to, withVelocity: .slow, thenHoldForDuration: 0.2)
            sleep(2)
            shot("19-karusel-pridat")
        }

        // 8. Akční „+"
        if tap(app.tabBars.buttons["Přidat"]) {
            sleep(2)
            shot("18-pridat")
        }
    }

    /// Klepne a počká, až se objeví cílová obrazovka; když ne, zkusí to až třikrát.
    @discardableResult
    private func tap(_ element: XCUIElement, until target: XCUIElement) -> Bool {
        for attempt in 1...3 {
            guard tap(element) else { return false }
            if target.waitForExistence(timeout: 4) { return true }
            print("SNIMKY: cíl se neukázal, pokus \(attempt)")
        }
        return false
    }

    @discardableResult
    private func tap(_ element: XCUIElement) -> Bool {
        guard element.waitForExistence(timeout: 6) else {
            print("SNIMKY: nenalezeno \(element)")
            return false
        }
        if element.isHittable {
            element.tap()
        } else {
            // Prvek uvnitř karuselu nemusí hlásit hittable, klepneme na jeho střed
            element.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        }
        return true
    }

    private func back() {
        let button = app.navigationBars.buttons.firstMatch
        if button.waitForExistence(timeout: 3) { button.tap() }
        sleep(1)
    }

    private func shot(_ name: String) {
        print("SNIMKY: \(name)")
        guard let dir else { return }
        let png = XCUIScreen.main.screenshot().pngRepresentation
        try? png.write(to: dir.appendingPathComponent("\(name).png"))
        let attachment = XCTAttachment(data: png, uniformTypeIdentifier: "public.png")
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
