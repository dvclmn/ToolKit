//
//  LabeledComponent.swift
//  ToolKit
//
//  Created by Dave Coleman on 12/10/2025.
//

import Foundation

/// The ordered components of a geometry value. Each inserted delimiter carries a display role.
protocol FloatComponentsLabeled: DisplayFragmentRenderable, DisplayPresetRenderable {
  var components: [Labeled] { get }
}

extension FloatComponentsLabeled {
  func renderAttributed(
    using format: FloatDisplayFormat,
    with inheritedLabelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString {
    var separator = AttributedString(delimiter)
    separator[DisplayRoleAttribute.self] = .componentDelimiter

    return components
      .map { $0.renderAttributed(using: format, with: inheritedLabelStyle, delimiter: delimiter) }
      .joined(separator: separator)
  }
}
