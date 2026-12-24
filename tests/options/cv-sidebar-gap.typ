// Template options: cv with a sidebar of 5 columns, 2 of them empty.
#import "../../lib.typ": *
#let data = yaml("../../examples/cv-sidebar/data.yaml")
#show: cv.with(data: data, sidebar-columns: 5, sidebar-gap: 2)
