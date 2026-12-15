//
//  ShimmerConfig.swift
//  KDNativeShimmer
//
//  Created by KavinduDissanayake on 2024-09-07.
//  All rights reserved for KDmobileApps.
//

import SwiftUI

public enum ShimmerDirection: CaseIterable, Equatable, Sendable {
    case leftToRight
    case rightToLeft
    case topToBottom
    case bottomToTop
}

public enum ShimmerRenderMode: Equatable, Sendable {
    case animatedSweep
    case staticPlaceholder
}

// MARK: - ShimmerConfig

/// A configuration class for the shimmer effect, with options for color, opacity, animation duration, direction, delay, accessibility, and redaction.
public class ShimmerConfig: Equatable, @unchecked Sendable {
    public var shimmerBaseColor: Color
    public var shimmerHighlightColor: Color {
        didSet {
            if !hasCustomGradient {
                shimmerGradientStorage = Gradient(colors: [.clear, shimmerHighlightColor, .clear])
            }
        }
    }
    public var shimmerOpacity: Double
    public var animationDuration: Double
    public var shimmerGradient: Gradient {
        get { shimmerGradientStorage }
        set {
            hasCustomGradient = true
            shimmerGradientStorage = newValue
        }
    }
    public var shouldRedact: Bool
    public var shimmerDirection: ShimmerDirection
    public var shimmerDelay: Double
    public var redactionReason: RedactionReason
    public var respectsReduceMotion: Bool

    private var hasCustomGradient: Bool
    private var shimmerGradientStorage: Gradient

    public init(
        shimmerBaseColor: Color = .gray,
        shimmerHighlightColor: Color = .white.opacity(0.48),
        shimmerOpacity: Double = 0.09,
        animationDuration: Double = 1.5,
        shimmerGradient: Gradient? = nil,
        shouldRedact: Bool = true,
        shimmerDirection: ShimmerDirection = .leftToRight,
        shimmerDelay: Double = 0.0,
        redactionReason: RedactionReason = .placeholderCircle,
        respectsReduceMotion: Bool = true
    ) {
        self.shimmerBaseColor = shimmerBaseColor
        self.shimmerHighlightColor = shimmerHighlightColor
        self.shimmerOpacity = shimmerOpacity
        self.animationDuration = animationDuration
        self.hasCustomGradient = (shimmerGradient != nil)
        self.shimmerGradientStorage = shimmerGradient ?? Gradient(colors: [.clear, shimmerHighlightColor, .clear])
        self.shouldRedact = shouldRedact
        self.shimmerDirection = shimmerDirection
        self.shimmerDelay = shimmerDelay
        self.redactionReason = redactionReason
        self.respectsReduceMotion = respectsReduceMotion
    }

    /// Returns a copy of this configuration with `shouldRedact` overridden.
    func copy(shouldRedact: Bool) -> ShimmerConfig {
        ShimmerConfig(
            shimmerBaseColor: shimmerBaseColor,
            shimmerHighlightColor: shimmerHighlightColor,
            shimmerOpacity: shimmerOpacity,
            animationDuration: animationDuration,
            shimmerGradient: hasCustomGradient ? shimmerGradientStorage : nil,
            shouldRedact: shouldRedact,
            shimmerDirection: shimmerDirection,
            shimmerDelay: shimmerDelay,
            redactionReason: redactionReason,
            respectsReduceMotion: respectsReduceMotion
        )
    }

    /// Resolves whether the shimmer should animate or render a static placeholder based on Reduce Motion.
    public func effectiveRenderMode(reduceMotionEnabled: Bool) -> ShimmerRenderMode {
        if respectsReduceMotion && reduceMotionEnabled {
            return .staticPlaceholder
        }
        return .animatedSweep
    }

    public static func == (lhs: ShimmerConfig, rhs: ShimmerConfig) -> Bool {
        lhs.shimmerBaseColor == rhs.shimmerBaseColor &&
        lhs.shimmerHighlightColor == rhs.shimmerHighlightColor &&
        lhs.shimmerOpacity == rhs.shimmerOpacity &&
        lhs.animationDuration == rhs.animationDuration &&
        lhs.shimmerGradient == rhs.shimmerGradient &&
        lhs.shouldRedact == rhs.shouldRedact &&
        lhs.shimmerDirection == rhs.shimmerDirection &&
        lhs.shimmerDelay == rhs.shimmerDelay &&
        lhs.redactionReason == rhs.redactionReason &&
        lhs.respectsReduceMotion == rhs.respectsReduceMotion
    }
}

// MARK: - Environment Support

private struct ShimmerConfigEnvironmentKey: EnvironmentKey {
    static let defaultValue: ShimmerConfig = ShimmerConfig()
}

public extension EnvironmentValues {
    /// Ambient shimmer configuration inherited by descendant `.animatePlaceholder` modifiers and skeleton views.
    var shimmerConfig: ShimmerConfig {
        get { self[ShimmerConfigEnvironmentKey.self] }
        set { self[ShimmerConfigEnvironmentKey.self] = newValue }
    }
}

public extension View {
    /// Sets the ambient `ShimmerConfig` for all descendant shimmer modifiers and skeleton views.
    func shimmerConfig(_ config: ShimmerConfig) -> some View {
        environment(\.shimmerConfig, config)
    }
}
