import XCTest
import Foundation
final class FitControlUITests: XCTestCase {
 let app=XCUIApplication(bundleIdentifier:"com.vutovka.fitcontrol")
 func phase(_ marker:String) {
  app.launch()
  let alert=app.alerts.firstMatch
  XCTAssertTrue(alert.waitForExistence(timeout:45))
  XCTAssertTrue(alert.staticTexts.containing(NSPredicate(format:"label CONTAINS %@","Только тестовые данные")).firstMatch.exists || alert.label.contains("Только тестовые данные"))
  let ok=alert.buttons.matching(NSPredicate(format:"label IN %@",["Ok","OK","ОК"])).firstMatch
  XCTAssertTrue(ok.exists);ok.tap()
  let receipt=app.staticTexts.matching(NSPredicate(format:"label == %@",marker)).firstMatch
  let passed=receipt.waitForExistence(timeout:90)
  if !passed {print("FC085_NATIVE_AX="+app.debugDescription)}
  XCTAssertTrue(passed,marker)
  print(marker)
  app.terminate()
 }
 func testNativeController() {
  continueAfterFailure=false
  phase("FC085_NATIVE_CREATE_UPDATE_PASS")
  phase("FC085_NATIVE_RESTART_DELETE_PASS")
 }
}
