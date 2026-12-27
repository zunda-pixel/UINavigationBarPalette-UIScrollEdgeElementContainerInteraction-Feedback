import UIKit

/// A container that gives the picker its margins.
///
/// The palette stretches `contentView` to the bar's full width, so the margins have to be supplied
/// here. Both the palette version and the public API version go through this view, so their margins
/// match exactly.
///
/// The top and bottom are constrained too, to give this view a definite vertical content size. With
/// only centerY, the picker stretches to the container's full height and its capsule corners are drawn
/// distorted.
@available(iOS 13.0, *)
final class BarContentView: UIView {
  let segmentedControl: FilterSegmentedControl

  init(items: [String] = ["All", "Favorites", "Recent"]) {
    self.segmentedControl = FilterSegmentedControl(items: items)
    super.init(frame: .zero)

    segmentedControl.translatesAutoresizingMaskIntoConstraints = false
    addSubview(segmentedControl)

    // Each side uses the larger of the margin and the safe area, the way an `insetGrouped` list places
    // its cards. On iPhone Duo a vertical bar occupies one side only, and with the margin alone the
    // picker would run underneath it.
    let leading = segmentedControl.leadingAnchor.constraint(
      equalTo: leadingAnchor,
      constant: BarMetrics.horizontalMargin
    )
    let trailing = segmentedControl.trailingAnchor.constraint(
      equalTo: trailingAnchor,
      constant: -BarMetrics.horizontalMargin
    )
    leading.priority = .defaultHigh
    trailing.priority = .defaultHigh

    NSLayoutConstraint.activate([
      leading,
      trailing,
      segmentedControl.leadingAnchor.constraint(
        greaterThanOrEqualTo: safeAreaLayoutGuide.leadingAnchor
      ),
      segmentedControl.trailingAnchor.constraint(
        lessThanOrEqualTo: safeAreaLayoutGuide.trailingAnchor
      ),
      segmentedControl.topAnchor.constraint(
        equalTo: topAnchor,
        constant: BarMetrics.topMargin
      ),
      segmentedControl.heightAnchor.constraint(
        equalToConstant: BarMetrics.controlHeight
      ),
      segmentedControl.bottomAnchor.constraint(
        equalTo: bottomAnchor,
        constant: -BarMetrics.bottomMargin
      ),
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
}
