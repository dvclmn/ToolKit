//
//  BinaryFloatingPoint+RangePercentage.swift
//  ToolKit
//
//  Created by Dave Coleman on 25/11/2026.
//

import CoreTools

extension BinaryFloatingPoint {
  /// Renders the value's position within a range, mapping the lower bound
  /// to 0% and the upper bound to 100%. For ratios such as canvas zoom,
  /// use `displayString(.percent)` on the scale itself.
  public func toPercentString(
    within range: ClosedRange<Self>,
    decimalPlaces: Int = 0
  ) -> String {
    let percent = Double(toPercent(within: range))
    return String(percent.displayString(using: .init(decimalPlaces: decimalPlaces)) + "%")
  }
}
