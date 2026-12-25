// Example: article in two columns. In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#show: article.with(
  title: "Line Length on the Grid",
  subtitle: "How column width and type size decide how fast we read",
  authors: (
    (name: "Erika Beispiel", affiliation: "Muster University", email: "erika.beispiel@example.org"),
    (name: "Max Muster", affiliation: "Institute of Visual Communication"),
  ),
  date: datetime(year: 2027, month: 2, day: 8),
  abstract: [
    A grid fixes the width of every column, and with it the length of the
    lines. We measured the reading speed of 48 readers on four column
    widths of a 12-column grid. Lines of 60 to 70 characters were read
    fastest; shorter lines slowed readers down less than longer ones.
  ],
  keywords: ("grid systems", "line length", "legibility"),
  columns: 2,
  bibliography: path("refs.bib"),
  citation-style: "chicago-author-date",
)

= Introduction

The grid is the central ordering principle of the Swiss Style
@mueller-brockmann1981. It divides the page into columns of equal width,
and every text set in them takes its line length from the grid. How long
a line should be has been asked since the first printed books; the usual
answer is 45 to 75 characters @ruder1967.

Studies on screen found faster reading for longer lines
@beispiel2025, studies on paper for medium ones @muster2024. We compare
both on the same grid.#footnote[The material and the raw data are in the
appendix of the full report.]

= Method

48 readers read eight texts of 400 words each, set in Inter at 9 pt on
four widths: 3, 6, 9 and 12 grid columns of an A4 page.

#figure(
  table(
    columns: 3,
    [Columns], [Width], [Characters],
    [3], [40 mm], [28],
    [6], [85 mm], [62],
    [9], [130 mm], [95],
    [12], [174 mm], [128],
  ),
  caption: [The four column widths and the mean characters per line.],
)

The reading speed is the number of words read per minute,
$ v = n / t, $
with $n$ the words of the text and $t$ the time in minutes.

= Results

Lines of six columns, about 62 characters, were read fastest: 238 words a
minute on average. Three columns cost 6 %, nine columns 9 % and twelve
columns 17 %. #lorem(40)

#figure(
  placeholder(height: 32mm)[Reading speed per column width],
  caption: [Mean reading speed per column width; the bars show one
    standard deviation.],
)

= Discussion

The result agrees with the rule of thumb of the typographers
@hochuli2008: a line should hold about two alphabets. #lorem(60)

#lorem(50)

= Conclusion

On an A4 page with a 12-column grid, a text column of six grid columns
gives the best line length for body text at 9 pt. #lorem(30)
