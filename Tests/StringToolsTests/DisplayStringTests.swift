//
//  DisplayStringTests.swift
//  ToolKit
//
//  Created by Dave Coleman on 26/11/2026.
//

import Foundation
import StringTools
import Testing

struct DisplayStringTests {
  @Test func scalarFragmentsRetainPrecisionThroughTypeErasure() {
    let format = FloatDisplayFormat(decimalPlaces: 1)
    let point = CGPoint(x: 1.125, y: 2.875)
    let x = point.x.displayString(using: format)
    let y = point.y.displayString(using: format)
    #expect(point.displayString(using: format, delimiter: " / ") == "X: \(x) / Y: \(y)")
    #expect(point.displayString == point.displayString(.standard))
  }

  @Test func nestedSizeKeepsPairSeparatorsAndComponentDelimiterDistinct() {
    let format = FloatDisplayFormat(decimalPlaces: 0)
    let size = CGSize(width: 120, height: 80)
    let pair = Labeled("Size", value: size, separator: " = ")
    let block = DisplayBlock.labeled(pair)
    let expected = "Size = W: \(size.width.displayString(using: format)) × H: \(size.height.displayString(using: format))"
    #expect(block.displayString(using: format, labels: .abbreviated, delimiter: " × ") == expected)
    let indented = DisplayBlock.indented(Indented { pair })
    #expect(indented.displayString(using: format, labels: .abbreviated, delimiter: " × ").contains(expected))
  }

  @Test(arguments: [" x ", "x"])
  func sizeCanOmitComponentLabelsAndTheirSeparators(_ delimiter: String) {
    let format = FloatDisplayFormat.fromPreset(.concise)
    let size = CGSize(width: 300, height: 400)
    let width = size.width.displayString(using: format)
    let height = size.height.displayString(using: format)
    let dimensions = size.displayString(using: format, labels: .omitted, delimiter: delimiter)
    #expect(dimensions == width + delimiter + height)

    let pair = Labeled("Dimensions", value: size, separator: " ").labelStyle(.omitted)
    let block = DisplayBlock.labeled(pair)
    #expect(block.displayString(using: format, labels: .standard, delimiter: delimiter) == "Dimensions " + dimensions)
  }
}
