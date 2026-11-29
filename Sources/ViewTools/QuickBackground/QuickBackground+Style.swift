//
//  QuickBackground+Style.swift
//  ToolKit
//
//  Created by Dave Coleman on 6/9/2026.
//

import SwiftUI

public enum QuickBackgroundStyle: Sendable {
  case glass(GlassTypeCompatible?)
  case standard(
    tint: AnyShapeStyle? = nil,
    strokeIntensity: CGFloat = 0.35
  )

  public static let glassRegular: Self = .glass(.regular)
}

extension QuickBackgroundStyle {
  var glassEffect: GlassTypeCompatible? {
    if case let .glass(glass) = self {
      return glass
    }
    return nil
  }


}
