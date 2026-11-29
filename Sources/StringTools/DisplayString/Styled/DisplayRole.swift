//
//  DisplayRole.swift
//  ToolKit
//
//  Created by Dave Coleman on 29/11/2026.
//

import Foundation

/// The role a run of text plays in formatted display output.
public enum DisplayRole: Hashable, Sendable {
  /// A delimiter inserted between components of a value, such as the x in dimensions.
  case componentDelimiter
}

/// Carries a display role so renderers can choose how to present the run.
public enum DisplayRoleAttribute: AttributedStringKey {
  public typealias Value = DisplayRole
  public static let name = "com.dvclmn.toolkit.display-string.role"
}
