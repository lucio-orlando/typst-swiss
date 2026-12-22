// Template options: cv with sidebar and the label/profile settings.
#import "../../lib.typ": *
#let data = yaml("../../examples/cv-sidebar/data.yaml")
#show: cv.with(data: data, sidebar-side: "right", sidebar-columns: 5, label-columns: 3, profile-size: "body")
