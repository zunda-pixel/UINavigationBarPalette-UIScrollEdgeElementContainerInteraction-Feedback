import SwiftUI
import UIKit

// MARK: - Level 4 — 検索バーとの合成　✗ 実現できない
//
// やりたいこと:
//   `preferredSearchBarPlacement = .stacked` の検索バーの直下にピッカーを置き、
//   検索がアクティブになったらシステムのアニメーションに乗せて出し入れしたい。
//   Music / Photos / Mail / Fitness の「検索フィールド直下のフィルタ」がこの挙動。
//
// 結果:
//   palette はナビゲーションバーの中に 2 つのスロットを持つ。iOS 27.0 シミュレータで
//   両方を設定して確認したところ、上から次の順で並ぶ。
//
//       _topPalette      ← タイトルより上
//       タイトル
//       検索バー（stacked）
//       _bottomPalette   ← 検索バーより下
//
//   公開 API にはこのどちらの相当物もない。コンテナビューは safeArea の下端、つまり
//   ナビゲーションバー全体の外側にしか置けないため、タイトルの上にも、
//   タイトルと検索バーの間にも入れられない。選べる配置がそもそも 1 つしかない。
//
//   検索中の出し入れは手作業で揃えられる。palette は既定で検索中に隠れる
//   （`_displaysWhenSearchActive`）。公開 API に同じ設定はないが、`UISearchControllerDelegate` の
//   通知を受けてカスタムバーとインセットを自分で変えれば、起動中・解除後とも位置は palette 版と
//   一致する（`PublicAPIViewController` のコメント 5）。解除のアニメーションの見え方もほぼ同じになる。
//
// 判定: **ギャップ。** 検索バーの下は手作業で揃うが、タイトルより上には置けない。
//
// 確認手順:
//   1. 3 つのプレビューを見比べ、ピッカーが座れる位置の数を比べる。
//   2. 検索フィールドをタップして起動する。
//   3. キャンセルして解除する。
//   4. 検索中にピッカーが隠れ、解除すると元の位置に戻るかを両者で比較する。

/// Level 4 公開 API 版: 置けるのはナビゲーションバーの外側、safeArea 下端の 1 箇所だけ。
/// 検索中の出し入れは `UISearchControllerDelegate` を使って自前で行う。
@available(iOS 26.0, *)
#Preview("Lv4 Public ✗") {
  makeNavigationController(
    rootViewController: PublicAPIViewController(
      Scenario(title: "Level 4", usesSearchController: true)
    )
  )
}

/// Level 4 palette 版・下スロット: `_bottomPalette` は検索バーの直下に入る。
/// これが Music / Photos / Mail / Fitness のフィルタと同じ位置。
@available(iOS 18.0, *)
#Preview("Lv4 Palette (bottom)") {
  makeNavigationController(
    rootViewController: PaletteViewController(
      Scenario(title: "Level 4", usesSearchController: true)
    )
  )
}

/// Level 4 palette 版・上スロット: `_topPalette` はタイトルより上に入る。
/// 公開 API ではこの位置にビューを置く手段がない。
@available(iOS 18.0, *)
#Preview("Lv4 Palette (top)") {
  makeNavigationController(
    rootViewController: PaletteViewController(
      Scenario(
        title: "Level 4",
        usesSearchController: true,
        usesBottomPalette: false,
        usesTopPalette: true
      )
    )
  )
}
