//
//  DebugViewExts.swift
//  ToolKit
//
//  Created by Dave Coleman on 4/8/2026.
//

import SwiftUI

// MARK: - Debug Circle
extension View {
  public func debugCircle(
    _ location: CGPoint?,
    diameter: CGFloat = 10,
  ) -> some View {
    self.modifier(
      DebugCircleModifier(
        location: location,
        diameter: diameter,
      )
    )
  }
}

// MARK: - Debug Hover point
extension View {
  public func debugHoverPoint(
    _ point: CGPoint?,
    in containerSize: CGSize,
  ) -> some View {
    self.modifier(
      DebugHoverPointModifier(
        point: point,
        containerSize: containerSize,
      )
    )
  }
}
