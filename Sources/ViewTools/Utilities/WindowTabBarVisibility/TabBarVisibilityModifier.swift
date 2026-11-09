//
//  TabBarVisibilityModifier.swift
//  ToolKit
//
//  Created by Dave Coleman on 9/11/2026.
//

#if os(macOS)

import SwiftUI

@MainActor
struct WindowTabBarVisibilityModifier: ViewModifier {
  @State private var isTabBarVisible = false

  func body(content: Content) -> some View {
    content.readWindowTabBarVisibility($isTabBarVisible)
  }
}

#endif
