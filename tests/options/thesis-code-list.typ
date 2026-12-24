#import "../../lib.typ": *
// code-list: the captioned code in the front matter; code without a
// caption is not listed. figures-list stays out: there are no figures.
#show: thesis.with(title: "Code", authors: "Max Muster", toc: false, declaration: none,
  code-list: true, figures-list: true, tokens: (lang: "it"))
= Capitolo
#code(caption: [Contare le parole.])[```python
print(len(text.split()))
```]
#code[```sh
python count.py
```]
