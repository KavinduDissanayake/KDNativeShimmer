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

    // Test that `let config = ShimmerConfig(); config.x = ...` remains source-compatible (reference type)
    func testShimmerConfigReferenceSemanticsBackwardCompatibility() {
        let config = ShimmerConfig()
        config.animationDuration = 2.5
        config.shimmerDirection = .bottomToTop

        XCTAssertEqual(config.animationDuration, 2.5)
        XCTAssertEqual(config.shimmerDirection, .bottomToTop)

        let equivalent = ShimmerConfig(animationDuration: 2.5, shimmerDirection: .bottomToTop)
        XCTAssertEqual(config, equivalent)
    }

    // Test that customizing shimmerHighlightColor dynamically drives default shimmerGradient (in init AND post-init)
    func testShimmerHighlightColorDrivesDefaultGradient() {
        let customHighlight = Color.mint
        let config = ShimmerConfig(shimmerHighlightColor: customHighlight)

        XCTAssertEqual(config.shimmerGradient.stops.count, 3)
        XCTAssertEqual(config.shimmerGradient.stops[0].color, .clear)
        XCTAssertEqual(config.shimmerGradient.stops[1].color, customHighlight)
        XCTAssertEqual(config.shimmerGradient.stops[2].color, .clear)

        // Post-init mutation should also update default gradient
        config.shimmerHighlightColor = .purple
        XCTAssertEqual(config.shimmerGradient.stops[1].color, .purple)

        // Explicit shimmerGradient assignment locks out automatic override
        let explicit = Gradient(colors: [.red, .yellow])
        config.shimmerGradient = explicit
        config.shimmerHighlightColor = .green
        XCTAssertEqual(config.shimmerGradient.stops.count, 2)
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

    // Test Reduce Motion accessibility render mode resolution
    func testReduceMotionRenderModeResolution() {
        let accessibleConfig = ShimmerConfig(respectsReduceMotion: true)
        XCTAssertEqual(accessibleConfig.effectiveRenderMode(reduceMotionEnabled: false), .animatedSweep)
        XCTAssertEqual(accessibleConfig.effectiveRenderMode(reduceMotionEnabled: true), .staticPlaceholder)

        let forcedSweepConfig = ShimmerConfig(respectsReduceMotion: false)
        XCTAssertEqual(forcedSweepConfig.effectiveRenderMode(reduceMotionEnabled: true), .animatedSweep)
    }

    // Test ShimmerBlock & ShimmerAvatar always disable redaction under default environment config (preserving cornerRadius/shape)
    func testSkeletonPrimitivesDisableRedactionUnderDefaultAndCustomConfigs() {
        let defaultEnv = ShimmerConfig(shimmerHighlightColor: .cyan, shouldRedact: true)

        let blockWithDefaultEnv = ShimmerBlock(height: 140, cornerRadius: 14)
        let resolvedBlock = blockWithDefaultEnv.resolvedConfig(environment: defaultEnv)
        XCTAssertFalse(resolvedBlock.shouldRedact)
        XCTAssertEqual(resolvedBlock.shimmerHighlightColor, .cyan)
        // Ensure original environment config was not mutated
        XCTAssertTrue(defaultEnv.shouldRedact)

        let avatarWithDefaultEnv = ShimmerAvatar(size: 48)
        let resolvedAvatar = avatarWithDefaultEnv.resolvedConfig(environment: defaultEnv)
        XCTAssertFalse(resolvedAvatar.shouldRedact)
        XCTAssertTrue(defaultEnv.shouldRedact)
    }

    // Test ShimmerDirection and RedactionReason enum cases
    func testDirectionAndRedactionReasonCases() {
        XCTAssertEqual(ShimmerDirection.allCases, [.leftToRight, .rightToLeft, .topToBottom, .bottomToTop])
        XCTAssertEqual(RedactionReason.allCases, [.placeholder, .placeholderCircle, .confidential, .blurred])
    }

    // Test Skeleton Primitive Views & Environment / Bool Overloads
    func testSkeletonViewsAndModifiers() {
        let linesView = ShimmerTextLines(lines: 4, lineHeight: 12, spacing: 6, lastLineRatio: 0.6)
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
