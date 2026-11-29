//
//  FinanceFlowUITests.swift
//  FinanceFlowUITests
//
//  Created by HAVVA on 4.03.2026.
//

import XCTest

final class FinanceFlowUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLoginThenAddedSubscriptionAppearsInList() throws {
        let app = XCUIApplication()
        app.launchArguments += ["--uitesting"]
        app.launch()

        let emailField = app.textFields["E-posta"]
        XCTAssertTrue(emailField.waitForExistence(timeout: 10))
        type("test@financeflow.app", into: emailField, app: app)

        let passwordField = app.secureTextFields["Şifre"]
        XCTAssertTrue(passwordField.exists)
        type("Test1234!", into: passwordField, app: app)

        app.buttons["Giriş Yap"].tap()

        let subscriptionsTab = app.tabBars.buttons["Abonelikler"]
        XCTAssertTrue(subscriptionsTab.waitForExistence(timeout: 10))
        subscriptionsTab.tap()

        let addButton = app.buttons["addSubscriptionButton"]
        XCTAssertTrue(addButton.waitForExistence(timeout: 10))
        addButton.tap()

        let nameField = app.textFields["Abonelik Adı (Netflix, Spotify...)"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        type("Netflix", into: nameField, app: app)

        let priceField = app.textFields["Aylık Ücret (₺)"]
        type("149.99", into: priceField, app: app)

        let saveButton = app.buttons["Kaydet"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 10))
        saveButton.tap()

        XCTAssertTrue(app.staticTexts["Netflix"].waitForExistence(timeout: 10))
    }

    /// Alana dokunur, klavyenin gerçekten belirmesini bekler, sonra yazar.
    /// Dokunduktan hemen sonra yazmak, klavye animasyonu bitmediğinde
    /// "Neither element nor any descendant has keyboard focus" hatasıyla
    /// ara sıra başarısız oluyordu; bu bekleme o yarışı ortadan kaldırıyor.
    private func type(_ text: String, into field: XCUIElement, app: XCUIApplication) {
        field.tap()
        _ = app.keyboards.element.waitForExistence(timeout: 5)
        field.typeText(text)
    }
}
