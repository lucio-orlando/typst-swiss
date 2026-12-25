// Example: CV with a sidebar. The data's `sidebar` sections, the photo and
// the contact details go into a narrow column. In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#let data = yaml("data.yaml")

#show: cv.with(
  data: data,
  photo: path(data.photo),
  sidebar-side: "left", // or "right"
  sidebar-columns: 4,
)
