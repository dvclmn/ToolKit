//
//  ResolvedSRGBColour.swift
//  ToolKit
//
//  Created by Dave Coleman on 25/6/2026.
//

#if os(macOS)
import AppKit
import SwiftUI

/// A concrete sRGB colour snapshot for macOS drawing recipes.
///
/// Unlike ``RGBColour``, this value has no list identity or serialisation
/// responsibilities. Equality compares just the four stored components, making
/// it suitable for deciding whether a drawing recipe needs to be redrawn.
///
/// Initialisers clamp components to `0...1`. Direct property mutations are not
/// clamped. Resolving a framework colour captures its current appearance; recreate
/// the value when the appearance changes. This is not an HDR colour container.
public struct ResolvedSRGBColour: Equatable, Sendable {
  /// The red sRGB component in `0...1`.
  public var red: Double
  /// The green sRGB component in `0...1`.
  public var green: Double
  /// The blue sRGB component in `0...1`.
  public var blue: Double
  /// The opacity component in `0...1`.
  public var alpha: Double

  public init(
    red: Double,
    green: Double,
    blue: Double,
    alpha: Double = 1.0,
  ) {
    self.red = red.clampedToUnit
    self.green = green.clampedToUnit
    self.blue = blue.clampedToUnit
    self.alpha = alpha.clampedToUnit
  }
}

// MARK: - Convenience inits
extension ResolvedSRGBColour {
  public init(
    white: Double,
    alpha: Double = 1.0,
  ) {
    self.init(red: white, green: white, blue: white, alpha: alpha)
  }

  public init(
    hue: Double,
    saturation: Double,
    brightness: Double,
    alpha: Double = 1.0,
  ) {
    self.init(
      NSColor(
        calibratedHue: CGFloat(hue.clampedToUnit),
        saturation: CGFloat(saturation.clampedToUnit),
        brightness: CGFloat(brightness.clampedToUnit),
        alpha: CGFloat(alpha.clampedToUnit),
      )
    )
  }

  /// Captures a SwiftUI colour through AppKit's current appearance.
  ///
  /// This does not resolve against a supplied SwiftUI `EnvironmentValues`.
  public init(_ colour: Color) {
    self.init(NSColor(colour))
  }

  /// Converts an AppKit colour to sRGB components.
  ///
  /// The colour must support RGB conversion. Pattern colours are not supported.
  public init(_ colour: NSColor) {
    let converted = colour.usingColorSpace(.sRGB) ?? colour

    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0
    var alpha: CGFloat = 0

    converted.getRed(&red, green: &green, blue: &blue, alpha: &alpha)

    self.init(
      red: Double(red),
      green: Double(green),
      blue: Double(blue),
      alpha: Double(alpha),
    )
  }

  /// Returns a copy with the supplied opacity, clamping all components.
  public func withAlpha(_ alpha: Double) -> Self {
    Self(red: red, green: green, blue: blue, alpha: alpha)
  }
}

extension ResolvedSRGBColour {
  public static let black = Self(white: 0.0)
  public static let white = Self(white: 1.0)
  public static let clear = Self(white: 0.0, alpha: 0.0)
  public static let grey = Self(white: 0.5)
}

extension ResolvedSRGBColour {
  /// The AppKit representation used when drawing the resolved colour.
  public var nsColour: NSColor {
    NSColor(
      calibratedRed: CGFloat(red),
      green: CGFloat(green),
      blue: CGFloat(blue),
      alpha: CGFloat(alpha),
    )
  }

  /// The Core Graphics representation of the resolved colour.
  public var cgColour: CGColor {
    CGColor(
      red: CGFloat(red),
      green: CGFloat(green),
      blue: CGFloat(blue),
      alpha: CGFloat(alpha),
    )
  }
}

extension Double {
  fileprivate var clampedToUnit: Double {
    min(max(self, 0.0), 1.0)
  }
}

#endif
