import UIKit
import XCTest

final class WidgetThumbnailTests: XCTestCase {
    @MainActor
    func testWidgetThumbnailsRespectPixelBudgetWithThreeScaleArtwork() throws {
        let directory = try XCTUnwrap(Bundle.main.builtInPlugInsURL)
        let widget = try XCTUnwrap(Bundle(url: directory.appendingPathComponent("jejuonlWidgetExtension.appex")))
        let photo = try XCTUnwrap(UIImage(named: "paper", in: widget, compatibleWith: nil))
        XCTAssertEqual(photo.scale, 3)

        for displayScale: CGFloat in [2, 3] {
            for side: CGFloat in [24, 28, 56, 68, 83, 120] {
                let result = WidgetItemImage.thumbnail(photo, side: side, displayScale: displayScale)
                let bitmap = try XCTUnwrap(result.cgImage)
                let expected = min(256, Int(ceil(side * displayScale)))
                XCTAssertEqual(bitmap.width, expected, "Card width \(side) pt at \(displayScale)x")
                XCTAssertEqual(bitmap.height, expected)
            }
        }
    }
}
