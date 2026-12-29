# Design

kaasu follows Apple's [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/). Add `.md` to any page's address to read it as text.

The designs are on [the canvas](https://claude.ai/artifact/L1TNCk2EkgsKT9QpmVMLRy). A new screen goes there first and is built once the owner approves it.

## What the owner has corrected

Read this before any UI work, and add each new correction.

1. **Cards must be the bank's real cards**, not invented colours (29 Dec 2026).
2. **The wallet is worn brown leather**, not flat and not red (29 Dec 2026).
3. **The accent is Apple's own system blue**, not red, not green, and not a darker blue (29 Dec 2026).
4. **Long lists show 3 items**, with Show more and Show less (29 Dec 2026).
5. **Every button is Liquid Glass**, small ones inside a card too (29 Dec 2026).
6. **Hidden amounts are asterisks**, `₹****`, not a blur (29 Dec 2026).
7. **No screen just to choose a setting.** The lock is a switch in settings, not a sign-up step (29 Dec 2026).
8. **No large empty gap** between the words and the button on sign-up (29 Dec 2026).
9. **Cards sit close together in the open wallet**, 48 points apart and not 88 (29 Dec 2026).
10. **No Add for now** (29 Dec 2026).
11. **Sign-up says only the name and one short line**, "kaasu" and "Your money, at a glance.", with no list of features (29 Dec 2026).
12. **The Apple button isn't low on the screen**: 40 points above the bottom safe area, with the words just above it (29 Dec 2026).
13. **The wallet responds to touch wherever it is shown**: a tap opens it, a sideways drag turns it (29 Dec 2026).
14. **"Show more" is small**: glass about 30 points tall, tap area 44 (29 Dec 2026).

## Colours

In the asset catalog, by these names.

| Name | Light | Dark | For |
|---|---|---|---|
| Page | `#F2F2F5` | `#000000` | Behind everything |
| Card | `#FFFFFF` | `#1C1B1F` | Cards |
| Ink | `#17161A` | `#F4F3F6` | Words and figures |
| InkSoft | `#5D5A64` | `#A9A6B0` | Notes under a name |
| Line | `#E7E6EB` | `#2F2D34` | Between rows |
| BarQuiet | `#DDDBE2` | `#3A3840` | Past months in a chart |
| AccentColor | `#0088FF` | `#0091FF` | Buttons and this month's bar. Apple's system blue, by reference |
| BlueText | `#1E6EF4` | `#5CB8FF` | Small blue words, in bold |
| WalletInk | `#FFF6E8` | the same | Words on the leather |

Text keeps at least 4.5:1 against what is behind it. Bold text may go down to 3:1, as Apple's accessibility page allows: white on the blue buttons is 3.5:1 in light and 3.2:1 in dark.

## Shapes

- Cards: 26-point corners, 16 points from the screen's edge, 30 points between sections.
- The wallet is drawn 358 points wide and grows with the screen (`WalletPose`, `WalletArt`). Closed, 14 points of each card show. Open, 48 points: the bank's name and little more.
- Anything tapped is at least 44 points tall.

## Buttons

All Apple's own Liquid Glass (`App/Design/Buttons.swift`).

| Button | Style | For |
|---|---|---|
| `SmallButton`, `smallGlass()` | Clear glass, small bold blue words | Inside the page: Which app?, the answers in Needs review |
| `FoldButton` | Clear glass about 30 points tall, footnote bold blue words, tap area 44 points | Show 4 more, Show less |
| `UnlockBar` | Clear glass, floating | Every screen with amounts, while locked |

A whole row that opens something, such as a card in Search, is a row and not a button.

## Text on the wallet

The words on the leather are part of the drawing, so they don't grow with the text size. At larger sizes the same figures appear as normal rows under the wallet (`CardDuesList`).

## Pictures

`scripts/art/` holds the scripts that drew the leather, the cards and the icon, as a record. They need a folder of web fonts and icons beside them, listed at the top of `shot.js`.
