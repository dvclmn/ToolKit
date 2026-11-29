//
//  FloatRender+Helpers.swift
//  ToolKit
//
//  Created by Dave Coleman on 26/3/2026.
//

import Foundation

extension FloatFormattable {
  /// Renders the value using a floating-point display format.
  public func displayString(using format: FloatDisplayFormat) -> String {

    let result: String
    if format.style == .percent {
      result = renderPercent(format: format)
    } else if let integerLength = format.integerLength {
      result = renderWithIntegerLength(integerLength, format: format)
    } else {
      result = renderWithoutIntegerLength(format: format)
    }

    return format.sign.shouldPostProcess
      ? format.sign.processingLeadingPlus(in: result)
      : result
  }

  private func renderPercent(format: FloatDisplayFormat) -> String {
    let fraction = format.percentFractionDigits
    let precision: FloatingPointFormatStyle<Double>.Configuration.Precision
    if let integerLength = format.integerLength {
      precision = .integerAndFractionLength(
        integerLimits: integerLength...,
        fractionLimits: fraction,
      )
    } else {
      precision = .fractionLength(fraction)
    }

    return Double(self).formatted(
      .percent
        .precision(precision)
        .grouping(format.grouping)
        .sign(strategy: format.sign.toNativeStrategy)
    )
  }

  private func renderWithoutIntegerLength(format: FloatDisplayFormat) -> String {
    Double(self).formatted(
      .number
        .precision(.fractionLength(format.decimalPlaces))
        .grouping(format.grouping)
        .sign(strategy: format.sign.toNativeStrategy)
    )
  }

  private func renderWithIntegerLength(
    _ integerLength: Int,
    format: FloatDisplayFormat
  ) -> String {
    Double(self).formatted(
      .number
        .precision(
          .integerAndFractionLength(
            integerLimits: integerLength...,
            fractionLimits: format.decimalPlaces...format.decimalPlaces
          )
        )
        .grouping(format.grouping)
        .sign(strategy: format.sign.toNativeStrategy)
    )
  }

}
