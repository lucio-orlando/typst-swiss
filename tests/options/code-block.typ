#import "../../lib.typ": *
// code(..): line numbers, marked lines, a file name, a caption.
#show: report.with(title: "Code", toc: false, title-page: false)
= Code
#code(filename: "count.py", line-numbers: true, highlight: (2, 3))[```python
def count(path, minimum=3):
    with open(path) as f:
        words = f.read().split()
    return sum(1 for w in words if len(w) > minimum)
```]
#code(caption: [Counting words.], highlight: 4)[```python
import sys

for path in sys.argv[1:]:
    print(path, count(path))
```]
Text after the code.
