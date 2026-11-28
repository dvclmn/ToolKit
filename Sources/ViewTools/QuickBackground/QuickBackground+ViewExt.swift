//
//  QuickBackground+ViewExt.swift
//  ToolKit
//
//  Created by Dave Coleman on 9/7/2026.
//

import SwiftUI

extension View {

  /// This overload preserves rounded-rectangular container metadata for
  /// `ContainerRelativeShape` and, on macOS 26+, `ConcentricRectangle`.
  public func quickBackground<S: RoundedRectangularShapeCompatible>(
    shape: S = .rect(cornerRadius: Styles.sizeSmall),
    style: QuickBackgroundStyle = .glass(.regular),
    isEnabled: Bool = true,
  ) -> some View {
    self.modifier(
      QuickRoundedRectangularBackgroundModifier(
        isEnabled: isEnabled,
        shape: shape,
        style: style,
      )
    )
  }

  /// Applies the QuickBackground treatment to any SwiftUI `Shape`.
  ///
  /// This route intentionally skips rounded-rectangular container metadata,
  /// because arbitrary shapes cannot always describe truthful corner geometry.
  public func quickBackground<S: Shape>(
    shape: S = .rect(cornerRadius: Styles.sizeSmall),
    style: QuickBackgroundStyle = .glass(.regular),
    isEnabled: Bool = true,
  ) -> some View {
    self.modifier(
      QuickBackgroundBaseModifier(
        isEnabled: isEnabled,
        shape: shape,
        style: style,
      )
    )
  }
}
