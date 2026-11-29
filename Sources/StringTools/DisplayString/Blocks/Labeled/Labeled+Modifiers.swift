//
//  Labeled+Modifiers.swift
//  ToolKit
//
//  Created by Dave Coleman on 14/4/2026.
//

import CoreTools

extension Labeled {
  /// Returns a copy with a preferred visual label display.
  ///
  /// View renderers can honour the preference while keeping the label text
  /// available for accessibility. Plain-text rendering keeps using the label.
  public func labelDisplay(_ display: LabelDisplay) -> Self {
    var result = self
    result.labelDisplayOverride = display
    return result
  }

  /// Returns a copy whose nested labelled values use the supplied label style.
  public func componentLabelStyle(_ style: AbbreviableLabel.Style) -> Self {
    var result = self
    result.componentLabelStyleOverride = style
    return result
  }

  /// Omits the outer label and its separator from text output.
  ///
  /// Component labels inside the value keep their own style. View renderers
  /// can hide the icon and retain the outer label for accessibility.
  public func labelsHidden() -> Self {
    var result = self
    result.labelIsHidden = true
    return result
  }
}
