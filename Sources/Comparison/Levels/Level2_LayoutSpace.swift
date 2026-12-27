import SwiftUI
import UIKit

// MARK: - Level 2 — A custom bar that occupies layout space  △ Achievable by hand
//
// Goal:
//   Content should start below the custom bar instead of staying tucked underneath it.
//
// Result:
//   The layout is achievable, but at two costs, and the drawing does not match.
//
//   1. `UICollectionViewController` cannot be used as is. Its `view` is the collection view itself,
//      so there is nowhere to add the custom bar as a sibling, and the list has to be re-hosted as a
//      child view controller (comment 1 in `PublicAPIViewController`).
//   2. `additionalSafeAreaInsets.top` has to be set by hand to the custom bar's height (comment 4
//      there). The navigation bar's height reaches the child through the parent's safe area, so this
//      value does not go stale when the bar's height changes.
//
//   The palette version is the three lines below, with no restructuring and no inset.
//
//   ```swift
//   let palette = _UINavigationBarPalette(contentView: FilterSegmentedControl())!
//   palette.preferredHeight = scenario.barHeight
//   navigationItem._bottomPalette = palette
//   ```
//
//   The drawing does not match. Side by side on an iOS 27.0 simulator, the geometry agrees to the
//   point (in both, the control spans 124–168 and content starts at 180). In the palette version the
//   picker takes part in the navigation bar's glass material: it is translucent, with a thin
//   outline. In the public API version it is drawn as an ordinary opaque control. The container view
//   is outside the bar, so it does not form a single piece of chrome with the bar's background.
//
//   The same difference shows in the shape of the selected segment. `BarMetrics.controlHeight` is
//   44pt rather than the standard `UISegmentedControl` height of 32pt, and at that height the
//   selected segment is a squircle in the palette version and a pill in the public API version. The
//   same control at the same size is still drawn by the palette.
//
//   The edge line at the bottom of the bar can be removed with public API. With
//   `topEdgeEffect.style` left at `.automatic` the line appears only in the public API version, so
//   `ListViewController` sets `.soft`. The recording (`Docs/lv2-public`) predates that and still
//   shows the line.
//
// Verdict: **Partly achievable.** At rest, public API matches the position and size, and that still
//   holds after the bar's height changes. The material does not match.
//   Level 3 onward is about the bar in motion (stretching, search activating and dismissing) and
//   about positions that only exist inside the bar.
//
// How to check:
//   Put the two previews side by side and compare the picker's material.
//   Then compare how much code `PublicAPIViewController.swift` and `PaletteViewController.swift`
//   each need.

/// Level 2, public API version: needs the screen restructured and a manual inset.
@available(iOS 26.0, *)
#Preview("Lv2 Public △") {
  makeNavigationController(
    rootViewController: PublicAPIViewController(Scenario(title: "Level 2"))
  )
}

/// Level 2, palette version: `preferredHeight` counts toward the bar's height, so no inset is needed.
@available(iOS 18.0, *)
#Preview("Lv2 Palette") {
  makeNavigationController(
    rootViewController: PaletteViewController(Scenario(title: "Level 2"))
  )
}
