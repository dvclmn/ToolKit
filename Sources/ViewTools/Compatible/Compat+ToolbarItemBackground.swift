//
//  Compat+ToolbarItemBackground.swift
//  ToolKit
//
//  Created by Dave Coleman on 21/1/2026.
//

import SwiftUI

extension ToolbarContent {
  @ToolbarContentBuilder
  public func sharedBackgroundVisibilityCompatible(_ visibility: Visibility) -> some ToolbarContent {
    // TODO: Find a fallback for backgrounds?
    if #available(macOS 26, iOS 26, *) {
      self.sharedBackgroundVisibility(visibility)
    } else {
      self
    }
  }
}
