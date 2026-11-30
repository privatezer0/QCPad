import XCTest

@MainActor final class ConnectionUITests:XCTestCase {
 func testFreshReleaseHelperSetupAndRememberedReconnect() throws {
  guard let expected=ProcessInfo.processInfo.environment["QCPAD_TEST_LIVE_PRESET"],!expected.isEmpty else{throw XCTSkip("Read-only live preset identity required")}
  continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad")
  let springboard=XCUIApplication(bundleIdentifier:"com.apple.springboard")
  func allowBluetooth() {
   if springboard.alerts.firstMatch.waitForExistence(timeout:3) {
    let alert=springboard.alerts.firstMatch
    if alert.buttons["Allow"].exists{alert.buttons["Allow"].tap()}
    else if alert.buttons["OK"].exists{alert.buttons["OK"].tap()}
   }
  }
  func currentPreset() -> XCUIElement {app.webViews.firstMatch.buttons.matching(NSPredicate(format:"label CONTAINS %@",expected)).firstMatch}
  app.launch();allowBluetooth()
  if !currentPreset().waitForExistence(timeout:35) {
   let web=app.webViews.firstMatch
   web.buttons["Connection settings"].firstMatch.tap()
   let find=web.buttons["Find nearby PedalBridge"].firstMatch
   XCTAssertTrue(find.waitForExistence(timeout:10));find.tap();allowBluetooth()
   let mac=web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Connect to Mac ")).firstMatch
   XCTAssertTrue(mac.waitForExistence(timeout:20));mac.tap()
  }
  XCTAssertTrue(currentPreset().waitForExistence(timeout:60),"Fresh release install must show the actual pedal preset")
  XCTAssertGreaterThanOrEqual(app.webViews.firstMatch.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Row ")).count,32)
  let screenshot=XCTAttachment(screenshot:app.screenshot());screenshot.name="A16 release first connection";screenshot.lifetime = .keepAlways;add(screenshot)
  app.terminate();app.launch();allowBluetooth()
  XCTAssertTrue(currentPreset().waitForExistence(timeout:60),"Saved helper must reconnect on normal release launch")
  XCTAssertFalse(app.webViews.firstMatch.buttons["Find nearby PedalBridge"].isHittable)
  let restored=XCTAttachment(screenshot:app.screenshot());restored.name="A16 release remembered connection";restored.lifetime = .keepAlways;add(restored)
 }
 func testActualIPadPresetExportPicker() throws {
  guard let expected=ProcessInfo.processInfo.environment["QCPAD_TEST_EXPORT_SPARE"],expected.hasPrefix("QC USB ") else{throw XCTSkip("A native-verified spare must be supplied")}
  continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad");app.launchArguments=["--verify"];app.launch()
  expectation(for:NSPredicate(format:"label == %@","Connected via PedalBridge"),evaluatedWith:app.staticTexts["qcpad-qa-connection"]);waitForExpectations(timeout:60)
  let web=app.webViews.firstMatch
  XCTAssertTrue(web.buttons.matching(NSPredicate(format:"label CONTAINS %@",expected)).firstMatch.waitForExistence(timeout:30),"Export only the prepared source spare")
  web.buttons["Performance and tools"].tap()
  web.buttons["Export current preset"].tap()
  XCTAssertTrue(web.buttons["Save to Files"].waitForExistence(timeout:30));web.buttons["Save to Files"].tap()
  XCTAssertTrue(app.navigationBars.firstMatch.waitForExistence(timeout:15))
  let location=app.cells["DOC.sidebar.item.On My iPad"]
  XCTAssertTrue(location.waitForExistence(timeout:10));location.tap()
  let folder=app.cells.containing(.staticText,identifier:"QCPad").firstMatch
  for _ in 0..<6 {if folder.exists{break};app.collectionViews["File View"].swipeUp()}
  if !folder.exists{print("EXPORT_LOCATION_TREE_BEGIN\n"+app.debugDescription+"\nEXPORT_LOCATION_TREE_END")}
  XCTAssertTrue(folder.exists);folder.tap()
  let save=app.buttons["Save"].firstMatch;XCTAssertTrue(save.waitForExistence(timeout:10));save.tap()
  // Repeating this test replaces only its explicitly named spare export files.
  for _ in 0..<2 {
   if app.buttons["Replace All"].waitForExistence(timeout:2){app.buttons["Replace All"].tap()}
   else if app.buttons["Replace"].exists{app.buttons["Replace"].tap()}
  }
  let picker=app.navigationBars["DOCSidebarView"]
  expectation(for:NSPredicate(format:"exists == false"),evaluatedWith:picker);waitForExpectations(timeout:20)
  let attachment=XCTAttachment(screenshot:app.screenshot());attachment.name="Actual preset and dependency note saved";attachment.lifetime = .keepAlways;add(attachment)
  app.terminate()
 }
 func testSavedMacHelperReadOnlyReconnect() throws {
  guard let pin=ProcessInfo.processInfo.environment["QCPAD_TEST_HELPER_PIN"],!pin.isEmpty else{throw XCTSkip("Select a known owner helper explicitly")}
  continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad")
  app.launchArguments=["--verify","--helper-pin",pin];app.launch()
  let live=app.staticTexts["qcpad-qa-connection"]
  expectation(for:NSPredicate(format:"label == %@","Connected via PedalBridge"),evaluatedWith:live)
  waitForExpectations(timeout:60)
  let cells=app.webViews.firstMatch.buttons.matching(NSPredicate(format:"label BEGINSWITH %@","Row "))
  XCTAssertTrue(cells.firstMatch.waitForExistence(timeout:30),"Live grid accessibility must load")
  XCTAssertGreaterThanOrEqual(cells.count,32,"Live four-row grid must load")
  let attachment=XCTAttachment(screenshot:app.screenshot());attachment.name="Mac helper live grid";attachment.lifetime = .keepAlways;add(attachment)
  app.terminate();app.launchArguments=["--verify"];app.launch()
  expectation(for:NSPredicate(format:"label == %@","Connected via PedalBridge"),evaluatedWith:app.staticTexts["qcpad-qa-connection"])
  waitForExpectations(timeout:60)
  XCTAssertFalse(app.webViews.firstMatch.buttons["Find nearby PedalBridge"].isHittable,"Remembered helper must reconnect without opening its chooser")
 }
 func testDirectUSBKnobAndBarOnNewSpare() throws {
  guard ProcessInfo.processInfo.environment["QCPAD_SPARE_WRITE_TESTS"]=="1" else{throw XCTSkip("Explicit spare hardware qualification required")}
  continueAfterFailure=false;XCUIDevice.shared.orientation = .landscapeLeft
  let app=XCUIApplication(bundleIdentifier:"com.privatezero.cortexpad");app.launchArguments=["--verify-direct-controls"];app.launch()
  let stage=app.staticTexts["qcpad-direct-stage"],confirmed=app.staticTexts["qcpad-direct-confirmed"]
  addTeardownBlock {
   if app.buttons["qcpad-direct-finish"].exists,stage.label != "Original tone restored" {
    app.buttons["qcpad-direct-finish"].tap()
    let restored=XCTNSPredicateExpectation(predicate:NSPredicate(format:"label == %@ OR label BEGINSWITH %@","Original tone restored","Restoration stopped:"),object:stage)
    _=XCTWaiter.wait(for:[restored],timeout:120)
    XCTAssertEqual(stage.label,"Original tone restored")
   }
  }
  expectation(for:NSPredicate(format:"label == %@ OR label BEGINSWITH %@","USB spare ready","USB test stopped:"),evaluatedWith:stage);waitForExpectations(timeout:100)
  XCTAssertEqual(stage.label,"USB spare ready")
  let web=app.webViews.firstMatch
  let block=web.buttons.matching(NSPredicate(format:"label BEGINSWITH %@",app.staticTexts["qcpad-direct-name"].value as? String ?? "No authorized cell")).firstMatch
  XCTAssertTrue(block.waitForExistence(timeout:10));block.tap()
  XCTAssertTrue(web.switches["Knobs"].waitForExistence(timeout:10))
  if web.switches["Knobs"].value as? String != "1" {web.switches["Knobs"].tap()}
  let geometry=app.staticTexts["qcpad-direct-geometry"]
  func point(_ style:String,_ dx:Double,_ dy:Double)throws->XCUICoordinate {
   let ready=XCTNSPredicateExpectation(predicate:NSPredicate(format:"label == %@",style),object:geometry)
   XCTAssertEqual(XCTWaiter.wait(for:[ready],timeout:10),.completed)
   let json=try XCTUnwrap((geometry.value as? String)?.data(using:.utf8)),r=try XCTUnwrap(JSONSerialization.jsonObject(with:json) as? [String:Any])
   let x=try XCTUnwrap(r["x"] as? Double),y=try XCTUnwrap(r["y"] as? Double),w=try XCTUnwrap(r["width"] as? Double),h=try XCTUnwrap(r["height"] as? Double)
   XCTAssertGreaterThanOrEqual(h,44)
   return web.coordinate(withNormalizedOffset:.zero).withOffset(CGVector(dx:x+dx*w,dy:y+dy*h))
  }
  try point("knobs",0.5,0.5).press(forDuration:0.1,thenDragTo:point("knobs",0.5,1.0))
  expectation(for:NSPredicate(format:"NOT label BEGINSWITH %@","0/"),evaluatedWith:confirmed);waitForExpectations(timeout:25)
  let picture=XCTAttachment(screenshot:app.screenshot());picture.name="Direct USB knob and pedal readback";picture.lifetime = .keepAlways;add(picture)
  web.switches["Sliders"].tap()
  try point("sliders",0.4,0.5).press(forDuration:0.1,thenDragTo:point("sliders",0.1,0.5))
  expectation(for:NSPredicate(format:"NOT label ENDSWITH %@","/0"),evaluatedWith:confirmed);waitForExpectations(timeout:25)
  app.buttons["qcpad-direct-finish"].tap();expectation(for:NSPredicate(format:"label == %@","Original tone restored"),evaluatedWith:stage);waitForExpectations(timeout:60)
 }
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
