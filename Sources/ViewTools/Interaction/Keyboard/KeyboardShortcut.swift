//
//  KeyboardShortcut.swift
//  ToolKit
//
//  Created by Dave Coleman on 16/6/2025.
//

import SwiftUI

public enum KeyboardElementDisplayStyle {
  /// E.g. Return
  case name(isAbbreviated: Bool = true)

  /// E.g. 􀅇
  case symbolLiteral

  public var isSymbol: Bool {
    if case .symbolLiteral = self { return true }
    return false
  }

  public var isAbbreviated: Bool {
    switch self {
      case .name(let abbr): return abbr
      case .symbolLiteral: return false
    }
  }
}

// TODO: Bring this back, just fiddling with modifiers
extension KeyboardShortcut {
  public func displayString(
    keyStyle: KeyboardElementDisplayStyle = .symbolLiteral,
    modifierStyle: KeyboardElementDisplayStyle = .symbolLiteral,
  ) -> String {
    let modifierString = Modifiers(from: modifiers).displayString ?? ""
    let key: String = keyString(style: keyStyle)

    return modifierString + key
  }

  private func keyString(style: KeyboardElementDisplayStyle) -> String {
    style.isSymbol
      ? String(key.symbolLiteral).uppercased()
      : key.name(isAbbreviated: style.isAbbreviated)
  }
}
