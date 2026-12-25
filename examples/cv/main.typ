// Example: CV from YAML. In your own projects use
//   #import "@local/swiss:0.10.0": *
#import "../../lib.typ": *

#let data = yaml("data.yaml")

#show: cv.with(
  data: data,
  // Paths must be created here so they resolve relative to this file.
  photo: path(data.photo),
)
