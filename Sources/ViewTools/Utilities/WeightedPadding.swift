//
//  WeightedPadding.swift
//  BaseStyles
//
//  Created by Dave Coleman on 2/3/2025.
//

import SwiftUI

public struct WeightedPaddingModifier: ViewModifier {

  let padding: CGFloat

  /// Increase to add width, keeping height the same
  let biasFactorHorizontal: CGFloat?

  /// Increase to shift content upward
  let biasFactorVertical: CGFloat?

  let excludedEdge: Edge?

  public func body(content: Content) -> some View {
    content
      .safeAreaPadding(.top, adjustedPadding.top)
      .safeAreaPadding(.bottom, adjustedPadding.bottom)
      .safeAreaPadding(.leading, adjustedPadding.leading)
      .safeAreaPadding(.trailing, adjustedPadding.trailing)
  }
}

extension WeightedPaddingModifier {
  var adjustedPadding:
    (
      top: CGFloat?,
      bottom: CGFloat?,
      leading: CGFloat?,
      trailing: CGFloat?
    )
  {

    let biasH = 1.0 + (biasFactorHorizontal ?? .zero)
    let biasV = 1.0 + (biasFactorVertical ?? .zero)

    /// Calculate vertical padding with optical centre bias.
    /// Increasing opticalCentreBias increases bottom padding and decreases top padding,
    /// shifting content upward.
    let paddingTop = max(0, padding / biasV)
    let paddingBottom = max(0, padding * biasV)

    /// Calculate horizontal padding with direct bias multiplier
    let paddingH = max(0, padding * biasH)

    guard let excludedEdge else {
      /// Apply computed padding to all edges when no edge is excluded
      return (paddingTop, paddingBottom, paddingH, paddingH)
    }

    return switch excludedEdge {
      case .top: (nil, paddingBottom, paddingH, paddingH)
      case .bottom: (paddingTop, nil, paddingH, paddingH)
      case .leading: (paddingTop, paddingBottom, nil, paddingH)
      case .trailing: (paddingTop, paddingBottom, paddingH, nil)
    }
  }
}

extension View {
  public func weightedPadding(
    _ padding: CGFloat,
    horizontal biasHorizontal: CGFloat? = 0.6,
    vertical biasVertical: CGFloat? = 0.1,
    excludedEdge: Edge? = nil,
  ) -> some View {
    self.modifier(
      WeightedPaddingModifier(
        padding: padding,
        biasFactorHorizontal: biasHorizontal,
        biasFactorVertical: biasVertical,
        excludedEdge: excludedEdge,
      )
    )
  }
}
