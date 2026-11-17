//
//  DebugFrameModifier.swift
//  BaseComponents
//
//  Created by Dave Coleman on 25/6/2025.
//

import SwiftUI

public struct DebugFrameModifier: ViewModifier {
  @Environment(\.isDebugMode) private var isDebugMode
  @Environment(\.debugLabelsHidden) private var debugLabelsHidden
  let label: String
  let labelOpacity: CGFloat
  let colour: Color

  public func body(content: Content) -> some View {
    content
      .border(colour.opacity(isDebugMode ? 0.3 : 0.0), width: 1)
      .overlay(alignment: .topLeading) {
        if isDebugMode, !debugLabelsHidden, !label.isEmpty {
          Text(label)
            .font(.caption2.scaledCompatible(by: 0.8))
            .fixedSize(horizontal: true, vertical: false)
            .foregroundStyle(colour.opacity(0.8))
            .padding(.horizontal, 2)
            .background(Color.black.opacity(0.8))
            .opacity(labelOpacity)
            .padding(2)
        }
      }
  }
}
