//
//  FloatGroupConformances.swift
//  ToolKit
//
//  Created by Dave Coleman on 4/10/2025.
//


import Foundation

extension CGPoint: FloatComponentsLabeled {
  public func displayString(_ preset: FloatDisplayPreset) -> String {
    displayString(using: .fromPreset(preset), labels: preset.labelStyle)
  }

  /// Formats each value and joins the labelled components with the delimiter.
  public func displayString(
    using format: FloatDisplayFormat,
    labels: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> String {
    render(using: format, with: labels, delimiter: delimiter)
  }

  package var components: [Labeled] {
    [
      .init("X", value: x),
      .init("Y", value: y),
    ]
  }
}

extension CGSize: FloatComponentsLabeled {
  public func displayString(_ preset: FloatDisplayPreset) -> String {
    displayString(using: .fromPreset(preset), labels: preset.labelStyle)
  }

  /// Formats each value and joins the labelled components with the delimiter.
  public func displayString(
    using format: FloatDisplayFormat,
    labels: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> String {
    render(using: format, with: labels, delimiter: delimiter)
  }

  /// Formats the size and marks the delimiter with the component delimiter role.
  public func attributedDisplayString(
    using format: FloatDisplayFormat,
    labels: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> AttributedString {
    renderAttributed(using: format, with: labels, delimiter: delimiter)
  }

  package var components: [Labeled] {
    [
      .init(
        label: AbbreviableLabel("Width", abbreviated: "W"),
        value: DisplayFragment(width),
      ),
      .init(
        label: AbbreviableLabel("Height", abbreviated: "H"),
        value: DisplayFragment(height),
      ),
    ]
  }
}

extension NSRect: FloatComponentsLabeled {
  public func displayString(_ preset: FloatDisplayPreset) -> String {
    displayString(using: .fromPreset(preset), labels: preset.labelStyle)
  }

  /// Formats each value and joins the labelled components with the delimiter.
  public func displayString(
    using format: FloatDisplayFormat,
    labels: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> String {
    render(using: format, with: labels, delimiter: delimiter)
  }

  package var components: [Labeled] { origin.components + size.components }
}

extension CGVector: FloatComponentsLabeled {
  public func displayString(_ preset: FloatDisplayPreset) -> String {
    displayString(using: .fromPreset(preset), labels: preset.labelStyle)
  }

  /// Formats each value and joins the labelled components with the delimiter.
  public func displayString(
    using format: FloatDisplayFormat,
    labels: AbbreviableLabel.Style = .standard,
    delimiter: String = ", ",
  ) -> String {
    render(using: format, with: labels, delimiter: delimiter)
  }

  package var components: [Labeled] {
    [
      .init("DX", value: dx),
      .init("DY", value: dy),
    ]
  }
}
