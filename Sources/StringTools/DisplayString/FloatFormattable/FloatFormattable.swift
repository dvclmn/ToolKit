//
//  DisplayString.swift
//  ToolKit
//
//  Created by Dave Coleman on 4/7/2025.
//

import Foundation

/// A floating-point value with preset and custom display formatting.
public protocol FloatFormattable: BinaryFloatingPoint, DisplayPresetRenderable {
  func displayString(using format: FloatDisplayFormat) -> String
}

/// Grouping strategy used by floating-point format styles.
public typealias NumberGrouping = FloatingPointFormatStyle<Double>.Configuration.Grouping

extension FloatFormattable {
  public func displayString(_ preset: FloatDisplayPreset) -> String {
    displayString(using: preset.displayFormat)
  }
}

extension Double: FloatFormattable {}
extension CGFloat: FloatFormattable {}
extension Float: FloatFormattable {}
