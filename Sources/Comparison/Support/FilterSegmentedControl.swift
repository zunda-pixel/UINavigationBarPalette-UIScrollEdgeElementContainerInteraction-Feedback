import UIKit

/// The picker to place directly below the navigation bar.
///
/// It plays the same role as the filters that Music, Photos, Mail and Fitness show directly below the
/// search field.
@available(iOS 13.0, *)
final class FilterSegmentedControl: UISegmentedControl {
  init(items: [String] = ["All", "Favorites", "Recent"]) {
    super.init(items: items)
    selectedSegmentIndex = 0
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
}
