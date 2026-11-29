//
//  DisplayFragment.swift
//  ToolKit
//
//  Created by Dave Coleman on 14/4/2026.
//
import Foundation

/// A value used as the content of a text block or as the value in a labelled pair.
/// It can render to one or more lines.
///
/// `DisplayFragment` stores any value that can render itself with a
/// ``FloatDisplayFormat``, label style, and delimiter. This lets
/// ``DisplayBlock`` and ``Labeled`` keep a single value type instead of carrying
/// generic parameters through the display-string tree.
public struct DisplayFragment: DisplayFragmentRenderable {
  private let _render: @Sendable (FloatDisplayFormat, AbbreviableLabel.Style, String) -> AttributedString

  /// Wraps a renderable value.
  private init<R: DisplayFragmentRenderable>(_ base: R) {
    self._render = { format, inheritedLabelStyle, delimiter in
      base.renderAttributed(using: format, with: inheritedLabelStyle, delimiter: delimiter)
    }
  }

  init(_ scalar: some FloatFormattable) {
    _render = { format, _, _ in AttributedString(scalar.displayString(using: format)) }
  }

  /// Renders the stored value using the supplied formatting context.
  @_spi(Internal) public func renderAttributed(
    using format: FloatDisplayFormat,
    with inheritedLabelStyle: AbbreviableLabel.Style,
    delimiter: String,
  ) -> AttributedString {
    _render(format, inheritedLabelStyle, delimiter)
  }
}

extension DisplayFragment {
  /// Preserves attributes in attributed strings and defers formatting of supported numeric and geometry values until rendering. Other values use their textual description.
  public static func make(from value: Any?) -> DisplayFragment {
    switch value {
      case let fragment as DisplayFragment:
        return fragment

      case let scalar as any FloatFormattable:
        return DisplayFragment(scalar)

      case let val as any DisplayFragmentRenderable:
        return DisplayFragment(val)

      case let val as [CustomStringConvertible]:
        let values = val.enumerated().map { _, item in
          "  " + item.description.replacingOccurrences(of: "\n", with: "\n  ")
        }.joined(",\n\n")

        let joined = """
          [
          \(values)
          ]
          """

        return DisplayFragment("\n" + joined)

      case let val as CustomStringConvertible:
        return DisplayFragment(val.description)

      default: return DisplayFragment(String(describing: value))
    }
  }
}
