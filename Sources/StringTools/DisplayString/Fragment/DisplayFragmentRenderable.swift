//
//  DisplayElement.swift
//  ToolKit
//
//  Created by Dave Coleman on 23/2/2026.
//

import Foundation

/// A value that can render itself as a display-string fragment.
protocol DisplayFragmentRenderable: Sendable {
  func renderAttributed(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString
}

extension DisplayFragmentRenderable {
  /// Renders just the characters of the display fragment.
  func render(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> String {
    String(renderAttributed(using: format, with: labelStyle, delimiter: delimiter).characters)
  }
}

extension String: DisplayFragmentRenderable {
  func renderAttributed(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString { AttributedString(self) }
}

extension AttributedString: DisplayFragmentRenderable {
  func renderAttributed(
    using format: FloatDisplayFormat,
    with labelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString { self }
}

