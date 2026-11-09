# Reading Window Tab-Bar Visibility

Adapt a macOS window's content to its native tab bar with window-scoped state.

## Overview

`readWindowTabBarVisibility` reads the containing window's `NSWindowTabGroup.isTabBarVisible`. This includes a tab bar shown manually using View > Show Tab Bar when only one document is open. It measures neither the number of documents open across the app nor a SwiftUI `TabView`'s selection or visibility. Separate windows can have different values.

Both overloads populate `EnvironmentValues.isWindowTabBarVisible` for their modified content. The environment key defaults to `false`; reading it alone does not install observation. The reader modifiers are available on macOS.

## Let the modifier own the state

Install the no-argument modifier once on each window's root content. Each modifier instance owns independent state, so it is suitable for a `DocumentGroup` or `WindowGroup` content closure.

```swift
DocumentGroup(newDocument: MyDocument()) { file in
  EditorView(document: file.$document)
    .readWindowTabBarVisibility()
}
```

A descendant can then adapt its presentation:

```swift
struct EditorChrome: View {
  @Environment(\.isWindowTabBarVisible) private var isTabBarVisible

  var body: some View {
    CanvasContent()
      .toolbarBackground(
        isTabBarVisible ? .visible : .hidden,
        for: .windowToolbar
      )
  }
}
```

`MyDocument`, `EditorView` and `CanvasContent` represent your application's types.

## Use a binding when the installing view needs the value

Environment values flow down into modified content. An `@Environment` property on the view that installs the modifier reads from that view's ancestors, not from a modifier inside its own `body`. Use the binding overload for that view's own decisions; descendants still receive the environment value automatically.

```swift
struct DocumentRoot: View {
  @State private var isTabBarVisible = false

  var body: some View {
    EditorChrome()
      .toolbarBackground(
        isTabBarVisible ? .visible : .hidden,
        for: .windowToolbar
      )
      .readWindowTabBarVisibility($isTabBarVisible)
  }
}
```

The binding is output from the reader. Writing to it does not show or hide the native tab bar, and the reader can overwrite such a write on its next refresh. Supply writable state rather than a constant binding.

## Keep ownership local to each window

Do not declare the reader's binding state on `App` or in a shared application model and pass it to every document window. If one window reports `true` and another reports `false`, both readers can repeatedly overwrite the same value. Their changed-value checks cannot resolve that disagreement, and dependent toolbar or layout changes can flicker.

Declare state inside the document's root `View`, or use the no-argument modifier. This isolates the state even though AppKit's update notification is application-wide. Install one reader per window root and let descendants consume its environment value; additional readers in child views are unnecessary.

This ownership issue can explain repeated UI updates. It does not by itself establish why a new document opens in a separate window rather than a tab. The reader does not set tabbing policy, select tabs, or request window focus.

## Understand update timing

The reader uses its own containing `NSWindow`, never the application's key window. It checks visibility on attachment and after `NSApplication.didUpdateNotification`, re-reading the current tab group rather than retaining an old group when windows are merged or tabs detached. It uses no polling timer and does not depend on undocumented KVO compliance for `isTabBarVisible`.

Binding writes are coalesced and deferred to the main queue so they occur outside the current view update pass. Only changed values are written. The no-argument overload starts at `false`; the binding overload uses the caller's initial value. Neither is a synchronous snapshot during initial window construction, so a brief initial presentation using that default is possible.

Observation stops when the reader detaches or is dismantled. While detached, the binding retains its last value. Reattachment refreshes it from the new containing window. Removing the no-argument modifier also removes its environment override; descendants then inherit an ancestor's value or the default.

## Verify integration

When checking an app integration, exercise Show/Hide Tab Bar with one document, opening and closing tabs, merging and detaching windows, and two separate windows with different tab-bar visibility. Confirm that each window adapts independently. Also check normal document creation and focus behaviour; these scenarios require live AppKit verification rather than relying solely on a preview.
