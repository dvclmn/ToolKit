//
//  LegacyWindowBridge.swift
//  ToolKit
//
//  Created by Dave Coleman on 25/11/2026.
//

#if os(macOS)
import SwiftUI
struct LegacyWindowInteractionBridge: NSViewRepresentable {
  let interaction: LegacyWindowInteraction
  let isDisabled: Bool

  func makeNSView(context: Context) -> WindowObserver {
    WindowObserver(interaction: interaction)
  }

  func updateNSView(_ view: WindowObserver, context: Context) {
    view.isDisabled = isDisabled
    view.scheduleUpdate()
  }

  static func dismantleNSView(_ view: WindowObserver, coordinator: ()) {
    view.isDisabled = false
    view.scheduleUpdate()
  }

  final class WindowObserver: NSView {
    let interaction: LegacyWindowInteraction
    var isDisabled = false

    private weak var configuredWindow: NSWindow?
    private var restore: (@MainActor () -> Void)?
    private var updateScheduled = false

    init(interaction: LegacyWindowInteraction) {
      self.interaction = interaction
      super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
      return nil
    }

    override func viewDidMoveToWindow() {
      super.viewDidMoveToWindow()
      scheduleUpdate()
    }

    func scheduleUpdate() {
      guard !updateScheduled else { return }
      updateScheduled = true

      // Setting styleMask can update the window hierarchy. Wait until the
      // current AppKit attachment or SwiftUI update has finished.
      DispatchQueue.main.async {
        self.updateScheduled = false
        self.updateWindow()
      }
    }

    private func updateWindow() {
      let target = isDisabled ? window : nil
      guard configuredWindow !== target || (target == nil && restore != nil) else { return }

      restore?()
      configuredWindow = target
      restore = target.map { interaction.disable(in: $0) }
    }
  }
}
#endif
