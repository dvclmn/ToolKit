//
//  DebugFrame+ViewExts.swift
//  ToolKit
//
//  Created by Dave Coleman on 18/11/2026.
//

import SwiftUI

// To see frames, ensure modifier `isDebugMode(_:)` is placed
// higher up view tree, and mode is set to true
extension View {
  public func debugFrame(
    _ text: String,
    colour: Color,
    labelOpacity: CGFloat = 0.85,
  ) -> some View {
    self.modifier(
      DebugFrameModifier(
        label: text,
        labelOpacity: labelOpacity,
        colour: colour,
      )
    )
  }

  public func debugFrame(
    colour: Color,
    labelOpacity: CGFloat = 0.85,
  ) -> some View {
    debugFrame(
      "",
      colour: colour,
      labelOpacity: labelOpacity,
    )
  }

}
