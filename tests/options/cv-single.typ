#import "../../lib.typ": *
#let data = yaml("../../examples/cv-sidebar/data.yaml")
#show: cv.with(data: data, sidebar-side: none, label-columns: 2)
