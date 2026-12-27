# `_UINavigationBarPalette` vs `UIScrollEdgeElementContainerInteraction`

Supporting material for interoperability request **FB22730304** (make `_UINavigationBarPalette`
public) and the related Code-Level Support case.

In response to FB22730304 we were advised that `UIScrollEdgeElementContainerInteraction` can
achieve what the request asks for. This repository implements the same UI with both APIs and
**separates, level by level, what the public API can do and where it stops being able to do it.**

## Conclusion

**For Level 1, the advice is correct.** `UIScrollEdgeElementContainerInteraction` handles the
scroll edge effect completely, and there is no reason to reach for the palette at that level.

**The real use case (Level 5) can also be matched with public API, as far as the picker's position
goes.** But `UIScrollEdgeElementContainerInteraction` covers only the edge effect. Restructuring the
screen, the inset, following the stretch, and hiding during search are all hand-written in the app,
and even then the picker's material does not match the palette, and the large title can stop partway
open.

One position remains out of reach: above the title (Level 4).

| Level | Goal | `UIScrollEdgeElementContainerInteraction` | `_UINavigationBarPalette` |
|---|---|---|---|
| 1 | Apply the scroll edge effect behind a custom bar | ✅ **Works** — this is what the API is for | — |
| 2 | Make the custom bar occupy layout space | △ Position and size match by hand (requires restructuring the screen), but the material does not | ✅ Automatic |
| 3 | Stay in the right order relative to a large title | △ Matches if the bar's frame is re-read on every scroll; otherwise stretching puts the picker above the title | ✅ Order holds |
| 4 | Compose with a stacked search bar | ✗ Only one possible position, below the search bar. Hiding during search can be matched by hand | ✅ Two slots: above the title and below the search bar |
| 5 | **The real use case** (Level 3, plus below the search bar from Level 4) | △ Position matches once all the handwork from Levels 2–4 is done, but the material does not, and the large title can stop partway open | ✅ Automatic |

### Where the positions diverge

Pin a custom bar to the top of the safe area, push the list's inset down by the custom bar's own
height, and the resting position matches the palette version. That holds after the bar's height
changes too: after a large title collapses, after search activates or dismisses, after the bar is
hidden and shown again, the coordinates match the palette version to the point (measured on an
iOS 27.3 simulator). The inset is only the custom bar's own height; the navigation bar's share
reaches the child through the parent's safe area.

With the custom bar only pinned to the top of the safe area, these cases diverge.

- Stretching downward, the bar grows but the safe area does not. Stretching Level 5 by 102pt moved
  the bar's bottom edge from 222 to 324 while the top of the safe area stayed at 222.
  This can be compensated for by hand (see below).
- During search the palette hides, while a custom bar left alone stays. The public API version hides
  and restores it from `UISearchControllerDelegate` callbacks, which matches the positions.
- When the bar is hidden, the palette goes with it, while the custom bar stays on screen. The public
  API version in this repository does not match the palette here.
- At Level 5, letting go of a drag shortly before the large title is fully open leaves the public API
  version where it was released, while the palette version always finishes opening. The public API
  version in this repository does not match the palette here either (see below).

Left alone, the stretch shows up as an inversion of order. When the bar grows, what is inside it —
the title, the search bar — travels down with it, while a custom bar outside the bar stays where the
safe area puts it. The result reads picker, title, search bar from the top: the one piece that
should belong to the bar is the one left above everything else.

The public API version compensates by re-reading `navigationBar.frame` on every scroll and moving
the custom bar down by however much the bar has stretched. On an iOS 27.3 simulator, the picker
stayed on the bar's bottom edge in every frame of the stretch at Levels 3 and 5. No public API
reports a change in the bar's height, so when to re-read the frame, and when the frame can be
trusted, are both left to the app. After scrolling in landscape on iPhone Duo, for example, the
bar's frame ends at 80 while the safe area starts at 26, and following the frame as is would put
the picker 54pt too low.

The large title stops partway because of the extra top inset that makes room for the picker. With the
inset removed, the title finishes opening, but then the list starts underneath the picker. Moving the
same inset from `additionalSafeAreaInsets` to `contentInset` does not help. On iOS 27.3 simulators
(iPhone 18 Pro), dragging back 180, 190 and 200pt left the public API version 21, 12 and 2pt short of
fully open, and the palette version fully open, in all 12 trials of each. Finishing the movement by
hand has not been tried here. At Level 3 the result varied between runs.

Where the height does not change, no difference appears. Push/pop was tested too: despite the
difference in ownership — the palette belongs to `UINavigationItem`, the custom bar is a subview of
the view controller's view — nothing visible came of it, so it is not kept as a level.

What FB22730304 asks for is therefore **a way to be a component that the navigation bar itself lays
out and draws**, so that this reproduction does not have to be written and maintained screen by
screen.

The material diverges already at Level 2. Inside the palette the picker participates in the
navigation bar's glass; in a container outside the bar it renders as an ordinary opaque control.

