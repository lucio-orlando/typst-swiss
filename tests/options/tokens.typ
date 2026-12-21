// Every design token that changes the text, set away from its default.
#import "../../lib.typ": *

#show: swiss.with(
  title: "Tokens",
  tokens: (
    unit: 5mm,
    margin: (left: 28mm, right: 14mm),
    size: (small: 8pt, body: 10pt, large: 14pt, display: 30pt),
    stroke: (hair: 0.4pt, regular: 1pt, heavy: 3pt),
    figures: "tabular",
    emphasis: "bold",
    links: "underline",
    marker: "•",
    gray: rgb("#555555"),
    hyphenate: false,
  ),
)

= Section
Text with _emphasis_, a #link("https://example.ch")[link] and 1234567890.
- a list
- with bullets

#table(columns: 2, [A], [B], [1], [2])
#hrule(strength: "heavy")

// strict: false lets a document leave the rules on purpose
#let free = make-tokens(strict: false, margin: (left: 20mm, right: 20mm))
#assert(check-tokens(free).margin.left == 20mm)
