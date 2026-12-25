// callout fills by name: the tint (default), none, and the dark fills
// accent and ink, on which the label, title and text are white.
#import "../../lib.typ": *
#show: swiss.with(title: "Callout fills", date: none)
#callout(type: "note")[On the tint.]
#callout(fill: none, title: [No fill])[Without a field.]
#callout(fill: "accent", type: "important", title: [Accent])[White text on the accent.]
#callout(fill: "ink", type: "tip")[White text on ink.]
#callout(fill: "gray", title: [Grey])[White text on grey.]
#callout(fill: "rule", title: [Rule])[Black text on the light rule grey.]
