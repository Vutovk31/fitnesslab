import XCTest
import Foundation

final class FitControlUITests: XCTestCase {
    let app = XCUIApplication(bundleIdentifier: "com.vutovka.fitcontrol")
    // Only called after the expected synthetic consent/delete message is verified.
    func confirmVerifiedAlert(_ alert: XCUIElement) {
        let buttons = alert.buttons.allElementsBoundByIndex
        print("FC085_ALERT_BUTTONS="+buttons.map { $0.label }.joined(separator:" | "))
        let positives = Set(["ok","ок","да","yes","confirm","подтвердить","продолжить","continue","allow","разрешить"])
        let matches = buttons.filter { positives.contains($0.label.trimmingCharacters(in:.whitespacesAndNewlines).lowercased()) }
        XCTAssertEqual(matches.count,1,"Unrecognized or ambiguous confirmation; no button tapped")
        guard matches.count == 1 else { return }
        XCTAssertTrue(matches[0].isEnabled)
        matches[0].tap()
    }
    func consent() {
        let alert = app.alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 45), "Synthetic consent dialog absent")
        XCTAssertTrue(alert.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Только тестовые данные")).firstMatch.exists || alert.label.contains("Только тестовые данные"), "Unexpected consent dialog")
        confirmVerifiedAlert(alert)
        let ready = app.webViews.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Подключено хранилище")).firstMatch
        let connected = ready.waitForExistence(timeout: 45)
        if !connected {
            print("FC085_POSTCONSENT_APP_STATE=\(app.state.rawValue)")
            print("FC085_POSTCONSENT_AX="+app.debugDescription)
        }
        XCTAssertTrue(connected,"Post-consent storage UI unavailable; inspect native logs")
        print("FC085_CONSENT_STORAGE_UI_PASS")
    }
    func reveal(_ element: XCUIElement) {
        XCTAssertTrue(element.exists, "Missing element: \(element)")
        let web = app.webViews.firstMatch
        XCTAssertTrue(web.exists)
        for attempt in 0..<12 {
            if element.isHittable { return }
            let frame = web.frame.intersection(app.frame)
            let keyboard = app.keyboards.firstMatch
            let bottom = keyboard.exists ? min(frame.maxY, keyboard.frame.minY) : frame.maxY
            let height = bottom-frame.minY
            print("FC085_REVEAL attempt=\(attempt) label=\(element.label) element=\(element.frame) web=\(frame) visibleBottom=\(bottom) keyboard=\(keyboard.exists)")
            XCTAssertGreaterThan(height,120,"No usable WebView scroll area")
            let x = frame.midX
            let y1 = frame.minY+height*0.30
            let y2 = frame.minY+height*0.75
            let origin = app.coordinate(withNormalizedOffset:CGVector(dx:0,dy:0))
            func point(_ y: CGFloat) -> XCUICoordinate {
                origin.withOffset(CGVector(dx:x-app.frame.minX,dy:y-app.frame.minY))
            }
            let down = element.frame.midY < frame.minY+height*0.35
            if down { point(y1).press(forDuration:0.05,thenDragTo:point(y2)) }
            else { point(y2).press(forDuration:0.05,thenDragTo:point(y1)) }
        }
        print("FC085_REVEAL_FAILED "+element.debugDescription)
        XCTAssertTrue(element.isHittable,"Element remains inaccessible: "+element.label)
    }
    func field(_ label: String, _ value: String, replace: Bool = false) {
        let query = app.webViews.textFields.matching(NSPredicate(format: "label == %@ AND enabled == YES", label))
        XCTAssertTrue(query.firstMatch.waitForExistence(timeout: 20), "Missing enabled field "+label)
        XCTAssertEqual(query.count,1,"Ambiguous enabled field: "+label)
        let f = query.firstMatch
        XCTAssertTrue(f.isEnabled)
        print("FC085_ENABLED_FIELD_UNIQUE "+label)
        reveal(f); f.tap()
        if replace {
            let old = f.value as? String ?? ""
            f.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: old.count))
        }
        f.typeText(value)
        XCTAssertEqual(f.value as? String,value,"Field value mismatch: "+label)
        print("FC085_FIELD_PASS "+label)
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
        confirmVerifiedAlert(alert)
        XCTAssertTrue(text("0").waitForExistence(timeout:30))
        XCTAssertFalse(app.webViews.staticTexts.containing(NSPredicate(format:"label CONTAINS %@","FC085TEST")).firstMatch.exists)
        app.terminate();app.launch();consent()
        XCTAssertFalse(app.webViews.staticTexts.containing(NSPredicate(format:"label CONTAINS %@","FC085TEST")).firstMatch.exists)
        print("FC085_DELETE_RESTART_PASS")
    }
}
