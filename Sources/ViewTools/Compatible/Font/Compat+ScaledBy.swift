//
//  Compat+ScaledBy.swift
//  ToolKit
//
//  Created by Dave Coleman on 17/11/2026.
//

import SwiftUI

extension Font {
  public func scaledCompatible(by factor: CGFloat) -> Font {
    if #available(iOS 26.0, macOS 26.0, *) {
      return scaled(by: factor)
    }
    return self
  }
}
