//
//  DisplayStringTests.swift
//  ToolKit
//
//  Created by Dave Coleman on 26/11/2026.
//

import Foundation
@_spi(Internal) import StringTools
import Testing

struct DisplayStringTests {
  @Test func hidingAnOuterLabelPreservesTheLabelMetadataAndValueComponents() {
    let size = CGSize(width: 300, height: 400)
    let format = FloatDisplayFormat.fromPreset(.concise)
    let value = size.attributedDisplayString(using: format, delimiter: " x ")
    let dimensions = Labeled("Dimensions", icon: .symbol("ruler"), value: value)
    let hidden = dimensions.labelsHidden()

    #expect(hidden.labelIsHidden)
    #expect(hidden.icon == dimensions.icon)
    #expect(hidden.renderedAttributedParts().label == "Dimensions")
    #expect(hidden.renderedAttributedParts().value == value)
    #expect(DisplayBlock.labeled(hidden).displayString(using: format, labels: .standard) == String(value.characters))

    let rawSize = Labeled("Dimensions", value: size).labelsHidden()
    let expected = size.displayString(using: format, delimiter: " x ")
    #expect(DisplayBlock.labeled(rawSize).displayString(using: format, labels: .standard, delimiter: " x ") == expected)
  }

  @Test(arguments: [false, true])
  func hidingGroupLabelsReachesIndentedChildrenAndKeepsDisplayPreferences(setsLabelDisplay: Bool) throws {
    let group = DisplayGroup {
      Labeled("Dimensions", value: "300 x 400")
      Indented("Details") {
        Labeled("Format", value: "PNG").labelDisplay(.titleOnly)
      }
    }
    .labelsHidden()

    @DisplayStringBuilder var blocks: [DisplayBlock] {
      if setsLabelDisplay {
        group.labelDisplay(.iconOnly)
      } else {
        group
      }
      Labeled("Layers", value: "2")
    }

    #expect(blocks.renderedBlocks().first == "300 x 400")
    #expect(blocks.renderedBlocks().last == "Layers: 2")
    guard case .labeled(let dimensions) = try #require(blocks.first),
      case .indented(let section) = try #require(blocks.dropFirst().first),
      case .labeled(let format) = try #require(section.content.first)
    else {
      Issue.record("Expected dimensions and an indented format")
      return
    }
    #expect(dimensions.labelDisplayOverride == (setsLabelDisplay ? .iconOnly : nil))
    #expect(format.labelIsHidden)
    #expect(format.labelDisplayOverride == .titleOnly)
    #expect(section.content.renderedBlocks() == ["PNG"])
  }

  @Test func displayGroupFlattensAndAppliesLabelDefaults() throws {
    @DisplayStringBuilder var blocks: [DisplayBlock] {
      DisplayGroup {
        Labeled("Zoom", icon: .symbol("plus.magnifyingglass"), value: "75%")
        Labeled("Dimensions", value: "120 x 80")
        Labeled("Selection", value: "2 layers").labelDisplay(.titleOnly)
        DisplayGroup {
          Labeled("Layers", value: 3)
        }
        .labelDisplay(.titleAndIcon)
        Indented("Details", indentation: 4) {
          Labeled("Format", value: "PNG")
        }
      }
      .labelDisplay(.titleOnly)
      .labelDisplay(.iconOnly)
      Labeled("Strokes", value: 42)
    }

    let labels = blocks.compactMap { block -> Labeled? in
      if case .labeled(let label) = block { label } else { nil }
    }
    #expect(labels.map(\.labelDisplayOverride) == [.iconOnly, .iconOnly, .titleOnly, .titleAndIcon, nil])
    #expect(labels.first?.icon == .symbol("plus.magnifyingglass"))
    #expect(blocks.renderedBlocks().prefix(2) == ["Zoom: 75%", "Dimensions: 120 x 80"])

    guard case .indented(let section) = try #require(blocks.dropLast().last),
      case .labeled(let label) = try #require(section.content.first)
    else {
      Issue.record("Expected Details to keep its nested label")
      return
    }
    #expect(section.title == "Details")
    #expect(section.indentation == 4)
    #expect(label.labelDisplayOverride == .iconOnly)
  }

  @Test func minimumIntegerLengthPreservesLargerNumbers() {
    let format = FloatDisplayFormat(decimalPlaces: 1, integerLength: 2, grouping: .never)
    #expect(1234.5.displayString(using: format) == 1234.5.displayString(using: .init(decimalPlaces: 1, grouping: .never)))
  }

  @Test func negativeIndentationUsesZeroSpaces() {
    let section = Indented(displayStyle: .plain, indentation: -1) { "Item" }
    #expect(DisplayString { section }.text == "\nItem\n")
  }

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
    let dimensions = size.displayString(using: format, componentLabels: .omitted, delimiter: delimiter)
    #expect(dimensions == width + delimiter + height)

    let pair = Labeled("Dimensions", value: size, separator: " ").componentLabelStyle(.omitted)
    let block = DisplayBlock.labeled(pair)
    #expect(block.displayString(using: format, labels: .standard, delimiter: delimiter) == "Dimensions " + dimensions)
  }

  @Test(arguments: [" x ", "×", "0", ""])
  func attributedDimensionsTagOnlyTheInsertedDelimiter(_ delimiter: String) {
    let format = FloatDisplayFormat.fromPreset(.concise)
    let size = CGSize(width: 300, height: 400)
    let attributed = size.attributedDisplayString(using: format, componentLabels: .omitted, delimiter: delimiter)
    let plain = size.displayString(using: format, componentLabels: .omitted, delimiter: delimiter)
    let taggedRuns = attributed.runs.compactMap { run -> String? in
      guard run[DisplayRoleAttribute.self] == .componentDelimiter else { return nil }
      return String(attributed[run.range].characters)
    }

    #expect(String(attributed.characters) == plain)
    #expect(taggedRuns == (delimiter.isEmpty ? [] : [delimiter]))

    let pair = Labeled("Dimensions", value: attributed)
    #expect(pair.renderedAttributedParts().value == attributed)
    #expect(pair.renderedParts().value == plain)

    let nested = Labeled("Dimensions", value: size, format: format).componentLabelStyle(.omitted)
    #expect(nested.renderedAttributedParts(delimiter: delimiter).value == attributed)
  }
}
