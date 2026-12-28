// Template options: cv contact with long links. A value six columns wide
// after two cells, and two such values in a row: each starts the next row
// instead of stopping the build. A link is measured as it is shown, without
// "https://", so github.com/max-muster fits a cell of three columns; one
// with "@" in it is a link, not an e-mail address.
#import "../../lib.typ": *
#let data = (
  name: "Max Muster",
  role: "Interaction Designer",
  contact: (
    Email: "max.muster@example.ch",
    Web: "https://example.ch",
    LinkedIn: "https://www.linkedin.com/in/max-muster-interaction-designer-0001/",
    Mastodon: "https://mastodon.example.social/@max-muster-interaction",
    GitHub: "https://github.com/max-muster",
    Born: "1 April 1994",
  ),
  sections: (
    (title: "Experience", entries: (
      (date: "2020 – now", title: "Interaction Designer", org: "Studio Muster"),
    )),
  ),
)
#show: cv.with(data: data)
