# Reading Window Tab-Bar Visibility

Adapt a macOS window's content to its native tab bar with window-scoped state.

## Overview

`readWindowTabBarVisibility` checks whether the containing window's `NSWindow.tabbedWindows` is non-`nil`. AppKit documents this property as `nil` when the window is not showing a tab bar. The reader does not require multiple entries, so this includes a tab bar shown manually using View > Show Tab Bar when only one document is open. It measures neither the number of documents open across the app nor a SwiftUI `TabView`'s selection or visibility. Separate windows can have different values.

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

The reader uses its own containing `NSWindow`, never the application's key window. Attachment only installs observation; neither attachment nor SwiftUI's representable updates read tab state. After `NSApplication.didUpdateNotification`, the reader schedules a visibility sample on the main queue. Each sample reads the window's current `tabbedWindows` rather than retaining a group or array when windows are merged or tabs detached. It uses no polling timer or KVO.

Both visibility reads and binding writes are coalesced and deferred out of notification delivery. Only changed values are written, using the latest binding supplied by SwiftUI. The no-argument overload starts at `false`; the binding overload uses the caller's initial value until the first sample following an application update. Neither is a synchronous snapshot during initial window construction, so a brief initial presentation using that default is possible.

Observation stops when the reader detaches or is dismantled, invalidating any queued sample. A queued callback from an earlier attachment cannot sample a newly attached window or clear its pending work. While detached, the binding retains its last value. Reattachment waits for the next application update before sampling the new containing window. Removing the no-argument modifier also removes its environment override; descendants then inherit an ancestor's value or the default.

## Automatic tabbing investigation

This implementation is a candidate fix for a reported `DocumentGroup` regression in which installing either reader overload causes new documents to open as separate windows. The previous implementation accessed `window.tabGroup` synchronously during attachment, even though it deferred binding writes. Apple's SDK describes `tabGroup` as lazily created on demand, but that does not establish that accessing it caused the regression.

The candidate avoids direct `tabGroup` access and delays all tab-state sampling until after an application update notification. The SDK also describes `tabbedWindows` as a wrapper around `tabGroup.windows`; its visibility contract does not guarantee that its getter avoids lazy initialisation or other side effects. The changed getter and timing require live validation in the consuming application. An application update notification is not a documented guarantee that automatic tab placement has completed.

For an isolation check, compile the ToolKit `ViewTools` target with the Swift compilation condition `TOOLKIT_DISABLE_WINDOW_TAB_BAR_OBSERVATION` (for example, `-D TOOLKIT_DISABLE_WINDOW_TAB_BAR_OBSERVATION` in its Swift compiler flags). This retains the invisible representable and environment propagation but installs no observer and performs no tab-state reads or binding writes. The no-argument value remains `false`; the binding retains the caller's value. Compare normal document creation with this condition enabled, with the candidate reader enabled, and with the modifier removed, keeping other settings and initial values the same. Remove the condition to restore visibility reporting. This diagnostic comparison has not yet been run.

## Verify integration

Live verification in Paperbark remains required. Run the following with each overload, keeping any explicit binding local to the document root:

- Compare new-document creation with the modifier removed and installed, using the same macOS tabbing preferences. New documents must retain the baseline automatic tab placement.
- Show and hide the tab bar with only one document open; confirm that descendant environment values and, where supplied, the binding update.
- Create and close tabs, including closing down to one remaining document.
- Merge windows and detach tabs into separate windows; confirm that each reader follows its containing window.
- Keep separate windows with different tab-bar visibility; confirm independent layout and toolbar updates without flickering or focus contention.

These scenarios require live AppKit verification rather than relying solely on a preview. The candidate does not change tabbing policy, merge windows, select tabs, or request focus.
