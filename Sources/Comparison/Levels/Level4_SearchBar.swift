import SwiftUI
import UIKit

// MARK: - Level 4 — Composing with a search bar  ✗ Not achievable
//
// Goal:
//   Place the picker directly below a search bar with `preferredSearchBarPlacement = .stacked`, and
//   show and hide it with the system's animation when search becomes active.
//   This is how the filters directly below the search field in Music, Photos, Mail and Fitness
//   behave.
//
// Result:
//   The palette has two slots inside the navigation bar. With both set on an iOS 27.0 simulator, the
//   order from the top is:
//
//       _topPalette      ← above the title
//       title
//       search bar (stacked)
//       _bottomPalette   ← below the search bar
//
//   Public API has no equivalent of either. The container view can only go at the top of the safe
//   area, outside the whole navigation bar, so it cannot go above the title or between the title and
//   the search bar. There is only one position to choose from.
//
//   Hiding during search can be matched by hand. The palette hides during search by default
//   (`_displaysWhenSearchActive`). Public API has no such setting, but changing the custom bar and
//   the inset from `UISearchControllerDelegate` callbacks matches the palette's positions both while
//   search is active and after it is dismissed (comment 5 in `PublicAPIViewController`). The
//   dismissal animation also looks nearly the same.
//
// Verdict: **Gap.** Below the search bar can be matched by hand, but nothing can be placed above the
//   title.
//
// How to check:
//   1. Compare the three previews and count the positions the picker can take.
//   2. Tap the search field to activate it.
//   3. Cancel to dismiss it.
//   4. Compare in both versions that the picker hides during search and returns to its place after
//      dismissal.

/// Level 4, public API version: the only possible position is outside the navigation bar, at the top of
/// the safe area. Hiding during search is done by hand with `UISearchControllerDelegate`.
@available(iOS 26.0, *)
#Preview("Lv4 Public ✗") {
  makeNavigationController(
    rootViewController: PublicAPIViewController(
      Scenario(title: "Level 4", usesSearchController: true)
    )
  )
}

/// Level 4, palette version, bottom slot: `_bottomPalette` goes directly below the search bar, the same
/// position as the filters in Music, Photos, Mail and Fitness.
@available(iOS 18.0, *)
#Preview("Lv4 Palette (bottom)") {
  makeNavigationController(
    rootViewController: PaletteViewController(
      Scenario(title: "Level 4", usesSearchController: true)
    )
  )
}

/// Level 4, palette version, top slot: `_topPalette` goes above the title. Public API has no way to
/// place a view here.
@available(iOS 18.0, *)
#Preview("Lv4 Palette (top)") {
  makeNavigationController(
    rootViewController: PaletteViewController(
      Scenario(
        title: "Level 4",
        usesSearchController: true,
        usesBottomPalette: false,
        usesTopPalette: true
      )
    )
  )
}
