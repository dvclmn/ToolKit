//
//  TabBarVisibilityView.swift
//  ToolKit
//
//  Created by Dave Coleman on 9/11/2026.
//

#if os(macOS)
import SwiftUI

@MainActor
final class WindowTabBarVisibilityView: NSView {
  var isVisible: Binding<Bool>?
  private var isObserving = false
  private var pendingSampleID: UUID?

  override func viewDidMoveToWindow() {
    super.viewDidMoveToWindow()
    stopObserving()
    guard window != nil, isVisible != nil else { return }

    #if TOOLKIT_DISABLE_WINDOW_TAB_BAR_OBSERVATION
    // Diagnostic control: retain the representable without tab reads or writes.
    return
    #else
    // AppKit posts this after updating its windows. Observing the application
    // also covers tab-group changes involving an unselected document window.
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(refreshVisibility),
      name: NSApplication.didUpdateNotification,
      object: NSApp
    )
    isObserving = true
    // Do not read tab state here, even to decide whether to schedule a write.
    // Wait for AppKit's next completed application window update.
    #endif
  }

  func stopObserving() {
    NotificationCenter.default.removeObserver(
      self,
      name: NSApplication.didUpdateNotification,
      object: nil
    )
    isObserving = false
    pendingSampleID = nil
  }

  @objc private func refreshVisibility() {
    guard isObserving, pendingSampleID == nil, let window else { return }

    let sampleID = UUID()
    pendingSampleID = sampleID
    // Defer both the getter and the write out of AppKit's notification delivery.
    DispatchQueue.main.async { [weak self, weak window] in
      guard let self, self.pendingSampleID == sampleID else { return }
      self.pendingSampleID = nil
      guard self.isObserving, let window, self.window === window,
            let binding = self.isVisible
              else { return }

      // AppKit documents nil when no tab bar is showing; do not count tabs,
      // since a manually shown tab bar can contain just one window.
      // This contract does not guarantee that the getter has no side effects.
      let value = window.tabbedWindows != nil
      if binding.wrappedValue != value {
        binding.wrappedValue = value
      }
    }
  }
}

#endif
