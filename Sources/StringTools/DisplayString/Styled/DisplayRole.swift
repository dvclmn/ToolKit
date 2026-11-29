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

/// Identifies semantic runs in attributed display output.
///
/// Read `run[DisplayRoleAttribute.self]` while iterating an attributed
/// string’s runs. The component renderer marks the full inserted delimiter,
/// including its spaces. Label/value separators receive no role.
public enum DisplayRoleAttribute: AttributedStringKey {
  public typealias Value = DisplayRole
  public static let name = "com.dvclmn.toolkit.display-string.role"
}
