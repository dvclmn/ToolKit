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
  package func render(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> String {
    components
      .map { $0.render(using: format, with: labelStyle, delimiter: delimiter) }
      .joined(separator: delimiter)
  }
}
