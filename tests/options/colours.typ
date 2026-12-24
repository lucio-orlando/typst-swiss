// Colour names for fill and color: token colours, and a palette colour,
// which needs strict: false.
#import "../../lib.typ": *
#show: swiss.with(title: "Colours", tokens: (strict: false, palette: (navy: rgb("#1d3a6e"))))

#stat("48", [in ink], fill: "ink")
#stat("12", [from the palette], fill: "navy")
#hrule(color: "accent", strength: "heavy")
#vu(2)
#type-size("large", fill: "gray")[Grey large text]
#callout(title: "No fill", fill: none)[A callout without the tint.]
#callout(title: "Token value", fill: rgb("#f2f2f2"))[The tint given as a colour.]
