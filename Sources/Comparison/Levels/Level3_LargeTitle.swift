import SwiftUI
import UIKit

// MARK: - Level 3 — Order relative to a large title  △ Achievable by hand
//
// Goal:
//   On a screen with `prefersLargeTitles` enabled, the custom bar should stay below the large title.
//
// Result:
//   With the custom bar only pinned to the top of the safe area, stretching downward inverts the
//   order. The title moves down with the bar, while the custom bar outside it stays where the safe
//   area puts it, so from the top the order becomes **picker, title**.
//
//   While stretching, the bar grows but the safe area does not. Stretched by 102pt on an iOS 27.3
//   simulator, the bar's bottom edge moved from 168 to 270 while the top of the safe area stayed at
//   168.
//
//   The public API version therefore schedules a layout on every scroll, re-reads
//   `navigationBar.frame`, and moves the custom bar to the bar's bottom edge (comment 6 in
//   `PublicAPIViewController`). With that, the picker matches the bar's bottom edge in every frame
//   of the stretch. The app has to take care of the following itself.
//
//   - Reading the frame inside the scroll callback gives the previous frame's value, which is off by
//     up to about 20pt.
//   - The bar must be followed only while stretched. After the bar is hidden, or after scrolling in
//     landscape on iPhone Duo, the bottom of the bar's frame does not match the top of the safe
//     area, and following the frame would misplace the picker.
//
//   In the other direction, while a large title collapses as you scroll up, the safe area follows in
//   every frame, so the picker never leaves the bar's bottom edge. The manual inset from Level 2 is
//   the custom bar's own height, so it does not go stale when the bar's height changes.
//
// Verdict: **Partly achievable.** The position can be matched by hand; the material does not match,
//   as in Level 2.
//
// How to check:
//   Scroll down to stretch, and compare in both versions which of the picker and the title is on top.
//
// Notes:
//   The recordings were made by hand. Setting `contentOffset` from code bypasses `UIScrollView`'s
//   own handling and does not reproduce this behavior.
//   The public API recording (`Docs/lv3-public`) predates following the bar's bottom edge.

/// Level 3, public API version: re-reads the bar's bottom edge on every scroll, so the order holds
/// while stretching.
@available(iOS 26.0, *)
#Preview("Lv3 Public △") {
  makeNavigationController(
    rootViewController: PublicAPIViewController(
      Scenario(title: "Level 3", prefersLargeTitle: true)
    ),
    prefersLargeTitles: true
  )
}

/// Level 3, palette version: the bar lays the palette out as part of itself, so they move as one while
/// stretching.
@available(iOS 18.0, *)
#Preview("Lv3 Palette") {
  makeNavigationController(
    rootViewController: PaletteViewController(
      Scenario(title: "Level 3", prefersLargeTitle: true)
    ),
    prefersLargeTitles: true
  )
}
