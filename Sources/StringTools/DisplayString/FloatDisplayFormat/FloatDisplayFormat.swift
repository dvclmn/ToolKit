//
//  FloatDisplayFormat.swift
//  ToolKit
//
//  Created by Dave Coleman on 12/1/2026.
//

import Foundation
import CoreTools

/// Describes how a single floating-point value is formatted.
/// Deliberately limited to numeric concerns only — no separator,
/// label, or grouping/joining logic lives here.
public struct FloatDisplayFormat: Equatable, Sendable {
  public enum Style: Equatable, Sendable {
    case number
    /// Renders a ratio as a percentage, with `1.0` representing `100%`.
    case percent
  }

  public var style: Style = .number

  /// Fractional decimal places to render. The percent style treats this as a
  /// maximum and omits trailing zeroes.
  public var decimalPlaces: Int
  
  /// Optional minimum number of integer digits to render.
  public var integerLength: Int?
  
  /// Grouping strategy for the integer part.
  public var grouping: NumberGrouping
  
  /// Sign rendering strategy.
  public var sign: SignDisplay

  public init(
    decimalPlaces: Int = 2,
    integerLength: Int? = nil,
    grouping: NumberGrouping = .automatic,
    sign: SignDisplay = .standard
  ) {
    self.decimalPlaces = decimalPlaces
    self.integerLength = integerLength
    self.grouping = grouping
    self.sign = sign
  }
}

extension FloatDisplayFormat {
  /// Returns the format associated with a preset.
  public static func fromPreset(_ preset: FloatDisplayPreset) -> Self {
    preset.format
  }

  /// Returns a copy with an integer-length requirement.
  public func with(integerLength: Int) -> Self {
    var copy = self
    copy.integerLength = integerLength
    return copy
  }

  public static var `default`: Self { .init() }

  /// A percentage with up to two fractional digits.
  public static var percent: Self {
    var format = Self()
    format.style = .percent
    return format
  }
}

extension BinaryFloatingPoint {
  /// Renders the value's position within a range, mapping the lower bound
  /// to 0% and the upper bound to 100%. For ratios such as canvas zoom,
  /// use `displayString(.percent)` on the scale itself.
  public func toPercentString(
    within range: ClosedRange<Self>,
    decimalPlaces: Int = 0
  ) -> String {
    let percent = Double(toPercent(within: range))
    return String(percent.render(using: .init(decimalPlaces: decimalPlaces)) + "%")
  }
}
