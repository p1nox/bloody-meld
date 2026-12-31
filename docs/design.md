# Bloody Meld design

Someone reviewing a merge needs to answer three questions at a glance. What changed? Which
side did it come from? What will happen if I accept it? Give the files, their labels and the
controls between them priority over decoration.

## Cinder

<img src="../assets/logos/cinder.png" width="160" height="160" alt="Cinder, a red drop framed by a square spiral of crimson and charcoal"> <img src="../assets/logos/cinder-8bit.svg" width="128" height="128" alt="8-bit Cinder enlarged to show the pixel grid"> <img src="../assets/logos/cinder-8bit.png" width="32" height="32" alt="8-bit Cinder at native size">

We chose Cinder because the square swirl recalls Meld even at launcher size. The red drop
at the centre represents Blood, the language behind the app. Keep the drop upright, the
upper left and lower right corners pointed, and the other two rounded. Leave a dark gap
around the drop so it stays distinct from the red arms.

| Use | Source | How to adapt it |
|---|---|---|
| Desktop app, its toolbar and launchers | [Cinder PNG](../assets/logos/cinder.png) | Derive platform sizes from the transparent 1254 × 1254 original. Keep the whole silhouette and its padding. `make app` makes the Mac sizes; [the Linux one](../packaging/bloody-meld.png) is 256 × 256. |
| Terminal help | [8-bit SVG](../assets/logos/cinder-8bit.svg) and [32 × 32 PNG](../assets/logos/cinder-8bit.png) | Edit on the SVG's 32 × 32 grid. Keep the PNG in sync, and [the copy in the program](../src/cinder.blood), which a test compares with the PNG. The terminal shows it at half size, each pixel the average of four. |

The pixel version simplifies the bevels so the spiral survives at small sizes. Check both
versions on light and dark backgrounds at the size people will actually see. Recent versions of
macOS add a light grey tile behind the icon; whether to change that is
[still open](plan.md#decisions-needed).

## The comparison window

Keep Cinder's crimson and charcoal in the icon. Red in a comparison already signals a
conflict. Using it for ordinary buttons or the active tab would make conflicts harder to spot.
Main buttons are blue; red is left for the ones that delete something. The switches in Preferences,
which come from Blood's own controls, are still red.

| File comparison | Colour | Fill in the light theme | Fill in the dark theme |
|---|---|---|---|
| A change on one side only | Green | `#d0ffa3` | `#123806` |
| A replacement | Blue | `#bdddff` | `#003266` |
| A conflict | Red | `#ffa5a3` | `#7a2a28` |

[The palette](../src/theme.blood) defines the colours for both themes.
[The file view](../src/fileview.blood) gives conflicts priority over the other two cases.
Reuse those roles when adding views. Pair colour with a label, shape or position so the
meaning survives without colour.

- Keep pane names visible. In a three-way merge, make the middle result easy to distinguish
  from the two inputs. Its header says “Result” and has a blue background.
- Put each change's arrows next to the lines they affect. Point them towards the destination
  and keep the corresponding keyboard actions available.
- Keep code aligned in a monospaced font by default. Check that selection, search matches
  and syntax highlighting leave the changed text readable in both themes. A test checks that every
  colour of code has a contrast of at least 4.5 to 1 on all of them.

- The code colour schemes keep the hues of the originals. Where a colour can't be read on every
  kind of change, change how light it is, not its hue.

## In the window

Cinder is at the left of the toolbar, and in the Dock on a Mac. On a Mac the toolbar starts below a strip
with the app's name, because the system draws the window buttons there.

About shows it large, with the version and a link to the repository. It beats like a heart three times and
then rests. It stays still when the Mac is set to reduce motion. Animate nothing else for decoration.

## Terminal help

| Invocation | Result |
|---|---|
| `bloody-meld` from a terminal, `bloody-meld help`, `bloody-meld -h`, `bloody-meld --help` | Show the same usage text and exit successfully. Include 8-bit Cinder when the terminal can display it. |
| Opening the app from the desktop without files, or `bloody-meld --newtab` | Open the empty comparison window. |
| `bloody-meld ./help` or `bloody-meld -- help` | Treat `help` as a path. |

Show Cinder small, 16 columns by 8 lines, with the name and version right below it and the help after
that. It takes at least 256 colours. If the terminal is narrower than 16 columns, lacks colour support or has colour disabled, show
plain help. Redirected help must contain only text, with no escape sequences. Keep artwork out
of version output, errors and data intended for scripts.

## The website

The [website](../site/index.html) is dark fantasy, after Cinder rather than after the app's window: dark stone,
bronze frames, and gold headings in Cinzel, an open font that comes with the site. It has no light theme, because
the look is a dark one. It is our own: no fonts, pictures or logos from a game.

- Cinder glows red at the top. Otherwise red is only for conflicts, as in the app, so links and buttons are gold
  and bronze, and the legend of the colours of changes uses the app's dark fills with words that say what each means.
- The features are framed like the tooltips of loot: the name in gold, what each does in blue.
- Nothing moves for decoration. Visitors who ask for less motion see the last picture of the animation.

## Future decisions

Record the problem, the choice and the reason here when a change affects how people read
or operate the app. Check a two-file comparison and a three-way conflict with the keyboard
in both themes. For terminal changes, compare interactive help with redirected output.
