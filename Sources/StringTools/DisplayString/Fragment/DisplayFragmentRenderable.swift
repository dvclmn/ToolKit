//
//  DisplayElement.swift
//  ToolKit
//
//  Created by Dave Coleman on 23/2/2026.
//

import Foundation

/// A value that can render itself as a display-string fragment.
package protocol DisplayFragmentRenderable: Sendable {
  func renderAttributed(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString
}

extension DisplayFragmentRenderable {
  /// Renders just the characters of the display fragment.
  package func render(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> String {
    String(renderAttributed(using: format, with: labelStyle, delimiter: delimiter).characters)
  }
}

extension String: DisplayFragmentRenderable {
  package func renderAttributed(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString { AttributedString(self) }
}

extension AttributedString: DisplayFragmentRenderable {
  package func renderAttributed(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString { self }
}

