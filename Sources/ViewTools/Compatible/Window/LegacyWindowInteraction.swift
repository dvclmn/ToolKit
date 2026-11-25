//
//  LegacyWindowInteraction.swift
//  ToolKit
//
//  Created by Dave Coleman on 25/11/2026.
//

#if os(macOS)
import AppKit

enum LegacyWindowInteraction {
  case styleMask(NSWindow.StyleMask)
  case fullScreen

  @MainActor
  func disable(in window: NSWindow) -> @MainActor () -> Void {
    switch self {
      case .styleMask(let mask):
        let wasPresent = window.styleMask.contains(mask)
        if wasPresent { window.styleMask.remove(mask) }
        return { [weak window] in
          if wasPresent { window?.styleMask.insert(mask) }
        }

      case .fullScreen:
        let fullScreenModes: NSWindow.CollectionBehavior = [
          .fullScreenPrimary, .fullScreenAuxiliary, .fullScreenNone,
        ]
        let originalModes = window.collectionBehavior.intersection(fullScreenModes)
        if originalModes != .fullScreenNone {
          window.collectionBehavior = window.collectionBehavior
            .subtracting(fullScreenModes)
            .union(.fullScreenNone)
        }
        return { [weak window] in
          guard let window, originalModes != .fullScreenNone else { return }
          window.collectionBehavior = window.collectionBehavior
            .subtracting(fullScreenModes)
            .union(originalModes)
        }
    }
  }
}
#endif
