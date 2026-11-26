import XCTest

@MainActor final class ConnectionUITests:XCTestCase {
 func testConnectionScreenAndSavedHelper() {
  continueAfterFailure=false
  XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad")
  app.launchArguments=["--verify"]
  addUIInterruptionMonitor(withDescription:"Bluetooth access") { alert in
   if alert.buttons["Allow"].exists{alert.buttons["Allow"].tap();return true}
   if alert.buttons["OK"].exists{alert.buttons["OK"].tap();return true};return false
  }
  app.launch()
  let springboard=XCUIApplication(bundleIdentifier:"com.apple.springboard")
  for _ in 0..<3 {
   if springboard.alerts.firstMatch.waitForExistence(timeout:2) {
    let alert=springboard.alerts.firstMatch
    if alert.buttons["Allow"].exists{alert.buttons["Allow"].tap()}
    else if alert.buttons["OK"].exists{alert.buttons["OK"].tap()}
   }
  }
  let web=app.webViews.firstMatch
  XCTAssertTrue(web.waitForExistence(timeout:15))
  let connection=web.buttons["Connection settings"].firstMatch
  if connection.waitForExistence(timeout:10){connection.tap()}
  let find=web.buttons["Find nearby PedalBridge"]
  XCTAssertTrue(find.waitForExistence(timeout:10))
  find.tap()
  if springboard.alerts.firstMatch.waitForExistence(timeout:3) {
   let alert=springboard.alerts.firstMatch
   if alert.buttons["Allow"].exists{alert.buttons["Allow"].tap()}
   else if alert.buttons["OK"].exists{alert.buttons["OK"].tap()}
  }
  let pi=web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@ OR label BEGINSWITH %@","Connect to Pi ","Connect to PedalBridge")).firstMatch
  XCTAssertTrue(pi.waitForExistence(timeout:15))
  XCTAssertEqual(web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@ OR label BEGINSWITH %@","Connect to Pi ","Connect to PedalBridge")).count,1)
  pi.tap()
  let live=app.staticTexts["qcpad-qa-connection"]
  expectation(for:NSPredicate(format:"label == %@","Connected via PedalBridge"),evaluatedWith:live)
  waitForExpectations(timeout:45)
  let screenshot=XCTAttachment(screenshot:app.screenshot());screenshot.name="QCPad Pi Bluetooth live grid";screenshot.lifetime = .keepAlways;add(screenshot)
  app.terminate();app.launchArguments=["--verify"];app.launch()
  expectation(for:NSPredicate(format:"label == %@","Connected via PedalBridge"),evaluatedWith:app.staticTexts["qcpad-qa-connection"])
  waitForExpectations(timeout:45)
  XCTAssertFalse(app.webViews.firstMatch.buttons["Find nearby PedalBridge"].isHittable)
 }
}