The edge line at the bottom of the bar can be removed with public API. With the list's
`topEdgeEffect.style` left at `.automatic`, the line appears only in the public API version; setting
`.soft` removes it. This repository sets `.soft` in both versions.

## The two APIs

### `UIScrollEdgeElementContainerInteraction` (iOS 26.0)

The entire public surface, per the iOS 27.1 SDK header:

```objc
UIKIT_FINAL UIKIT_EXTERN NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0))
@interface UIScrollEdgeElementContainerInteraction : NSObject <UIInteraction>
/// The scroll view to affect
@property (nonatomic, nullable, weak) UIScrollView *scrollView;
/// The edge of the scroll view to affect
@property (nonatomic) UIRectEdge edge;
@end
```

The header describes its purpose itself:

> Add this interaction to a container view of views that overlay the edge of a scroll view.
> Any descendants of this view that should **affect the shape of the edge effect**, such as labels,
> images, glass views, and controls, will automatically do so.

It is a mechanism for letting views participate in the shape of the scroll edge effect.

The iOS 27.1 SDK still carries the same two properties, and `UINavigationItem` still has no public
equivalent of a palette.

### `_UINavigationBarPalette`

A `UIView` conforming to `_UINavigationBarLayoutParticipating`
(`-updateLayoutData:layoutWidth:`), owned by `UINavigationItem` as `_topPalette` / `_bottomPalette`,
and laid out by `UINavigationBar` as part of the bar itself. It is a navigation bar component.

The two operate at different layers, which is why the first cannot substitute for the second.

## Running it

Open `Package.swift` in Xcode 27 or later and run the Xcode Previews in
`Sources/Comparison/Levels/`. Each preview name carries its verdict.

| Preview | Content |
|---|---|
| `Lv1 Public ✅` | What the public API does achieve — scroll to see the effect (no palette version needed) |
| `Lv2 Public △` / `Lv2 Palette` | Achievable by hand, at a cost |
| `Lv3 Public △` / `Lv3 Palette` | Large title. Position can be matched by hand |
| `Lv4 Public ✗` / `Lv4 Palette (bottom)` / `Lv4 Palette (top)` | Search bar. The palette's two slots are shown separately |
| `Lv5 Public △` / `Lv5 Palette` | **The real use case. This pair alone shows the whole picture**, except the slot above the title (Level 4) |

Each level's goal, result, verdict and reproduction steps are documented at the top of the
corresponding source file.

### Start here

Run **`Lv5 Public △`** and **`Lv5 Palette`** side by side and walk through them in this order:

1. At rest, compare where the picker sits relative to the search field.
2. Stretch downward and check that both keep the order title, search bar, picker
   (as in Level 3).
3. Scroll up until the large title goes inline.
4. Activate the search field, then dismiss it (as in Level 4, the picker hides during search and
   comes back afterwards).
5. Collapse the large title, drag back, and let go shortly before it is fully open. The palette
   version finishes opening; the public API version stops where you let go.
6. Compare the picker's material (as in Level 2).

This is a large title, a stacked search bar, and a picker directly below it: the pattern used by
Music, Photos, Mail and Fitness.

### Recordings

Recorded on an iOS 27.0 simulator (iPhone 18 Pro) running this repository's own code.
The tables show GIFs (400px); the full-resolution mp4 is linked under each level. The mp4s run
at 60fps and real speed.

A GIF can only hold whole hundredths of a second per frame, so 50fps (a 2cs delay) is the most it
can carry. Sampling 60fps straight down to 50 drops one frame in six on an uneven cadence, which
reads as judder, so the levels that do not already change speed are stretched by 1.2x first and
then taken at 50fps. Nothing is dropped; the trade is that they play at 83% of real speed.
All files live in `Docs/`.

**The public API recordings for Levels 3, 4 and 5 predate the stretch compensation and the hiding
during search.** They show what happens when the custom bar is only pinned to the top of the safe
area. With the current code the picker stays below the title and search bar while stretching, and
hides during search.

All recordings also predate setting `topEdgeEffect.style` to `.soft`. The edge line that shows at the
bottom of the bar when the public API version scrolls no longer appears with the current code.

#### Level 1 — Scrolling brings the edge effect up behind the picker

| Public API |
|---|
| ![Public API](Docs/lv1-public.gif) |

Full-resolution video: [lv1-public.mp4](Docs/lv1-public.mp4)

#### Level 2 — Same position and size; compare the picker's material

| Public API | Palette |
|---|---|
| ![Public API](Docs/lv2-public.gif) | ![Palette](Docs/lv2-palette.gif) |

Full-resolution video: [lv2-public.mp4](Docs/lv2-public.mp4) / [lv2-palette.mp4](Docs/lv2-palette.mp4)

#### Level 3 — Drag down to stretch, then release (recorded by hand)

| Public API | Palette |
|---|---|
| ![Public API](Docs/lv3-public.gif) | ![Palette](Docs/lv3-palette.gif) |

