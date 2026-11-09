//
//  TabBarVisibility+ViewExts.swift
//  ToolKit
//
//  Created by Dave Coleman on 9/11/2026.
//

#if os(macOS)
import SwiftUI

extension View {
  /// Provides the containing window's native tab-bar visibility to descendants.
  ///
  /// Install this once on each window's root content. Descendants can read
  /// `@Environment(\.isWindowTabBarVisible)` without owning a binding.
  ///
  /// ```swift
  /// DocumentGroup(newDocument: MyDocument()) { file in
  ///   EditorView(document: file.$document)
  ///     .readWindowTabBarVisibility()
  /// }
  /// ```
  ///
  /// Each modifier instance owns independent state, initially `false`. The
  /// value describes the native window tab bar, including one shown manually
  /// for a single document; it does not describe a SwiftUI `TabView`.
  /// Sampling starts after AppKit's next application window update, not during
  /// attachment, so descendants initially receive `false`.
  ///
  /// Environment values flow into the modified content, not back into the
  /// view whose `body` installs this modifier. Use the binding overload when
  /// that view also needs the value directly.
  ///
  /// See <doc:WindowTabBarVisibility> for state ownership and update behaviour.
  @MainActor
  public func readWindowTabBarVisibility() -> some View {
    modifier(WindowTabBarVisibilityModifier())
  }

  /// Reads native tab-bar visibility into a binding and the content's environment.
  ///
  /// Use this overload when the installing view needs the value directly as
  /// well as providing it to descendants through `isWindowTabBarVisible`.
  ///
  /// ```swift
  /// @State private var isTabBarVisible = false
  ///
  /// var body: some View {
  ///   EditorView()
  ///     .toolbarBackground(
  ///       isTabBarVisible ? .visible : .hidden,
  ///       for: .windowToolbar
  ///     )
  ///     .readWindowTabBarVisibility($isTabBarVisible)
  /// }
  /// ```
  ///
  /// - Parameter isVisible: Writable state owned by this window's content.
  ///   Treat it as reader output, not a way to show or hide the tab bar.
  /// - Important: Never share this binding between separate windows, including
  ///   through `@State` on an `App`. Readers with different visibility values
  ///   can repeatedly overwrite each other and trigger UI update loops.
  ///
  /// Visibility is sampled using `NSWindow.tabbedWindows != nil`, asynchronously
  /// on the main queue after AppKit's application window updates. Attachment
  /// itself does not sample tab state. Until the first sample, and while detached,
  /// the binding retains its existing value. Only changed values are written.
  ///
  /// See <doc:WindowTabBarVisibility> for environment scope and lifecycle details.
  @MainActor
  public func readWindowTabBarVisibility(_ isVisible: Binding<Bool>) -> some View {
    environment(\.isWindowTabBarVisible, isVisible.wrappedValue)
      .background {
        WindowTabBarVisibilityReader(isVisible: isVisible)
          .frame(width: 0, height: 0)
          .allowsHitTesting(false)
          .accessibilityHidden(true)
      }
  }
}

#endif
