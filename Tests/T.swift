import XCTest

final class T: XCTestCase {
  let s = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
  var k = 0

  func photo(_ name: String) {
    k += 1
    let n = String(format: "%02d-%@", k, name), shot = XCUIScreen.main.screenshot()
    try? shot.pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/photos/\(n).png"))
    let a = XCTAttachment(screenshot: shot); a.name = n; a.lifetime = .keepAlways; add(a)
    let line = String(format: "%.1f %@\n", Date().timeIntervalSince1970, n), u = URL(fileURLWithPath: "/tmp/photos/steps.txt")
    if let h = try? FileHandle(forWritingTo: u) { h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); h.closeFile() } else { try? line.write(to: u, atomically: true, encoding: .utf8) }
  }
  func at(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate { s.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)) }
  func slide(_ a: CGFloat, _ b: CGFloat, _ x: CGFloat = 0.5) { at(x, a).press(forDuration: 0.03, thenDragTo: at(x, b)) }
  func open(_ v: String) {
    s.open(URL(string: "http://localhost:8000/?v=\(v)")!); sleep(4)
    for b in ["Continue", "Not Now", "Close", "OK"] where s.buttons[b].exists && s.buttons[b].isHittable { s.buttons[b].tap(); sleep(1) }
  }

  func testSlide() {
    s.activate(); sleep(2); open("a"); photo("upright")
    XCUIDevice.shared.orientation = .landscapeLeft; sleep(3); photo("sideways")
    slide(0.75, 0.25); sleep(2); photo("slid-up")
    slide(0.75, 0.25); sleep(2); photo("slid-up-again")
    at(0.5, 0.55).tap(); sleep(1); photo("tap-middle")
    slide(0.3, 0.8); sleep(2); photo("slid-down-on-the-game")
    slide(0.8, 0.3, 0.2); sleep(2); photo("joystick-up")
    at(0.93, 0.9).tap(); sleep(2); photo("tap-bottom-right")
    at(0.5, 0.985).tap(); sleep(2); photo("tap-bottom-edge")
    at(0.93, 0.1).tap(); sleep(2); photo("tap-top-right")
    at(0.5, 0.015).tap(); sleep(2); photo("tap-top-edge")
    slide(0.75, 0.25); sleep(2); photo("slid-up-after-edges")
    XCUIDevice.shared.orientation = .portrait; sleep(3); photo("upright-again")
    XCUIDevice.shared.orientation = .landscapeRight; sleep(3); photo("sideways-again")
    slide(0.75, 0.25); sleep(2); photo("slid-up-last")
    XCUIDevice.shared.press(.home); sleep(2); s.activate(); sleep(3); photo("back-from-home")
  }
  func testScrollByItself() {
    k = 50; s.activate(); XCUIDevice.shared.orientation = .portrait; sleep(2); open("s"); photo("by-itself-upright")
    XCUIDevice.shared.orientation = .landscapeLeft; sleep(5); photo("by-itself-sideways")
  }
}
