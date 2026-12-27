import UIKit

/// Settings that give both implementations the same conditions.
///
/// The palette version (`PaletteViewController`) and the public API version
/// (`PublicAPIViewController`) take this same `Scenario`. The previews for each level differ only in
/// which options they enable.
@available(iOS 18.0, *)
struct Scenario: Sendable {
  /// The navigation bar's title.
  var title: String = "Title"

  /// The height of the custom bar (the area that holds the picker).
  ///
  /// See `BarMetrics` for the breakdown.
  var barHeight: CGFloat = BarMetrics.barHeight

  /// Whether to enable `prefersLargeTitles`. The bar's height then changes continuously with scrolling.
  var prefersLargeTitle: Bool = false

  /// Whether to add a search bar with `preferredSearchBarPlacement = .stacked`.
  var usesSearchController: Bool = false

  /// Whether to put the picker in the bar's lower slot (`_bottomPalette`).
  ///
  /// With a stacked search bar, this is directly below it.
  var usesBottomPalette: Bool = true

  /// Whether to put a picker in the bar's upper slot (`_topPalette`), above the title.
  ///
  /// These two options affect only the palette version, because public API has no way to place a view
  /// inside the navigation bar. That they have no effect there is the point of Level 4.
  var usesTopPalette: Bool = false
}

@available(iOS 18.0, *)
@MainActor
func makeNavigationController(
  rootViewController: UIViewController,
  prefersLargeTitles: Bool = false
) -> UINavigationController {
  let navigationController = UINavigationController(rootViewController: rootViewController)
  navigationController.navigationBar.prefersLargeTitles = prefersLargeTitles
  return navigationController
}
