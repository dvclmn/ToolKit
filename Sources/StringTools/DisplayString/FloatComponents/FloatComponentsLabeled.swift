//
//  LabeledComponent.swift
//  ToolKit
//
//  Created by Dave Coleman on 12/10/2025.
//

import Foundation

/// Ordered labelled components shared by geometry types in StringTools and ViewTools.
package protocol FloatComponentsLabeled: DisplayFragmentRenderable, DisplayPresetRenderable {
  var components: [Labeled] { get }
}

extension FloatComponentsLabeled {
  package func renderAttributed(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString {
    var separator = AttributedString(delimiter)
    separator[DisplayRoleAttribute.self] = .componentDelimiter

    return components
      .map { $0.renderAttributed(using: format, with: labelStyle, delimiter: delimiter) }
      .joined(separator: separator)
  }
}
