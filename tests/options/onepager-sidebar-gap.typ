// Template options: onepager sidebars with one empty column before the text,
// on the left and on the right.
#import "../../lib.typ": *
#show: onepager.with(title: "Sidebar gap", sidebar: [Facts #lorem(12)], sidebar-columns: 4, sidebar-gap: 1)
#lorem(60)
