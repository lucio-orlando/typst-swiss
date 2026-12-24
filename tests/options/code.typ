#import "../../lib.typ": *
// Syntax highlighting from the tokens: comments grey, keywords bold,
// strings and numbers in the accent colour (here blue), never italic.
#show: report.with(title: "Code", toc: false, title-page: false, accent: rgb("#0055a4"))
= Code
```python
# Count the words of a file
def count(path, minimum=3):
    """Words longer than minimum."""
    with open(path) as f:
        return sum(1 for w in f.read().split() if len(w) > minimum)  # 42
```
```typ
// A Typst document
#import "@preview/swiss:0.4.0": *
#show: report.with(title: "Grids", date: auto)
= Introduction
*Bold* and _emphasis_, $x^2$.
```
Inline: `let x = "text"` and ```rust fn main() { let n = 42; }```.
