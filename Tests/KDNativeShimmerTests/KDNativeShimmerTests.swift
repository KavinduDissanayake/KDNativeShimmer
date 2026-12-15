import XCTest
import SwiftUI
@testable import KDNativeShimmer

final class KDNativeShimmerTests: XCTestCase {

    // Test that default config properties are correct and backward compatible
    func testShimmerConfigDefaultValues() {
        let config = ShimmerConfig()

        XCTAssertEqual(config.shimmerBaseColor, Color.gray)
        XCTAssertEqual(config.shimmerHighlightColor, Color.white.opacity(0.48))
        XCTAssertEqual(config.shimmerOpacity, 0.09)
        XCTAssertEqual(config.animationDuration, 1.5)
        XCTAssertTrue(config.shouldRedact)
        XCTAssertEqual(config.shimmerDirection, .leftToRight)
        XCTAssertEqual(config.shimmerDelay, 0.0)
        XCTAssertEqual(config.redactionReason, .placeholderCircle)
        XCTAssertTrue(config.respectsReduceMotion)
    }

    // Test that customizing shimmerHighlightColor dynamically drives default shimmerGradient
    func testShimmerHighlightColorDrivesDefaultGradient() {
        let customHighlight = Color.mint
        let config = ShimmerConfig(shimmerHighlightColor: customHighlight)

        XCTAssertEqual(config.shimmerGradient.stops.count, 3)
        XCTAssertEqual(config.shimmerGradient.stops[0].color, .clear)
        XCTAssertEqual(config.shimmerGradient.stops[1].color, customHighlight)
        XCTAssertEqual(config.shimmerGradient.stops[2].color, .clear)
    }

    // Test that legacy custom initializer works perfectly without compile errors
    func testShimmerConfigLegacyInitializer() {
        let customColor = Color.red
        let customHighlight = Color.blue
        let customOpacity = 0.25
        let customDuration = 3.0
        let customGradient = Gradient(colors: [Color.red, Color.blue])

        let config = ShimmerConfig(
            shimmerBaseColor: customColor,
            shimmerHighlightColor: customHighlight,
            shimmerOpacity: customOpacity,
            animationDuration: customDuration,
            shimmerGradient: customGradient,
            shouldRedact: false
        )

        XCTAssertEqual(config.shimmerBaseColor, customColor)
        XCTAssertEqual(config.shimmerHighlightColor, customHighlight)
        XCTAssertEqual(config.shimmerOpacity, customOpacity)
        XCTAssertEqual(config.animationDuration, customDuration)
        XCTAssertEqual(config.shimmerGradient.stops.count, customGradient.stops.count)
        XCTAssertFalse(config.shouldRedact)
        XCTAssertEqual(config.shimmerDirection, .leftToRight)
        XCTAssertEqual(config.shimmerDelay, 0.0)
        XCTAssertEqual(config.redactionReason, .placeholderCircle)
    }

    // Test value-type semantics and Equatable conformance
    func testShimmerConfigValueTypeSemanticsAndEquality() {
        let a = ShimmerConfig(shimmerDirection: .topToBottom, shimmerDelay: 0.5)
        var b = a
        XCTAssertEqual(a, b)

        b.animationDuration = 2.5
        XCTAssertNotEqual(a, b)
        XCTAssertEqual(a.animationDuration, 1.5)
        XCTAssertEqual(b.animationDuration, 2.5)
    }

    // Test Reduce Motion accessibility render mode resolution
    func testReduceMotionRenderModeResolution() {
        let accessibleConfig = ShimmerConfig(respectsReduceMotion: true)
        XCTAssertEqual(accessibleConfig.effectiveRenderMode(reduceMotionEnabled: false), .animatedSweep)
        XCTAssertEqual(accessibleConfig.effectiveRenderMode(reduceMotionEnabled: true), .staticPlaceholder)

        let forcedSweepConfig = ShimmerConfig(respectsReduceMotion: false)
        XCTAssertEqual(forcedSweepConfig.effectiveRenderMode(reduceMotionEnabled: true), .animatedSweep)
    }

    // Test ShimmerDirection and RedactionReason enum cases
    func testDirectionAndRedactionReasonCases() {
        XCTAssertEqual(ShimmerDirection.allCases, [.leftToRight, .rightToLeft, .topToBottom, .bottomToTop])
        XCTAssertEqual(RedactionReason.allCases, [.placeholder, .placeholderCircle, .confidential, .blurred])
    }

    // Test Skeleton Primitive Views & Environment / Bool Overloads End-to-End
    func testSkeletonViewsAndModifiersEndToEnd() {
        // ShimmerTextLines height math and clamping
        let linesView = ShimmerTextLines(lines: 4, lineHeight: 12, spacing: 6, lastLineRatio: 0.6)
        // 4 * 12 + 3 * 6 = 48 + 18 = 66
        XCTAssertEqual(linesView.totalHeight, 66)
        _ = linesView.body

        let clampedLines = ShimmerTextLines(lines: 0, lastLineRatio: 2.5)
        XCTAssertEqual(clampedLines.lines, 1)
        XCTAssertEqual(clampedLines.lastLineRatio, 1.0)
        XCTAssertEqual(clampedLines.totalHeight, 14)

        let block = ShimmerBlock(width: 120, height: 24, cornerRadius: 8, isLoading: true)
        _ = block.body

        let avatar = ShimmerAvatar(size: 56, isLoading: true)
        _ = avatar.body

        // Plain Bool overload + Binding<Bool> overload + .shimmerConfig environment modifier
        let customTheme = ShimmerConfig(shimmerHighlightColor: .orange, shimmerDirection: .rightToLeft)
        let themedHierarchy = VStack {
            Text("Plain Bool").animatePlaceholder(isLoading: true)
            Text("Binding Bool").animatePlaceholder(isLoading: .constant(false), config: customTheme)
            ForEach(RedactionReason.allCases, id: \.self) { reason in
                Text("Redact").shimmerRedacted(reason: reason)
            }
        }
        .shimmerConfig(customTheme)

        XCTAssertNotNil(themedHierarchy)
    }
}
