import SwiftUI
import UIKit

// MARK: - Level 5 — The real use case (FB22730304)  △ Position achievable by hand
//
// Goal:
//   A large title, a stacked search bar, and a picker directly below it.
//   This is the pattern Music, Photos, Mail and Fitness use, and exactly what the app behind
//   FB22730304 needs.
//
//   It combines Level 3 with Level 4 (below the search bar), so this pair alone shows most of the
//   handwork and most of what still differs.
//
// Verdict: **Partly achievable.** The position can be matched by hand, but the picker's material
//   does not match. The picker also does not hide together with the navigation bar, and the large
//   title can stop partway open (step 5).
//
// How to check (put both previews side by side and go in this order):
//   1. At rest, compare where the picker sits relative to the search field.
//   2. Stretch downward and check that both keep the order title, search bar, picker (as in Level 3).
//   3. Scroll up until the large title goes inline.
//   4. Activate the search field, then dismiss it. The picker hides during search and comes back
//      afterwards (as in Level 4).
//   5. Collapse the large title, drag back, and let go shortly before it is fully open. The palette
//      version finishes opening; the public API version stops where you let go. The extra top inset
//      that makes room for the picker causes this (comment 4 in `PublicAPIViewController`).
//   6. Compare the picker's material (as in Level 2).

/// Level 5, public API version.
@available(iOS 26.0, *)
#Preview("Lv5 Public △") {
  makeNavigationController(
    rootViewController: PublicAPIViewController(
      Scenario(
        title: "Level 5",
        prefersLargeTitle: true,
        usesSearchController: true
      )
    ),
    prefersLargeTitles: true
  )
}

/// Level 5, palette version.
@available(iOS 18.0, *)
#Preview("Lv5 Palette") {
  makeNavigationController(
    rootViewController: PaletteViewController(
      Scenario(
        title: "Level 5",
        prefersLargeTitle: true,
        usesSearchController: true
      )
    ),
    prefersLargeTitles: true
  )
}
