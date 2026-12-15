//
//  AnimatePlaceholderModifier.swift
//  KDNativeShimmer
//
//  Created by KavinduDissanayake on 2024-09-07.
//  All rights reserved for KDmobileApps.
//

import SwiftUI

// MARK: - AnimatePlaceholderModifier

/// Modifier to apply a shimmering effect to views while loading.
public struct AnimatePlaceholderModifier: ViewModifier {

    @Binding var isLoading: Bool
    @State private var isAnim: Bool = false
    @State private var loopToken: UUID = UUID()
    @Environment(\.shimmerConfig) private var environmentConfig
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let explicitConfig: ShimmerConfig?

    private var activeConfig: ShimmerConfig {
        explicitConfig ?? environmentConfig
    }

    /// Backward-compatible initializer using an explicit `ShimmerConfig`.
    public init(isLoading: Binding<Bool>, config: ShimmerConfig) {
        self._isLoading = isLoading
        self.explicitConfig = config
    }

    /// Environment-aware initializer that falls back to `@Environment(\.shimmerConfig)` when `config` is `nil`.
    public init(isLoading: Binding<Bool>, config: ShimmerConfig? = nil) {
        self._isLoading = isLoading
        self.explicitConfig = config
    }

    public func body(content: Content) -> some View {
        let config = activeConfig
        content
            .shimmerRedacted(reason: (isLoading && config.shouldRedact) ? config.redactionReason : nil)
            .overlay(
                Group {
                    if isLoading {
                        GeometryReader { geometry in
                            shimmerOverlay(
                                width: geometry.size.width,
                                height: geometry.size.height,
                                config: config
                            )
                        }
                        .mask(content.shimmerRedacted(reason: config.shouldRedact ? config.redactionReason : nil))
                    }
                }
            )
    }

    @ViewBuilder
    private func shimmerOverlay(width: CGFloat, height: CGFloat, config: ShimmerConfig) -> some View {
        let renderMode = config.effectiveRenderMode(reduceMotionEnabled: reduceMotion)

        if renderMode == .staticPlaceholder {
            config.shimmerBaseColor.opacity(max(config.shimmerOpacity, 0.16))
        } else {
            let maxOffset = width + height
            let isHorizontal = config.shimmerDirection == .leftToRight || config.shimmerDirection == .rightToLeft

            let startX: CGFloat = {
                switch config.shimmerDirection {
                case .leftToRight: return -maxOffset
                case .rightToLeft: return maxOffset
                default: return 0
                }
            }()

            let endX: CGFloat = {
                switch config.shimmerDirection {
                case .leftToRight: return maxOffset
                case .rightToLeft: return -maxOffset
                default: return 0
                }
            }()

            let startY: CGFloat = {
                switch config.shimmerDirection {
                case .topToBottom: return -maxOffset
                case .bottomToTop: return maxOffset
                default: return 0
                }
            }()

            let endY: CGFloat = {
                switch config.shimmerDirection {
                case .topToBottom: return maxOffset
                case .bottomToTop: return -maxOffset
                default: return 0
                }
            }()

            let currentX = isAnim ? endX : startX
            let currentY = isAnim ? endY : startY

            ZStack {
                config.shimmerBaseColor.opacity(config.shimmerOpacity)
                Color.white.mask(
                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: config.shimmerGradient,
                                startPoint: isHorizontal ? .leading : .top,
                                endPoint: isHorizontal ? .trailing : .bottom
                            )
                        )
                        .scaleEffect(1.5)
                        .rotationEffect(.init(degrees: isHorizontal ? 70.0 : 20.0))
                        .offset(x: currentX, y: currentY)
                )
            }
            .onAppear {
                startAnimationLoop(config: config)
            }
            .onChange(of: isLoading) { loading in
                if loading {
                    startAnimationLoop(config: config)
                } else {
                    loopToken = UUID()
                    isAnim = false
                }
            }
        }
    }

    private func startAnimationLoop(config: ShimmerConfig) {
        guard isLoading else { return }

        let token = UUID()
        loopToken = token

        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            isAnim = false
        }

        DispatchQueue.main.async {
            guard isLoading, loopToken == token else { return }
            if config.shimmerDelay > 0 {
                withAnimation(.linear(duration: config.animationDuration)) {
                    isAnim = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + config.animationDuration + config.shimmerDelay) {
                    if isLoading && loopToken == token {
                        startAnimationLoop(config: config)
                    }
                }
            } else {
                withAnimation(
                    .linear(duration: config.animationDuration)
                        .repeatForever(autoreverses: false)
                ) {
                    isAnim = true
                }
            }
        }
    }
}

// MARK: - View Extensions

public extension View {
    /// Applies a shimmering effect using a `Binding<Bool>` (inherits `@Environment(\.shimmerConfig)` unless `config` is supplied).
    func animatePlaceholder(isLoading: Binding<Bool>, config: ShimmerConfig? = nil) -> some View {
        modifier(AnimatePlaceholderModifier(isLoading: isLoading, config: config))
    }

    /// Applies a shimmering effect using a plain `Bool` value (no `Binding` required).
    func animatePlaceholder(isLoading: Bool, config: ShimmerConfig? = nil) -> some View {
        modifier(AnimatePlaceholderModifier(isLoading: .constant(isLoading), config: config))
    }
}
