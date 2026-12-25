// swiss:article — paper with a title block, abstract, one or two columns
#import "@local/swiss:0.10.0": *

#show: article.with(
  title: "Title of the article",
  // subtitle: "Subtitle",
  authors: (
    (name: "First Last", affiliation: "Institution", email: "first.last@example.org"),
  ),
  date: auto,
  abstract: [What the article is about, in four or five sentences.],
  keywords: ("keyword", "keyword"),
  columns: 1,                   // 2: two columns of six grid columns
  bibliography: path("refs.bib"),
  // citation-style: "apa",
  // footnotes: "margin",       // as sidenotes in the margin column (one column only)
  // tokens: (lang: "de"),
)

= Introduction

Text with a citation @example2024.#footnote[A footnote.]

= Method

#figure(placeholder(height: 30mm)[A figure], caption: [A caption.])
