import CoreGraphics

/// The custom bar's dimensions. The palette version and the public API version both read only this.
///
/// Keeping them in one place guarantees that the two versions' margins match.
enum BarMetrics {
  /// The picker's side margins, matched to the cards of an `insetGrouped` list.
  /// On a side where the safe area is larger, the picker aligns to the safe area (see `BarContentView`).
  static let horizontalMargin: CGFloat = 20

  /// The margin above the picker.
  static let topMargin: CGFloat = 8

  /// The margin below the picker, which is also the gap between the picker and the content.
  static let bottomMargin: CGFloat = 12

  /// The picker's height.
  ///
  /// The standard `UISegmentedControl` height is 32pt; 44pt here is deliberate. At this height the
  /// selected segment has a different shape in the palette version and the public API version, which
  /// makes it visible that contentView is drawn in the palette's style (see Level 2).
  ///
  /// Without a fixed height, stretching to fill the container leaves the height unstable and the
  /// drawing distorted.
  static let controlHeight: CGFloat = 44

  /// The height of the whole custom bar.
  static let barHeight: CGFloat = controlHeight + topMargin + bottomMargin
}
