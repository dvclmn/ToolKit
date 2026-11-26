//
//  FloatDisplayFormat.swift
//  ToolKit
//
//  Created by Dave Coleman on 12/1/2026.
//

import Foundation

/// Describes how a single floating-point value is formatted.
/// Deliberately limited to numeric concerns only — no separator,
/// label, or grouping/joining logic lives here.
public struct FloatDisplayFormat: Equatable, Sendable {
  /// How the renderer interprets the input value.
  public enum Style: Equatable, Sendable {
    case number
    /// Renders a ratio as a percentage, with `1.0` representing `100%`.
    case percent
  }

  public var style: Style = .number

  /// The exact fractional digit count for a number, or the maximum for a percentage.
  /// Assigning this property makes all fractional digits optional for percentages.
  public var decimalPlaces: Int {
    didSet { minimumPercentFractionDigits = 0 }
  }

  private var minimumPercentFractionDigits = 0

  var percentFractionDigits: ClosedRange<Int> {
    minimumPercentFractionDigits...max(0, decimalPlaces)
  }
  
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
    preset.displayFormat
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
    percent(maxFractionDigits: 2)
  }

  /// Formats a ratio with up to the given number of fractional digits, omitting trailing zeroes.
  public static func percent(maxFractionDigits: Int) -> Self {
    percent(fractionDigits: 0...max(0, maxFractionDigits))
  }

  /// Formats a ratio with the given minimum and maximum numbers of fractional digits.
  /// Use equal bounds to keep a fixed number of digits, including trailing zeroes.
  /// Negative bounds are treated as zero.
  public static func percent(fractionDigits: ClosedRange<Int>) -> Self {
    var format = Self(decimalPlaces: max(0, fractionDigits.upperBound))
    format.minimumPercentFractionDigits = max(0, fractionDigits.lowerBound)
    format.style = .percent
    return format
  }
}
