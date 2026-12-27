import SwiftUI
import UIKit

// MARK: - Level 3 — ラージタイトルとの前後関係　△ 手作業で実現できる
//
// やりたいこと:
//   `prefersLargeTitles` が有効な画面で、カスタムバーがラージタイトルの下に位置し続けてほしい。
//
// 結果:
//   カスタムバーを safeArea の上端に固定しただけでは、下へ引き伸ばすと前後関係が入れ替わる。
//   タイトルはバーと一緒に下へ移動するが、バーの外にあるカスタムバーは safeArea が決めた
//   位置に留まるため、上から **ピッカー → タイトル** の順になる。
//
//   引き伸ばしている間、バーは伸びるが safeArea は変わらない。iOS 27.3 シミュレータで
//   102pt 引き伸ばしたとき、バーの下端は 168 → 270 に動き、safeArea の上端は 168 のままだった。
//
//   そこで公開 API 版は、スクロールのたびにレイアウトを予約し、`navigationBar.frame` を読み直して
//   カスタムバーをバーの下端へ動かしている（`PublicAPIViewController` のコメント 6）。
//   これで引き伸ばしている間も、ピッカーは全フレームでバーの下端に一致する。
//   ただし次の点は自分で面倒を見る必要がある。
//
//   - スクロールの通知の中で frame を読むと 1 フレーム古く、最大 20pt ほどずれる。
//   - 追従は引き伸ばし中に限る必要がある。バーを隠した後や iPhone Duo の横向きでスクロールした後は、
//     バーの frame の下端が safeArea の上端と一致せず、frame に合わせるとピッカーがずれる。
//
//   逆に、上へ送ってラージタイトルを折りたたむ間は safeArea が毎フレーム追従するので、
//   ピッカーはバーの下端から離れない。Level 2 の手動インセットもカスタムバー自身の高さなので、
//   バーの高さが変わっても古くならない。
//
// 判定: **部分的に可能。** 位置は手作業で揃うが、マテリアルは Level 2 と同じく揃わない。
//
// 確認手順:
//   下へスクロールして引き伸ばし、ピッカーとタイトルの上下がどうなるかを両者で比べる。
//
// 備考:
//   録画は実際に指で操作して撮っている。`contentOffset` をプログラムから書き換えると
//   `UIScrollView` 本来の処理を経由せず、この挙動が再現されない。
//   公開 API 版の録画（`Docs/lv3-public`）は、バーの下端への追従を入れる前のもの。

/// Level 3 公開 API 版: スクロールのたびにバーの下端を読み直すので、引き伸ばしても順序が保たれる。
@available(iOS 26.0, *)
#Preview("Lv3 Public △") {
  makeNavigationController(
    rootViewController: PublicAPIViewController(
      Scenario(title: "Level 3", prefersLargeTitle: true)
    ),
    prefersLargeTitles: true
  )
}

/// Level 3 palette 版: バーが自身の一部としてレイアウトするため、引き伸ばしても一体で動く。
@available(iOS 18.0, *)
#Preview("Lv3 Palette") {
  makeNavigationController(
    rootViewController: PaletteViewController(
      Scenario(title: "Level 3", prefersLargeTitle: true)
    ),
    prefersLargeTitles: true
  )
}
