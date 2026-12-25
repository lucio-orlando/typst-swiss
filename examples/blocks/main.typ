// Example: every content block in one document. In your own projects use
//   #import "@local/swiss:0.10.0": *
// screenshots: 1,2,3
#import "../../lib.typ": *

#show: swiss.with(
  title: "Weather station",
  subtitle: "Project notes: every content block of typst-swiss in one document",
  authors: "Max Muster",
  date: datetime(year: 2026, month: 12, day: 24),
  numbering: "1.1",
  equation-numbering: "labelled",
  tokens: (region: "ch"),
)

= The project

#quote-block(source: [Max Bill, 1949])[
  Form follows function, and function includes beauty.
]

A small station on the roof measures temperature, humidity and pressure
every minute and sends the readings to a server. These notes follow the
project from the first sketch to the station on the roof.

#timeline(
  ("March 2026", [First sketch, parts ordered for #format-number(184.5, decimals: 2, unit: "CHF")]),
  ("May 2026", [Prototype on the desk, readings every #format-number(60, unit: "s")]),
  ("Sept. 2026", [Station on the roof, #format-number(1250000) readings stored]),
)

#callout(type: "note")[
  The station runs on a single board computer; any board with an I²C
  bus works.
]

= Setting up

#steps(
  ([Connect the sensor], [Four wires: power, ground, data and clock.]),
  ([Install the reader], [One Python package, see below.]),
  ([Start the service], [It reads the sensor and posts every minute.]),
)

#terminal("$ pip install station-reader
Successfully installed station-reader-1.4.2
$ station-reader --interval 60
Reading BME280 on /dev/i2c-1 … ok")

#file-tree("station/
  reader/
    __init__.py
    sensor.py
    upload.py
  config.toml
  README.md")

#callout(type: "warning", title: "Check the address")[
  Some boards ship with the sensor on address `0x77` instead of `0x76`.
]

= Reading the sensor

#code(filename: "reader/sensor.py", line-numbers: true, highlight: (4, 5), caption: [Reading one measurement.])[```python
from bme280 import BME280

def read(bus):
    sensor = BME280(bus, address=0x76)
    data = sensor.sample()
    return data.temperature, data.humidity, data.pressure
```]

The dew point follows from the temperature $T$ and the relative humidity
$phi$ with the Magnus formula, numbered because the text refers to it:

$ T_d = (b dot gamma) / (a - gamma), quad gamma = (a T) / (b + T) + ln(phi / 100) $ <eq-dew>

with $a = 17.62$ and $b = 243.12 thin degree C$. An unlabelled equation
stays unnumbered:

$ p_0 = p dot (1 - (0.0065 h) / (T + 0.0065 h + 273.15))^(-5.257) $

#diff("@@ upload.py @@
-    interval = 30
+    interval = 60
     post(readings)")

= The interface

#api-endpoint("GET", "/v1/readings/{station}", [The readings of one station, newest first.],
  params: (("station", [The station id, e.g. `roof-1`]), ("limit", [How many readings, at most 1000])))

#api-endpoint("POST", "/v1/readings", [Store one reading; the station signs it with its key.])

#figure(caption: [Readings per month.], table(
  columns: (1fr, 1fr, 1fr),
  [Month], [Readings], [Mean temperature],
  [October], format-number(44640), format-number(9.8, decimals: 1, unit: "°C"),
  [November], format-number(43200), format-number(4.2, decimals: 1, unit: "°C"),
  [December], format-number(31104), format-number(-1.6, decimals: 1, unit: "°C"),
) + source[Station roof-1, own measurements]) <tab-month>

#subfigures(caption: [The station before and after the move to the roof.],
  subfigure(rect(width: 100%, height: 3cm, fill: luma(88%), stroke: none), caption: [On the desk], label: <fig-desk>),
  subfigure(rect(width: 100%, height: 3cm, fill: luma(88%), stroke: none), caption: [On the roof]),
) <fig-station>

@tab-month lists the readings; @fig-desk shows the prototype, @eq-dew
gives the dew point.

= Before the next season

#checklist(
  ([Replace the sensor filter], true),
  ([Update the reader to 1.4], true),
  [Add a rain gauge],
  [Move the server to the new host],
)

#callout(type: "tip")[
  Keep a spare sensor: a new one costs less than a lost month of data.
]

#label-row[The live data][
  #qr-code("https://example.com/station/roof-1")
]
