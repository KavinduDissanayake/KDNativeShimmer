# KDNativeShimmer

![Swift](https://img.shields.io/badge/Swift-5.9%2B-orange.svg)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20macOS%20%7C%20tvOS%20%7C%20watchOS-lightgrey.svg)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)
[![Release](https://img.shields.io/github/v/tag/KavinduDissanayake/KDNativeShimmer?label=release)](https://github.com/KavinduDissanayake/KDNativeShimmer/releases)

**KDNativeShimmer** is a customizable, lightweight, and performance-optimized shimmer skeleton loading library for SwiftUI across iOS, macOS, tvOS, and watchOS.

---

## What's New in v1.3.0

* **Value-Type `Sendable` Config & Dynamic Highlight Gradient** — `ShimmerConfig` is now a Swift 6-ready `struct: Equatable, Sendable`, and customizing `shimmerHighlightColor` automatically updates the default sweep gradient without requiring manual `Gradient` construction.
* **Plain `Bool` Overload & SwiftUI `@Environment` Theme Support** — Call `.animatePlaceholder(isLoading: isFetching)` directly without a `Binding`, and theme entire view hierarchies using `.shimmerConfig(_:)`.
* **Built-In Skeleton Primitives** — Compose loading screens rapidly with `ShimmerAvatar`, `ShimmerBlock`, and `ShimmerTextLines`.
* **Reduce Motion Accessibility & Apple Platforms Expansion** — Automatically respects `@Environment(\.accessibilityReduceMotion)` when `respectsReduceMotion` is enabled, adds tvOS 15+ and watchOS 8+ targets, and bundles `PrivacyInfo.xcprivacy`.

---

## Requirements

| Metric | Target |
|---|---|
| **iOS / tvOS** | 15.0+ |
| **macOS** | 12.0+ |
| **watchOS** | 8.0+ |
| **Swift** | 5.9+ |

---

## Installation

### Package.swift
```swift
dependencies: [
    .package(url: "https://github.com/KavinduDissanayake/KDNativeShimmer", from: "1.3.0")
]
```

---

## Usage

### 1. Basic Usage (Plain `Bool` or `Binding<Bool>`)
```swift
import SwiftUI
import KDNativeShimmer

struct LoadingView: View {
    @State private var isFetching = true

    var body: some View {
        VStack(spacing: 16) {
            Text("Loading user profile...")
                .animatePlaceholder(isLoading: isFetching)

            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.1))
                .frame(height: 120)
                .animatePlaceholder(isLoading: $isFetching)
        }
        .padding()
    }
}
```

### 2. Screen-Wide `@Environment` Styling & Skeleton Primitives
```swift
VStack(alignment: .leading, spacing: 16) {
    HStack(spacing: 12) {
        ShimmerAvatar(size: 48)
        ShimmerTextLines(lines: 2, lastLineRatio: 0.5)
    }
    ShimmerBlock(height: 140, cornerRadius: 14)
}
.shimmerConfig(
    ShimmerConfig(
        shimmerHighlightColor: .cyan.opacity(0.55),
        animationDuration: 1.4,
        shimmerDirection: .leftToRight
    )
)
```

---

## Configuration Properties

| Property | Type | Default | Description |
|---|---|---|---|
| `shimmerBaseColor` | `Color` | `.gray` | Base background color of the shimmer skeleton block. |
| `shimmerHighlightColor` | `Color` | `.white.opacity(0.48)` | Highlight gradient tint color (automatically drives default `shimmerGradient`). |
| `shimmerOpacity` | `Double` | `0.09` | Opacity of the base background layer. |
| `animationDuration` | `Double` | `1.5` | Duration of one shimmer cycle in seconds. |
| `shimmerGradient` | `Gradient` | `[.clear, shimmerHighlightColor, .clear]` | Custom gradient pattern of the moving highlight. |
| `shouldRedact` | `Bool` | `true` | Apply content masking and redaction to the host view. |
| `shimmerDirection` | `ShimmerDirection` | `.leftToRight` | Sweep direction (`.leftToRight`, `.rightToLeft`, `.topToBottom`, `.bottomToTop`). |
| `shimmerDelay` | `Double` | `0.0` | Pause duration in seconds between animation loops. |
| `redactionReason` | `RedactionReason` | `.placeholderCircle` | Content redaction mode (`.placeholder`, `.placeholderCircle`, `.confidential`, `.blurred`). |
| `respectsReduceMotion` | `Bool` | `true` | Falls back to a static placeholder when system Reduce Motion is enabled. |

---

## Preview

<p align="center">
  <img src="https://raw.githubusercontent.com/KavinduDissanayake/KDNativeShimmer/main/Sources/Ss/ss.png" width="480" alt="KDNativeShimmer Loading Effect Demo" />
</p>

---

## License

Released under the MIT License. Copyright (c) 2026 Kavindu Dissanayake.
