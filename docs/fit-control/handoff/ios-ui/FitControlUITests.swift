import XCTest

final class FitControlUITests: XCTestCase {
    let app = XCUIApplication(bundleIdentifier: "com.vutovka.fitcontrol")
    func consent() {
        let alert = app.alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 45), "Synthetic consent dialog absent")
        XCTAssertTrue(alert.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Только тестовые данные")).firstMatch.exists || alert.label.contains("Только тестовые данные"), "Unexpected consent dialog")
        let ok = alert.buttons.matching(NSPredicate(format: "label IN %@", ["OK", "ОК", "Да"])).firstMatch
        XCTAssertTrue(ok.exists)
        ok.tap()
        XCTAssertTrue(app.webViews.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Подключено хранилище")).firstMatch.waitForExistence(timeout: 45))
    }
    func reveal(_ element: XCUIElement) {
        XCTAssertTrue(element.exists, "Missing element: \(element)")
        for _ in 0..<20 {
            if element.isHittable { return }
            let center = element.frame.midY
            if center < app.frame.midY { app.swipeDown() } else { app.swipeUp() }
        }
        XCTAssertTrue(element.isHittable)
    }
    func field(_ label: String, _ value: String, replace: Bool = false) {
        let f = app.webViews.textFields.matching(NSPredicate(format: "label == %@", label)).firstMatch
        XCTAssertTrue(f.waitForExistence(timeout: 20), "Missing field "+label)
        reveal(f); f.tap()
        if replace {
            let old = f.value as? String ?? ""
            f.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: old.count))
        }
        f.typeText(value)
    }
    func text(_ value: String) -> XCUIElement {
        app.webViews.staticTexts.matching(NSPredicate(format:"label == %@",value)).firstMatch
    }
    func tap(_ title: String) {
        let b = app.webViews.buttons.matching(NSPredicate(format:"label == %@",title)).firstMatch
        XCTAssertTrue(b.waitForExistence(timeout:20)); reveal(b); b.tap()
    }
    func verify(_ kcal: String, _ protein: String, _ fat: String, _ carbs: String) {
        XCTAssertTrue(text(kcal).waitForExistence(timeout:30))
        for value in ["Белки: "+protein+" г", "Жиры: "+fat+" г", "Углеводы: "+carbs+" г"] {
            XCTAssertTrue(app.webViews.staticTexts.containing(NSPredicate(format:"label BEGINSWITH %@",value)).firstMatch.exists, value)
        }
    }
    func testSyntheticCRUD() {
        continueAfterFailure = false
        app.launch(); consent()
        field("Название","FC085TEST")
        field("Количество","150")
        field("Ккал на основу","200")
        field("Белки, г","10")
        field("Жиры, г","8")
        field("Углеводы, г","22")
        tap("Съедено")
        verify("300","15","12","33")
        XCTAssertTrue(app.webViews.staticTexts.containing(NSPredicate(format:"label CONTAINS %@","FC085TEST")).firstMatch.exists)
        print("FC085_CREATE_AND_MACROS_PASS")
        app.terminate(); app.launch(); consent()
        verify("300","15","12","33")
        print("FC085_RESTART_READ_PASS")
        tap("Изменить")
        field("Количество","200",replace:true)
        tap("Сохранить изменения")
        verify("400","20","16","44")
        print("FC085_UPDATE_PASS")
        tap("Удалить")
        let alert=app.alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout:15))
        XCTAssertTrue(alert.staticTexts.containing(NSPredicate(format:"label CONTAINS %@","Удалить запись")).firstMatch.exists)
        let ok=alert.buttons.matching(NSPredicate(format:"label IN %@",["OK","ОК","Да"])).firstMatch
        XCTAssertTrue(ok.exists);ok.tap()
        XCTAssertTrue(text("0").waitForExistence(timeout:30))
        XCTAssertFalse(app.webViews.staticTexts.containing(NSPredicate(format:"label CONTAINS %@","FC085TEST")).firstMatch.exists)
        app.terminate();app.launch();consent()
        XCTAssertFalse(app.webViews.staticTexts.containing(NSPredicate(format:"label CONTAINS %@","FC085TEST")).firstMatch.exists)
        print("FC085_DELETE_RESTART_PASS")
    }
}
