import UIKit

/// Implementation using `UIScrollEdgeElementContainerInteraction` (the best reproduction with public
/// API only).
///
/// In the iOS 27.1 SDK, the entire public surface is these two properties.
///
/// ```objc
/// @interface UIScrollEdgeElementContainerInteraction : NSObject <UIInteraction>
/// @property (nonatomic, nullable, weak) UIScrollView *scrollView;
/// @property (nonatomic) UIRectEdge edge;
/// @end
/// ```
///
/// The header describes its purpose as "Any descendants of this view that should affect the shape of
/// the edge effect ... will automatically do so." It is a mechanism for letting views take part in the
/// shape of the scroll edge effect, and it does that job completely (Level 1).
///
/// Everything the palette gets from being inside the bar has to be done by hand in this class instead.
/// Comments 1–6 in `viewDidLoad` below break that work down.
final class PublicAPIViewController: UIViewController {
  private let scenario: Scenario
  private let listViewController: ListViewController
  private let barContainerView = UIView()
  private let barContentView = BarContentView()
  private lazy var barTopConstraint = barContainerView.topAnchor.constraint(
    equalTo: view.safeAreaLayoutGuide.topAnchor
  )

  init(_ scenario: Scenario) {
    self.scenario = scenario
    self.listViewController = ListViewController(title: scenario.title)
    super.init(nibName: nil, bundle: nil)
    title = scenario.title
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemGroupedBackground

    // 1. Re-host the list as a child view controller.
    //    `UICollectionViewController`'s `view` is the collection view itself, so there is nowhere to add
    //    the custom bar as a sibling. The palette does not need this change.
    //
    //    `setContentScrollView(_:for:)` names the scroll view the navigation bar tracks, as in the
    //    structure DTS suggested. UIKit finds the child's collection view on its own, so without this
    //    call the large title still collapses and no coordinate changes (measured on an iOS 27.3
    //    simulator).
    addChild(listViewController)
    listViewController.view.frame = view.bounds
    listViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    view.addSubview(listViewController.view)
    listViewController.didMove(toParent: self)
    setContentScrollView(listViewController.collectionView, for: .top)

    // 2. Pin the custom bar to the top of the safe area.
    //    `safeAreaLayoutGuide.topAnchor` follows the navigation bar's bottom edge. At rest it matches
    //    that edge after a large title collapses and after search activates or dismisses.
    //    While stretching downward, though, only the bar grows and the safe area does not change, so
    //    this view stays put and, left alone, ends up above the title (6 compensates for that).
    //    Hiding the navigation bar does not hide this view either; it stays on screen.
    barContainerView.translatesAutoresizingMaskIntoConstraints = false
    barContentView.translatesAutoresizingMaskIntoConstraints = false
    barContainerView.addSubview(barContentView)
    view.addSubview(barContainerView)

    NSLayoutConstraint.activate([
      barTopConstraint,
      barContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      barContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      barContainerView.heightAnchor.constraint(equalToConstant: scenario.barHeight),

      // The picker goes in the shared BarContentView so its margins match the palette version.
      barContentView.topAnchor.constraint(equalTo: barContainerView.topAnchor),
      barContentView.leadingAnchor.constraint(equalTo: barContainerView.leadingAnchor),
      barContentView.trailingAnchor.constraint(equalTo: barContainerView.trailingAnchor),
      barContentView.bottomAnchor.constraint(equalTo: barContainerView.bottomAnchor),
    ])

    // 3. This is the only part the public API provides, and it does this job correctly.
    let interaction = UIScrollEdgeElementContainerInteraction()
    interaction.scrollView = listViewController.collectionView
    interaction.edge = .top
    barContainerView.addInteraction(interaction)

    // 4. The navigation bar does not know the custom bar's height, so push the inset down by hand.
    //    Only the custom bar's own height is set here. The navigation bar's height reaches the child
    //    through the parent's safe area, so this value does not go stale when the bar's height changes.
    //    It only needs updating when the custom bar's own height changes.
    //    The inset has a side effect at Level 5: letting go of a drag shortly before the large title
    //    is fully open leaves it there instead of finishing. `contentInset` does the same.
    listViewController.additionalSafeAreaInsets.top = scenario.barHeight

    if scenario.usesSearchController {
      // 5. Hide the custom bar during search. The palette does this by default, but public API has no
      //    such setting, so show and hide it from the search controller's callbacks.
      let searchController = UISearchController(searchResultsController: nil)
      searchController.delegate = self
      navigationItem.searchController = searchController
      navigationItem.preferredSearchBarPlacement = .stacked
    }

    if scenario.prefersLargeTitle {
      navigationItem.largeTitleDisplayMode = .always
    }

    // 6. Only while stretched, move the custom bar to the navigation bar's actual bottom edge.
    //    When the scroll is reported the bar still has the previous frame's size, so do not read it
    //    here. Schedule a layout and read it in `viewWillLayoutSubviews`, after the bar has been laid
    //    out.
    listViewController.onScroll = { [weak self] in self?.view.setNeedsLayout() }
  }

  override func viewWillLayoutSubviews() {
    super.viewWillLayoutSubviews()
    followStretchedNavigationBar()
  }

  /// Moves the custom bar down from the top of the safe area by however much the bar has stretched.
  ///
  /// No public API reports a change in the bar's height, so `navigationBar.frame` is re-read on every
  /// scroll. This applies only while stretched, because otherwise the top of the safe area is already
  /// the right position and the bar's frame cannot be relied on: after the bar is hidden, or after
  /// scrolling in landscape on iPhone Duo, the bottom of the frame does not match the top of the safe
  /// area.
  private func followStretchedNavigationBar() {
    guard let navigationController, let collectionView = listViewController.collectionView else { return }

    let isStretched = collectionView.contentOffset.y < -collectionView.adjustedContentInset.top
    var stretch: CGFloat = 0
    if isStretched, !navigationController.isNavigationBarHidden {
      let navigationBar = navigationController.navigationBar
      let barBottom = navigationBar.convert(navigationBar.bounds, to: view).maxY
      stretch = max(0, barBottom - view.safeAreaInsets.top)
    }
    if barTopConstraint.constant != stretch {
      barTopConstraint.constant = stretch
    }
  }
}

extension PublicAPIViewController: UISearchControllerDelegate {
  func willPresentSearchController(_ searchController: UISearchController) {
    setBarHidden(true)
  }

  func willDismissSearchController(_ searchController: UISearchController) {
    setBarHidden(false)
  }

  /// Shows or hides the custom bar and changes the list's inset to match.
  ///
  /// On dismissal it fades in at its final position while the navigation bar is still moving. The
  /// palette does the same.
  private func setBarHidden(_ isHidden: Bool) {
    UIView.animate(withDuration: 0.3) { [self] in
      barContainerView.alpha = isHidden ? 0 : 1
      listViewController.additionalSafeAreaInsets.top = isHidden ? 0 : scenario.barHeight
      view.layoutIfNeeded()
    }
  }
}
