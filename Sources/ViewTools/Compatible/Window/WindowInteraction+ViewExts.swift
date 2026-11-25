//
//  Compat+WindowInteraction.swift
//  ToolKit
//
//  Created by Dave Coleman on 25/11/2026.
//

#if os(macOS)
import AppKit
import SwiftUI

extension View {
  /// Configures minimising for the enclosing window. Apply once at the scene's content root.
  @ViewBuilder
  public func windowMinimizeBehaviorCompatible(_ behaviour: WindowInteractionBehaviorCompatible) -> some View
  {
    if #available(macOS 15, *) {
      windowMinimizeBehavior(behaviour.nativeBehaviour)
    } else {
      legacyWindowInteraction(.styleMask(.miniaturizable), behaviour: behaviour)
    }
  }

  /// Configures resizing for the enclosing window. Apply once at the scene's content root.
  @ViewBuilder
  public func windowResizeBehaviorCompatible(_ behaviour: WindowInteractionBehaviorCompatible) -> some View {
    if #available(macOS 15, *) {
      windowResizeBehavior(behaviour.nativeBehaviour)
    } else {
      legacyWindowInteraction(.styleMask(.resizable), behaviour: behaviour)
    }
  }

  /// Configures full screen for the enclosing window. Apply once at the scene's content root.
  @ViewBuilder
  public func windowFullScreenBehaviorCompatible(
    _ behaviour: WindowInteractionBehaviorCompatible
  ) -> some View {
    if #available(macOS 15, *) {
      windowFullScreenBehavior(behaviour.nativeBehaviour)
    } else {
      legacyWindowInteraction(.fullScreen, behaviour: behaviour)
    }
  }

  private func legacyWindowInteraction(
    _ interaction: LegacyWindowInteraction,
    behaviour: WindowInteractionBehaviorCompatible,
  ) -> some View {
    background {
      LegacyWindowInteractionBridge(interaction: interaction, isDisabled: behaviour == .disabled)
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
    }
  }
}

#endif
