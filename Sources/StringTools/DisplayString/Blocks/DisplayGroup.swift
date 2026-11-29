//
//  DisplayGroup.swift
//  ToolKit
//
//  Created by Dave Coleman on 28/11/2026.
//

import CoreTools

/// Groups display blocks so they can share a visual label preference.
///
/// The builder inserts the group's blocks in source order, preserving their individual
/// boundaries in ``DisplayString/renderedBlocks``. Preferences reach labelled blocks inside indented sections.
public struct DisplayGroup: Sendable {
  private let content: [DisplayBlock]
  private var labelDisplayOverride: LabelDisplay?
  private var hidesLabels = false

  public init(@DisplayStringBuilder content: () -> [DisplayBlock]) {
    self.content = content()
  }

  /// Returns a copy with a default visual display for its labelled blocks.
  ///
  /// Explicit label preferences and defaults from inner groups take precedence.
  public func labelDisplay(_ display: LabelDisplay) -> Self {
    var result = self
    result.labelDisplayOverride = display
    return result
  }

  /// Applies ``Labeled/labelsHidden()`` to every labelled block in the group, including items with an explicit display preference.
  public func labelsHidden() -> Self {
    var result = self
    result.hidesLabels = true
    return result
  }

  var blocks: [DisplayBlock] {
    guard labelDisplayOverride != nil || hidesLabels else { return content }
    return content.map { $0.applyingLabelPreferences(labelDisplayOverride, hidesLabels: hidesLabels) }
  }
}

private extension DisplayBlock {
  func applyingLabelPreferences(_ display: LabelDisplay?, hidesLabels: Bool) -> Self {
    switch self {
      case .labeled(var label):
        if let display, label.labelDisplayOverride == nil {
          label = label.labelDisplay(display)
        }
        return .labeled(hidesLabels ? label.labelsHidden() : label)

      case .indented(let section):
        return .indented(
          Indented(
            section.title,
            displayStyle: section.displayStyle,
            indentation: section.indentation,
          ) {
            section.content.map { $0.applyingLabelPreferences(display, hidesLabels: hidesLabels) }
          }
        )

      default: return self
    }
  }
}