Watch the stretch. Top to bottom, the public API version goes **picker, title**; the palette
version keeps **title, picker**. The palette is part of the bar so the order holds; with the public
API the picker is the one thing left outside the bar and the title ends up beneath it.

Same thing as Level 5, simpler here because there is no search bar.

Full-resolution video: [lv3-public.mp4](Docs/lv3-public.mp4) / [lv3-palette.mp4](Docs/lv3-palette.mp4)

#### Level 4 — Search activating and dismissing. The palette can sit below the search bar or above the title

| Public API | Palette (bottom slot) | Palette (top slot) |
|---|---|---|
| ![Public API](Docs/lv4-public.gif) | ![Palette (bottom slot)](Docs/lv4-palette.gif) | ![Palette (top slot)](Docs/lv4-palette-top.gif) |

Level 4's GIFs play at 0.5x. The mp4s run at real speed.

Full-resolution video: [lv4-public.mp4](Docs/lv4-public.mp4) / [lv4-palette.mp4](Docs/lv4-palette.mp4) / [lv4-palette-top.mp4](Docs/lv4-palette-top.mp4)

#### Level 5 — Stretch and release, drag up to the inline title and reverse, then search (recorded by hand)

| Public API | Palette |
|---|---|
| ![Public API](Docs/lv5-public.gif) | ![Palette](Docs/lv5-palette.gif) |

Watch the stretch downward. Top to bottom, the public API version goes **picker, title, search
bar**; the palette version keeps **title, search bar, picker**. The palette is part of the bar, so
the order holds; with the public API the picker is the one thing left outside the bar, and the
title and search bar slide underneath it.

Level 5 alone was recorded by hand; its GIFs play at 1.67x.

Full-resolution video: [lv5-public.mp4](Docs/lv5-public.mp4) / [lv5-palette.mp4](Docs/lv5-palette.mp4)

## Layout

```
Docs/                          # One recording per level (GIF and mp4)
Sources/
  UIKitCorePrivate/            # Private headers (generated from iOS 26.5 with ipsw)
  Comparison/
    PaletteViewController.swift      # Palette version (reference behavior)
    PublicAPIViewController.swift    # Public API version (best attempt)
    Support/
      ListViewController.swift       # Shared list screen
      FilterSegmentedControl.swift   # Shared picker
      BarContentView.swift           # Shared container, so both get identical margins
      BarMetrics.swift               # The single source of the bar's dimensions
      Scenario.swift                 # Gives both implementations identical conditions
    Levels/
      Level1_ScrollEdgeEffect.swift … Level5_RealWorldUseCase.swift
```

Both implementations take the same `Scenario`. The previews for each level differ only in which
options they enable.

The difference in implementation size is itself evidence. The palette version is three lines:

```swift
let bottomPalette = _UINavigationBarPalette(contentView: BarContentView())!
bottomPalette.preferredHeight = scenario.barHeight
navigationItem._bottomPalette = bottomPalette
```

The public API version needs six steps — re-hosting the list as a child view controller,
constraints, the interaction, a manual inset, hiding during search, and following the stretch — of
which the public API covers only one (see comments 1–6 in `PublicAPIViewController.swift`).

## What is being requested

Access to existing behavior only; no new behavior. The minimum public surface would be:

```swift
// UINavigationBarPalette
init(contentView: UIView)
var preferredHeight: CGFloat
var minimumHeight: CGFloat
var displaysWhenSearchActive: Bool

// UINavigationItem
var topPalette: UINavigationBarPalette?
var bottomPalette: UINavigationBarPalette?
```

## References

- Apple Developer Forums [#808436](https://developer.apple.com/forums/thread/808436) — the same
  question as this one ("how do I do SwiftUI's `.safeAreaBar(edge: .top)` in UIKit?"), answered
  with the same suggestion of `UIScrollEdgeElementContainerInteraction`. That thread also carries
  a report that the edge effect does not extend full width while the navigation bar is visible.
- SwiftUI has a public API for this pattern, `.safeAreaBar(edge:)`. UIKit has no equivalent, so
  UIKit apps must either depend on private API or migrate to SwiftUI.

## Verified with

- Xcode 27.1 (27A9269) / iOS 27.1 SDK
- Builds with `xcodebuild -scheme Comparison -destination 'generic/platform=iOS Simulator'`
- The recordings were made on an iOS 27.0 simulator
- Coordinates were measured with Xcode 27.3 (27C5035i) on an iOS 27.3 simulator (iPhone 18 Pro);
  the stretch and the collapse were driven by XCUITest drags, which are real touch events
- The stretch compensation, hiding during search, iPhone Duo landscape and letting go partway were
  measured with Xcode 27.3 (27C47) on iOS 27.3 simulators, using the app in
  [#2](https://github.com/zunda-pixel/UINavigationBarPalette-UIScrollEdgeElementContainerInteraction-Feedback/issues/2)
