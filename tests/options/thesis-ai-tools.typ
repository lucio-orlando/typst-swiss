#import "../../lib.typ": *
#show: thesis.with(title: "AI tools", authors: "Max Muster", toc: false,
  ai-tools: (
    (name: "ChatGPT (GPT-5)", purpose: "Language editing of the introduction and the conclusion", sections: ("1", "5")),
    (name: "DeepL", purpose: "Translation of the German abstract", sections: "Abstract"),
    (name: "GitHub Copilot", purpose: "Completion of the analysis scripts", sections: [Appendix A]),
  ))
= Introduction
#lorem(60)
