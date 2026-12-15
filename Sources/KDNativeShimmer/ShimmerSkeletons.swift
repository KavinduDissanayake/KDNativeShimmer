//
//  ShimmerSkeletons.swift
//  KDNativeShimmer
//
//  Created by Kavindu Dissanayake on 2026-12-15.
//

import SwiftUI

/// A rectangular or rounded-rectangle shimmering placeholder block.
public struct ShimmerBlock: View {
    public let width: CGFloat?
    public let height: CGFloat
    public let cornerRadius: CGFloat
    public let isLoading: Bool
    public let config: ShimmerConfig?

    @Environment(\.shimmerConfig) private var environmentConfig

    public init(
        width: CGFloat? = nil,
        height: CGFloat = 16,
        cornerRadius: CGFloat = 8,
        isLoading: Bool = true,
        config: ShimmerConfig? = nil
    ) {
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
        self.isLoading = isLoading
        self.config = config
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(Color.gray.opacity(0.22))
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
            .animatePlaceholder(isLoading: isLoading, config: resolvedConfig(environment: environmentConfig))
            .accessibilityHidden(isLoading)
    }

    /// Always disables redaction on raw shape blocks so `cornerRadius` is preserved under both explicit and environment configs.
    func resolvedConfig(environment: ShimmerConfig) -> ShimmerConfig {
        (config ?? environment).copy(shouldRedact: false)
    }
}

/// A circular avatar skeleton placeholder.
public struct ShimmerAvatar: View {
    public let size: CGFloat
    public let isLoading: Bool
    public let config: ShimmerConfig?

    @Environment(\.shimmerConfig) private var environmentConfig

    public init(
        size: CGFloat = 48,
        isLoading: Bool = true,
        config: ShimmerConfig? = nil
    ) {
        self.size = size
        self.isLoading = isLoading
        self.config = config
    }

    public var body: some View {
        Circle()
            .fill(Color.gray.opacity(0.22))
            .frame(width: size, height: size)
            .animatePlaceholder(isLoading: isLoading, config: resolvedConfig(environment: environmentConfig))
            .accessibilityHidden(isLoading)
    }

    func resolvedConfig(environment: ShimmerConfig) -> ShimmerConfig {
        (config ?? environment).copy(shouldRedact: false)
    }
}

/// A multi-line paragraph skeleton with a shorter trailing line for realistic typography placeholders.
public struct ShimmerTextLines: View {
    public let lines: Int
    public let lineHeight: CGFloat
    public let spacing: CGFloat
    public let cornerRadius: CGFloat
    public let lastLineRatio: CGFloat
    public let isLoading: Bool
    public let config: ShimmerConfig?

    public init(
        lines: Int = 3,
        lineHeight: CGFloat = 14,
        spacing: CGFloat = 8,
        cornerRadius: CGFloat = 6,
        lastLineRatio: CGFloat = 0.65,
        isLoading: Bool = true,
        config: ShimmerConfig? = nil
    ) {
        self.lines = max(1, lines)
        self.lineHeight = lineHeight
        self.spacing = spacing
        self.cornerRadius = cornerRadius
        self.lastLineRatio = min(max(lastLineRatio, 0.1), 1.0)
        self.isLoading = isLoading
        self.config = config
    }

    public var body: some View {
        GeometryReader { proxy in
            VStack(alignment: .leading, spacing: spacing) {
                ForEach(0..<lines, id: \.self) { index in
                    let isLast = (index == lines - 1) && lines > 1
                    let lineWidth = isLast ? proxy.size.width * lastLineRatio : proxy.size.width
                    ShimmerBlock(
                        width: max(0, lineWidth),
                        height: lineHeight,
                        cornerRadius: cornerRadius,
                        isLoading: isLoading,
                        config: config
                    )
                }
            }
        }
        .frame(height: totalHeight)
        .accessibilityHidden(isLoading)
    }

    public var totalHeight: CGFloat {
        CGFloat(lines) * lineHeight + CGFloat(max(0, lines - 1)) * spacing
    }
}
