//
//  Codable+Ext.swift
//  ToolKit
//
//  Created by Dave Coleman on 19/11/2025.
//

import CoreTools
import SwiftUI

extension Color {
  init(codableColour: SystemColour) {
    self = codableColour.toColour
  }
}

extension ColourDescriptor {

  public var swiftUIColor: Color? {
    switch self {
      case .hex(let hex): Color(hex: hex)

      case .rgb(let model):
        Color(
          red: model.red,
          green: model.green,
          blue: model.blue,
          opacity: model.alpha,
        )

      case .rgbRaw(let r, let g, let b, let opacity):
        Color(
          Color.RGBColorSpace.sRGB,
          red: r,
          green: g,
          blue: b,
          opacity: opacity,
        )

      case .hsv(let model):
        Color(
          hue: model.hue,
          saturation: model.saturation,
          brightness: model.brightness,
          opacity: model.alpha,
        )
      case .hsvRaw(let h, let s, let v, let opacity):
        Color(
          hue: h,
          saturation: s,
          brightness: v,
          opacity: opacity,
        )

      case .grey(let value, let opacity):
        Color(
          hue: 0,
          saturation: 0,
          brightness: value,
          opacity: opacity,
        )

      case .system(let system, let opacity): system.toColour.opacity(opacity)

    }
  }
}
