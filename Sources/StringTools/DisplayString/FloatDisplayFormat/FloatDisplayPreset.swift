//
//  DisplayStringPresets.swift
//  ToolKit
//
//  Created by Dave Coleman on 23/2/2026.
//

import Foundation

/// Preset floating-point display formats.
public enum FloatDisplayPreset: String, CaseIterable, Sendable {
  /// Two decimal places with automatic grouping.
  case standard

  /// Whole numbers with abbreviated component labels where available.
  case concise

  /// Whole numbers with standard component labels.
  case wholeNumber

  /// Always reserve sign space, replacing visible plus signs with a space.
  case showSign

  /// A ratio rendered as a localised percentage with up to two fractional digits.
  /// For example, `0.5` is 50%, `1.0` is 100%, and `2.0` is 200%.
  /// For custom precision, pass a format such as `.percent(maxFractionDigits: 1)` to `displayString(using:)`.
  case percent

  /// The concrete format for the preset.
  var displayFormat: FloatDisplayFormat {
    switch self {
      case .standard: .init()
      case .concise: .init(decimalPlaces: 0)
      case .wholeNumber: .init(decimalPlaces: 0)
      case .showSign: .init(sign: .always(renderPlusSign: false))
      case .percent: .percent
    }
  }

  public var labelStyle: AbbreviableLabel.Style {
    switch self {
      case .concise: .abbreviated
      default: .standard
    }
  }
}
