import SwiftUI
import UIKit

// MARK: - Level 1 — Scroll edge effect  ✅ Works with public API
//
// Goal:
//   Behind a custom bar overlaid on a scroll view, show the system's standard variable blur and
//   gradient.
//
// Result:
//   `UIScrollEdgeElementContainerInteraction` does this completely, including shaping the effect
//   automatically to the container's descendants (labels, images, controls). This is exactly what
//   the API is for.
//
// Verdict: **No gap.** Apple's advice is correct for this level.
//
// How to check:
//   Scroll, and confirm that the blur and gradient appear as content passes behind the picker. At
//   rest the content starts below the bar, so the effect only shows once you scroll.
//
// Notes:
//   There is no reason to use the palette at this level, so there is no palette preview. To see the
//   same layout with the palette, use `Lv2 Palette`.
//   Level 2 looks at what the public API version pays to get this result.

/// Level 1: confirms that the edge effect works.
@available(iOS 26.0, *)
#Preview("Lv1 Public ✅") {
  makeNavigationController(
    rootViewController: PublicAPIViewController(Scenario(title: "Level 1"))
  )
}
