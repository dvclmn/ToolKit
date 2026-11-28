//
//  QuickBackground+Style.swift
//  ToolKit
//
//  Created by Dave Coleman on 6/9/2026.
//

import SwiftUI

public enum QuickBackgroundStyle: Sendable {
  case glass(GlassTypeCompatible?)
  case standard(tint: AnyShapeStyle?)

  public static func standard(colour tintColour: Color?) -> Self {
    .standard(tint: .init(tintColour))
  }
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
