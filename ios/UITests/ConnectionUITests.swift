import XCTest

@MainActor final class ConnectionUITests:XCTestCase {
 func testLocalKnobAndBarGestures() throws {
  continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad");app.launchArguments=["--verify-local-controls"];app.launch()
  let web=app.webViews.firstMatch
  let block=web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Row 1, position 2:")).firstMatch
  XCTAssertTrue(block.waitForExistence(timeout:20));block.tap()
  web.switches["Knobs"].tap()
  let knob=web.sliders["Gain"].firstMatch;XCTAssertTrue(knob.waitForExistence(timeout:5))
  let value=app.staticTexts["qcpad-local-value"]
  knob.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:0.5)).press(forDuration:0.1,thenDragTo:knob.coordinate(withNormalizedOffset:CGVector(dx:0.5,dy:-0.5)))
  expectation(for:NSPredicate(format:"label != %@","5.000"),evaluatedWith:value);waitForExpectations(timeout:10)
  let raised=try XCTUnwrap(Double(value.label));XCTAssertGreaterThan(raised,5)
  let picture=XCTAttachment(screenshot:app.screenshot());picture.name="Actual iPad local rotary control";picture.lifetime = .keepAlways;add(picture)
  web.switches["Sliders"].tap();let bar=web.sliders["Gain"].firstMatch
  XCTAssertTrue(bar.waitForExistence(timeout:5));XCTAssertGreaterThanOrEqual(bar.frame.height,44)
  let before=value.label
  bar.coordinate(withNormalizedOffset:CGVector(dx:0.8,dy:0.5)).press(forDuration:0.1,thenDragTo:bar.coordinate(withNormalizedOffset:CGVector(dx:0.2,dy:0.5)))
  expectation(for:NSPredicate(format:"label != %@",before),evaluatedWith:value);waitForExpectations(timeout:10)
  let lowered=try XCTUnwrap(Double(value.label));XCTAssertLessThan(lowered,raised);XCTAssertGreaterThanOrEqual(lowered,0)
  web.switches["Knobs"].tap();XCTAssertTrue(knob.isHittable)
 }
 func testFullRowExchangeOnAuthorizedSpare() throws {
  guard ProcessInfo.processInfo.environment["QCPAD_SPARE_WRITE_TESTS"]=="1" else{throw XCTSkip("Requires explicit owner authorization and selected new spare")}
  continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad");app.launchArguments=["--verify","--verify-spare-drag"];app.launch()
  let connected=app.staticTexts["qcpad-qa-connection"]
  expectation(for:NSPredicate(format:"label == %@","Connected via PedalBridge"),evaluatedWith:connected);waitForExpectations(timeout:45)
  let web=app.webViews.firstMatch
  XCTAssertTrue(web.buttons.matching(NSPredicate(format:"label CONTAINS %@","QCPad Full Row Test")).firstMatch.waitForExistence(timeout:15),"Only the newly verified test spare may be edited")
  let source=web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Row 1, position 1:")).firstMatch
  let destination=web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Row 1, position 8:")).firstMatch
  XCTAssertTrue(source.waitForExistence(timeout:10));XCTAssertTrue(destination.exists)
  let originalSource=source.label,originalDestination=destination.label
  XCTAssertFalse(originalSource.hasSuffix(": empty"));XCTAssertFalse(originalDestination.hasSuffix(": empty"))
  source.press(forDuration:0.25,thenDragTo:destination)
  let confirmed=app.staticTexts["qcpad-qa-move"]
  expectation(for:NSPredicate(format:"label == %@","Confirmed moves 1"),evaluatedWith:confirmed);waitForExpectations(timeout:30)
  XCTAssertEqual(source.label.components(separatedBy:": ").dropFirst().joined(separator:": "),originalDestination.components(separatedBy:": ").dropFirst().joined(separator:": "))
  source.press(forDuration:0.25,thenDragTo:destination)
  expectation(for:NSPredicate(format:"label == %@","Confirmed moves 2"),evaluatedWith:confirmed);waitForExpectations(timeout:30)
  XCTAssertEqual(source.label,originalSource);XCTAssertEqual(destination.label,originalDestination)
 }
 func testGuardedUndoRedoOnAuthorizedSpare() throws {
  guard ProcessInfo.processInfo.environment["QCPAD_SPARE_WRITE_TESTS"]=="1" else{throw XCTSkip("Requires explicit owner authorization and selected new spare")}
  continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad");app.launchArguments=["--verify"];app.launch()
  expectation(for:NSPredicate(format:"label == %@","Connected via PedalBridge"),evaluatedWith:app.staticTexts["qcpad-qa-connection"]);waitForExpectations(timeout:45)
  let web=app.webViews.firstMatch
  XCTAssertTrue(web.buttons.matching(NSPredicate(format:"label CONTAINS %@","QCPad Editor Test")).firstMatch.waitForExistence(timeout:15),"Only own editor test spare may be changed")
  web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Row 1, position 1:")).firstMatch.tap()
  let bypass=web.buttons.matching(NSPredicate(format:"label == %@ OR label == %@","⏻","Bypass")).firstMatch
  XCTAssertTrue(bypass.waitForExistence(timeout:10));let undo=web.buttons["Undo"],redo=web.buttons["Redo"]
  XCTAssertFalse(undo.isEnabled,"No native edits before this app boundary may be undone")
  bypass.tap();expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:undo);waitForExpectations(timeout:20)
  undo.tap();expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:redo);waitForExpectations(timeout:20)
  redo.tap();expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:undo);waitForExpectations(timeout:20)
  undo.tap();expectation(for:NSPredicate(format:"enabled == true"),evaluatedWith:redo);waitForExpectations(timeout:20)
 }
 func testRoutingAndGlobalEQOnAuthorizedSpare() throws {
  guard ProcessInfo.processInfo.environment["QCPAD_SPARE_WRITE_TESTS"]=="1" else{throw XCTSkip("Requires explicit new-spare/global-settings test authority")}
  continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad");app.launchArguments=["--verify","--verify-spare-controls"];app.launch()
  expectation(for:NSPredicate(format:"label == %@","Connected via PedalBridge"),evaluatedWith:app.staticTexts["qcpad-qa-connection"]);waitForExpectations(timeout:45)
  let web=app.webViews.firstMatch
  XCTAssertTrue(web.buttons.matching(NSPredicate(format:"label CONTAINS %@","QCPad Editor Test")).firstMatch.waitForExistence(timeout:15),"Only own test spare may be edited")
  func enter(_ button:String,_ value:String,_ count:Int){
   let target=web.buttons[button];XCTAssertTrue(target.waitForExistence(timeout:10));target.tap()
   let alert=app.alerts.firstMatch;XCTAssertTrue(alert.waitForExistence(timeout:5));let field=alert.textFields.firstMatch;field.tap();let current=field.value as? String ?? "";field.typeText(String(repeating:XCUIKeyboardKey.delete.rawValue,count:current.count)+value);alert.buttons["OK"].tap()
   expectation(for:NSPredicate(format:"label == %@","Confirmed controls \(count)"),evaluatedWith:app.staticTexts["qcpad-qa-controls"]);waitForExpectations(timeout:25)
  }
  web.buttons["I/O"].tap();let row=web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Row 1:")).firstMatch;XCTAssertTrue(row.waitForExistence(timeout:5));row.tap();web.buttons["OUTPUT"].tap()
  enter("Enter row VOLUME","-0.5",1);enter("Enter row VOLUME","0",2)
  web.buttons["×"].firstMatch.tap();web.buttons["I/O"].tap();web.buttons["GLOBAL EQ"].tap()
  enter("Enter EQ GAIN","-0.1",3);enter("Enter EQ GAIN","0",4)
  let screenshot=XCTAttachment(screenshot:app.screenshot());screenshot.name="QCPad Global EQ on iPad";screenshot.lifetime = .keepAlways;add(screenshot)
  web.buttons["×"].firstMatch.tap()
 }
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
