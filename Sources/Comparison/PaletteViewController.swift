import UIKit
import UIKitCorePrivate

/// Implementation using `_UINavigationBarPalette` (the reference).
///
/// The palette is owned by `UINavigationItem`, and `UINavigationBar` lays it out as part of itself
/// through `_UINavigationBarLayoutParticipating` (`-updateLayoutData:layoutWidth:`). The bar takes care
/// of everything below, so this class has nothing to reconcile.
///
/// - Counting toward the safe area (it is part of the bar's height, Level 2)
/// - Following while a large title stretches (Level 3)
/// - Its order relative to a stacked search bar (Level 4)
@available(iOS 18.0, *)
final class PaletteViewController: ListViewController {
  private let scenario: Scenario

  init(_ scenario: Scenario) {
    self.scenario = scenario
    super.init(title: scenario.title)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()

    // This is the whole implementation. No restructuring, and no insets to work out.
    //
    // The palette stretches contentView to the full width, so contentView supplies the side margins.
    // There is a private `_contentViewMarginType` property, but trying values 0–5 produced no
    // observable change.
    if scenario.usesBottomPalette {
      let bottomPalette = _UINavigationBarPalette(contentView: BarContentView())!
      bottomPalette.preferredHeight = scenario.barHeight
      navigationItem._bottomPalette = bottomPalette
    }

    if scenario.usesSearchController {
      navigationItem.searchController = UISearchController(searchResultsController: nil)
      navigationItem.preferredSearchBarPlacement = .stacked
    }

    // The palette has two slots inside the navigation bar, top and bottom.
    // Public API has no equivalent of either.
    if scenario.usesTopPalette {
      let topPalette = _UINavigationBarPalette(
        contentView: BarContentView(items: ["Newest", "Oldest"])
      )!
      topPalette.preferredHeight = scenario.barHeight
      navigationItem._topPalette = topPalette
    }

    if scenario.prefersLargeTitle {
      navigationItem.largeTitleDisplayMode = .always
    }
  }
}
