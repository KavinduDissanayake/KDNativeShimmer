//
//  RedactableView.swift
//  KDNativeShimmer
//
//  Created by KavinduDissanayake on 2024-09-07.
//  All rights reserved for KDmobileApps.
//

import SwiftUI

// MARK: - RedactionReason

/// Reasons for redacting parts of the view.
public enum RedactionReason: CaseIterable, Equatable, Sendable {
    case placeholder
    case placeholderCircle
    case confidential
    case blurred
}

// MARK: - Modifiers

struct Placeholder: ViewModifier {
    func body(content: Content) -> some View {
        content.redacted(reason: .placeholder)
    }
}

struct PlaceholderCircle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .redacted(reason: .placeholder)
            .clipShape(Capsule())
    }
}

struct Confidential: ViewModifier {
    func body(content: Content) -> some View {
        content
            .accessibilityLabel(Text("Confidential"))
            .opacity(0)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.primary.opacity(0.85))
                    .padding(.vertical, 3)
            )
    }
}

struct Blurred: ViewModifier {
    func body(content: Content) -> some View {
        content
            .accessibilityLabel(Text("Blurred"))
            .blur(radius: 4)
    }
}

// MARK: - RedactableView

struct RedactableView: ViewModifier {
    let reason: RedactionReason?

    @ViewBuilder
    func body(content: Content) -> some View {
        switch reason {
        case .placeholder:
            content.modifier(Placeholder())
        case .placeholderCircle:
            content.modifier(PlaceholderCircle())
        case .confidential:
            content.modifier(Confidential())
        case .blurred:
            content.modifier(Blurred())
        case nil:
            content
        }
    }
}

// MARK: - View Extensions

extension View {
    func redacted(reason: RedactionReason?) -> some View {
        modifier(RedactableView(reason: reason))
    }
}

public extension View {
    func shimmerRedacted(reason: RedactionReason?) -> some View {
        modifier(RedactableView(reason: reason))
    }
}
