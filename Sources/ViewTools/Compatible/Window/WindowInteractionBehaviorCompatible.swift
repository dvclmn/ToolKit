//
//  WindowInteractionBehaviorCompatible.swift
//  ToolKit
//
//  Created by Dave Coleman on 25/11/2026.
//

#if os(macOS)

import SwiftUI

/// Controls an interaction with the enclosing window.
public enum WindowInteractionBehaviorCompatible: Sendable {
  case automatic

  /// Explicitly enables the interaction on macOS 15 and later.
  /// On macOS 14 this defers to the window's own settings.
  case enabled

  case disabled

  @available(macOS 15, *)
  var nativeBehaviour: WindowInteractionBehavior {
    switch self {
      case .automatic: .automatic
      case .enabled: .enabled
      case .disabled: .disabled
    }
  }
}

#endif
