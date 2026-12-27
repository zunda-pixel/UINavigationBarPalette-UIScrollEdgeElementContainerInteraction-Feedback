import SwiftUI
import UIKit

// MARK: - Level 5 — 実際のユースケース（FB22730304）　△ 位置は手作業で実現できる
//
// やりたいこと:
//   ラージタイトル ＋ stacked 検索バー ＋ その直下のピッカー。
//   Music / Photos / Mail / Fitness が採用しているパターンであり、
//   FB22730304 のアプリが必要としているものそのもの。
//
//   これは Level 3 と Level 4（検索バーの下）が同時に起きる構成であり、この 1 組だけで
//   手作業の量と、それでも残る差のほとんどを確認できる。
//
// 判定: **部分的に可能。** 位置は手作業で揃うが、マテリアルと境目の線は揃わない。
//   また、ナビゲーションバーを隠してもピッカーは一緒に隠れない。
//
// 確認手順（両プレビューを並べて、この順に操作する）:
//   1. 静止状態で、ピッカーが検索フィールドに対してどこに座っているかを比較する。
//   2. 下へ引き伸ばして、タイトル → 検索バー → ピッカーの順が両者で保たれるかを見る（Level 3 と同じ）。
//   3. 上へ送ってラージタイトルが通常タイトルに変わるまでスクロールする。
//   4. 検索フィールドを起動し、解除する。検索中はピッカーが隠れ、解除すると戻る（Level 4 と同じ）。
//   5. ピッカーの質感と、スクロールしたときのバー下端の境目の線を比べる（Level 2 と同じ）。

/// Level 5 公開 API 版。
@available(iOS 26.0, *)
#Preview("Lv5 Public △") {
  makeNavigationController(
    rootViewController: PublicAPIViewController(
      Scenario(
        title: "Level 5",
        prefersLargeTitle: true,
        usesSearchController: true
      )
    ),
    prefersLargeTitles: true
  )
}

/// Level 5 palette 版。
@available(iOS 18.0, *)
#Preview("Lv5 Palette") {
  makeNavigationController(
    rootViewController: PaletteViewController(
      Scenario(
        title: "Level 5",
        prefersLargeTitle: true,
        usesSearchController: true
      )
    ),
    prefersLargeTitles: true
  )
}
