//
//  DisplayRenderable.swift
//  ToolKit
//
//  Created by Dave Coleman on 12/1/2026.
//

/// A value that can render itself using a ``FloatDisplayPreset``.
///
/// The standard display string is derived from the preset method.
public protocol DisplayPresetRenderable: Sendable {
  func displayString(_ preset: FloatDisplayPreset) -> String
}

extension DisplayPresetRenderable {
  /// Renders the value using the `.standard` preset.
  public var displayString: String {
    displayString(.standard)
  }

  @available(
    *, deprecated,
    message: "This overload always uses .wholeNumber. Use displayString(.wholeNumber) or supply a FloatDisplayFormat for custom precision."
  )
  public func displayString(places: Int) -> String {
    displayString(.wholeNumber)
  }
}
