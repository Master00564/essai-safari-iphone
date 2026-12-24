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
  /// `x`, `y`: from 0 to 1 of the screen as one holds it. The home screen stays upright, but takes the points of a phone held
  /// sideways as they are.
  func at(_ x: CGFloat, _ y: CGFloat) -> XCUICoordinate {
    let f = s.frame, a = min(f.width, f.height), b = max(f.width, f.height)
    return s.coordinate(withNormalizedOffset: .zero).withOffset(turned ? CGVector(dx: x * b, dy: y * a) : CGVector(dx: x * a, dy: y * b))
  }
  func slide(_ a: CGFloat, _ b: CGFloat, _ x: CGFloat = 0.5) { at(x, a).press(forDuration: 0.03, thenDragTo: at(x, b)); sleep(2) }
  func tap(_ x: CGFloat, _ y: CGFloat) { at(x, y).tap(); sleep(2) }
  func hold(_ o: UIDeviceOrientation) { XCUIDevice.shared.orientation = o; turned = o != .portrait; sleep(3) }
  /// The page goes to another form of itself, in the same tab. `a`: it can scroll. `f`: it is fixed. `s`: it scrolls by itself.
  var n = 0
  func want(_ v: String) { n += 1; try? "\(n) \(v)".write(to: URL(fileURLWithPath: "/tmp/photos/want.txt"), atomically: true, encoding: .utf8); sleep(4) }

  func all(_ p: String) {
    want("a"); photo(p + "scroll-upright"); tap(0.5, 0.3)
    hold(.landscapeLeft); photo(p + "scroll-turned")
    tap(0.5, 0.5); photo(p + "tap-middle")
    slide(0.3, 0.8); photo(p + "finger-down-on-the-game")
    slide(0.8, 0.3, 0.2); photo(p + "finger-up-on-the-game")
    tap(0.9, 0.86); photo(p + "tap-bottom-right")
    tap(0.5, 0.97); photo(p + "tap-bottom-edge")
    tap(0.9, 0.12); photo(p + "tap-top-right")
    tap(0.5, 0.02); photo(p + "tap-top-edge")
    want("a"); photo(p + "scroll-loaded-sideways")
    slide(0.85, 0.45); photo(p + "then-slid-up")
    slide(0.85, 0.45); photo(p + "then-slid-up-again")
    want("s"); photo(p + "scrolls-by-itself-sideways")
    hold(.portrait); want("f"); photo(p + "fixed-upright")
    hold(.landscapeRight); photo(p + "fixed-turned")
    want("f"); photo(p + "fixed-loaded-sideways")
    slide(0.85, 0.45); photo(p + "fixed-then-slid-up")
    hold(.portrait)
  }
  func testOneTab() { all("one-") }
  func testTwoTabs() { k = 50; n = 100; all("two-") }
}
