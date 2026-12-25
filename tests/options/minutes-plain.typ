// Minutes without date, agenda, header, footer and the table of action
// items: the first item follows the title.
#import "../../lib.typ": *
#show: minutes.with(title: "Short call", date: none, agenda: none, actions-list: false,
  header: none, footer: none)
= Status
#lorem(15)
#action(person: "A. Meier")[Write the summary.]
