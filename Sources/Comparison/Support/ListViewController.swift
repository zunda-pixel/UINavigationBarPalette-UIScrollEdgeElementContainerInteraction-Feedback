import UIKit

/// The list screen used for the comparison.
///
/// It is deliberately left as a `UICollectionViewController`. As Level 2 shows, with
/// `UIScrollEdgeElementContainerInteraction` the `view` is the collection view itself, so there is
/// nowhere to add the custom bar as a sibling, and this screen has to be re-hosted as a child view
/// controller. The palette does not need that.
@available(iOS 18.0, *)
class ListViewController: UICollectionViewController {
  private typealias DataSource = UICollectionViewDiffableDataSource<Section, Item.ID>
  private typealias CellRegistration = UICollectionView.CellRegistration<UICollectionViewListCell, Item>

  @ViewLoading private var repository: Repository
  @ViewLoading private var dataSource: DataSource

  private let titleText: String

  /// Called on every scroll. The public API version uses it to correct the custom bar's position; the
  /// palette version does not need it.
  var onScroll: (() -> Void)?

  init(title: String = "Title") {
    self.titleText = title
    super.init(collectionViewLayout: UICollectionViewLayout())
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    collectionView.collectionViewLayout = Self.makeLayout()
    // Left at `.automatic`, the public API version shows an edge line at the bottom of the bar (the same
    // look as `.hard`). `.soft` removes it. The palette version shows no line even with `.automatic`.
    collectionView.topEdgeEffect.style = .soft
    title = titleText

    repository = Repository()
    dataSource = makeDataSource(for: collectionView)

    Task {
      await applyInitialSnapshot()
    }
  }

  override func scrollViewDidScroll(_ scrollView: UIScrollView) {
    onScroll?()
  }

  private static func makeLayout() -> UICollectionViewLayout {
    let configuration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
    return UICollectionViewCompositionalLayout.list(using: configuration)
  }

  private func makeDataSource(for collectionView: UICollectionView) -> DataSource {
    let cellRegistration = CellRegistration { cell, _, item in
      var contentConfiguration = cell.defaultContentConfiguration()
      contentConfiguration.text = item.title
      cell.contentConfiguration = contentConfiguration
    }

    return DataSource(collectionView: collectionView) { [weak repository] collectionView, indexPath, id in
      guard let item = repository?.items.first(where: { $0.id == id }) else { return nil }
      return collectionView.dequeueConfiguredReusableCell(
        using: cellRegistration,
        for: indexPath,
        item: item
      )
    }
  }

  private func applyInitialSnapshot() async {
    var snapshot = dataSource.snapshot()
    snapshot.appendSections(Section.allCases)
    snapshot.appendItems(repository.items.map(\.id), toSection: .default)
    await dataSource.apply(snapshot, animatingDifferences: false)
  }
}

@available(iOS 18.0, *)
extension ListViewController {
  final class Repository {
    var items: [Item] = (1...100).map { Item(title: "Item \($0)") }
  }

  enum Section: Sendable, Hashable, CaseIterable {
    case `default`
  }

  struct Item: Hashable, Identifiable, Sendable {
    var id = UUID()
    var title: String
  }
}
