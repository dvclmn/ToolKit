//
//  QuickBackgroundStandardSurface.swift
//  ToolKit
//
//  Created by Dave Coleman on 9/7/2026.
//

import CoreTools
import SwiftUI

/// Fallback background style for QuickBackground when liquid glass is not used
struct QuickBackgroundStandardSurface<S: Shape>: View {
  @Environment(\.backgroundMaterial) private var backgroundMaterial

  let isEnabled: Bool
  let shape: S
  let tint: AnyShapeStyle?
  let strokeIntensity: CGFloat

  var body: some View {
    shape
      .fill(backgroundColour.opacity(0.2))
      .fill(material)
//      .stroke(
//        LinearGradient.lightFalloff(
//          .white.opacity(0.08),
//          direction: .topLeading,
//          falloffAmount: 0.9,
//        ),
//        lineWidth: 1,
//      )
      .stroke(
        backgroundColour.opacity(strokeIntensity),
        lineWidth: 1,
      )
  }
}

extension QuickBackgroundStandardSurface {
  private var backgroundColour: AnyShapeStyle {
    tint ?? .clear
  }

  private var material: AnyShapeStyle {
    guard isEnabled else { return .clear }
    return AnyShapeStyle(backgroundMaterial ?? .regularMaterial)
  }
}
