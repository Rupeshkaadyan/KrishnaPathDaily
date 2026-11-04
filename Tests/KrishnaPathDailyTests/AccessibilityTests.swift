import XCTest
import SwiftUI
@testable import KrishnaPathDaily

/// Guards the mechanism the whole Dynamic Type pass depends on: the design size
/// is unchanged at the default setting and grows monotonically beyond it.
final class AccessibilityTests: XCTestCase {
    private let sizes: [DynamicTypeSize] = [
        .xSmall, .small, .medium, .large, .xLarge, .xxLarge, .xxxLarge,
        .accessibility1, .accessibility2, .accessibility3, .accessibility4, .accessibility5
    ]

    func testDefaultSizeKeepsTheDesignExactly() {
        XCTAssertEqual(DynamicTypeScale.factor(for: .large), 1.0, accuracy: 0.0001)
    }

    func testGrowthIsMonotonic() {
        let factors = sizes.map(DynamicTypeScale.factor(for:))
        XCTAssertEqual(factors, factors.sorted(), "text must never shrink as the setting grows")
        XCTAssertEqual(Set(factors).count, factors.count, "each step must actually change something")
    }

    func testLargestAccessibilitySizeScalesGenerously() {
        XCTAssertGreaterThanOrEqual(DynamicTypeScale.factor(for: .accessibility5), 2.5)
        XCTAssertLessThan(DynamicTypeScale.factor(for: .accessibility5), 4.0)
    }

    func testDisplayNumeralsAreTheOnlyFixedSizes() {
        XCTAssertEqual(DynamicTypeScale.displayThreshold, 32)
    }
}
