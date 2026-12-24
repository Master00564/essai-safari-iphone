import XCTest

/// Safari is never asked anything: XCTest waits for ever for its accessibility. The finger goes to the screen itself, by the
/// home screen's own coordinates, and the page says where it felt it.
final class T: XCTestCase {
  let s = XCUIApplication(bundleIdentifier: "com.apple.springboard")
  var k = 0, turned = false

  func photo(_ name: String) {
    k += 1
    let n = String(format: "%02d-%@", k, name)
    try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "/tmp/photos/\(n).png"))
    let line = String(format: "%.1f %@ | board %@\n", Date().timeIntervalSince1970, n, "\(s.frame)"), u = URL(fileURLWithPath: "/tmp/photos/steps.txt")
    if let h = try? FileHandle(forWritingTo: u) { h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); h.closeFile() } else { try? line.write(to: u, atomically: true, encoding: .utf8) }
  }
  /// `x`, `y`: from 0 to 1 of the screen as one holds it. If the home screen stays upright while the phone is sideways, turned.
  func at(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
    let f = s.frame, wide = f.width > f.height
    let p = turned && !wide ? CGVector(dx: 1 - y, dy: x) : CGVector(dx: x, dy: y)
    return s.coordinate(withNormalizedOffset: p)
  }
  func slide(_ a: CGFloat, _ b: CGFloat, _ x: CGFloat = 0.5) { at(x, a).press(forDuration: 0.03, thenDragTo: at(x, b)) }
  func hold(_ o: UIDeviceOrientation) { XCUIDevice.shared.orientation = o; turned = o != .portrait; sleep(4) }

  func testSlide() {
    photo("upright"); at(0.5, 0.3).tap(); sleep(2); photo("upright-tap")
    hold(.landscapeLeft); photo("sideways")
    at(0.5, 0.5).tap(); sleep(1); photo("tap-veil")
    slide(0.75, 0.25); sleep(2); photo("slid-up")
    slide(0.75, 0.25); sleep(2); photo("slid-up-again")
    at(0.5, 0.55).tap(); sleep(1); photo("tap-middle")
    slide(0.3, 0.8); sleep(2); photo("slid-down-on-the-game")
    slide(0.8, 0.3, 0.2); sleep(2); photo("joystick-up")
    at(0.9, 0.86).tap(); sleep(2); photo("tap-bottom-right")
    at(0.5, 0.985).tap(); sleep(2); photo("tap-bottom-edge")
    at(0.9, 0.12).tap(); sleep(2); photo("tap-top-right")
    at(0.5, 0.015).tap(); sleep(2); photo("tap-top-edge")
    slide(0.75, 0.25); sleep(2); photo("slid-up-after-edges")
    hold(.portrait); photo("upright-again")
    hold(.landscapeRight); photo("sideways-again")
  }
  func testScrollByItself() {
    k = 50; photo("by-itself-upright"); hold(.landscapeLeft); sleep(3); photo("by-itself-sideways"); hold(.portrait)
  }
}
