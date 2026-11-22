#import "@preview/algorithmic:1.0.5"
#import "template.typ": conf
#import "@preview/cetz:0.4.2"

#import algorithmic: algorithm

#show: conf.with(
  title: "Aufgabe 2: Flaggenmusterung",
  team-id: "00545",
  team-name: "BugBusters",
  authors: (
    "Benjamin Kania, Arne Waldschütz",
  ),
)

#let flag-overlay(base, outline) = box(
  width: 200pt,
)[
  #image("../" + base, width: 200pt)
  #place(
    top + left,
    image("../" + outline, width: 200pt)
  )
]

= Lösungsidee
Als Hauptkriterien für die Ähnlichkeit von zwei Flaggen haben wir Form und Farbe ausgemacht. Für den vergleich verwenden wir drei Algorithmen mit unterschiedlichen Gewichtungen
für das Endergebnis.
Für die Distanz zweier Flagge $A$ und $B$ ist $d(A, b)$ gilt 
$
    d = 0,6*"Form" + 0,3*"Farbanteile" + 0,1*"Farblokalität"
$ 
== Formvergleich
Um die geometrische Struktur von zwei Flaggen zu vergeleichen, berechnen wir die euklidische Distanz der Konturlinien der Flaggen. Jeder Pixel desen direkte und Diagonalen Nachbarn eine
andere Farbe als der Pixel selbst haben, wir als Konturpixel gezählt. Für jeden Konturpixel $i in N$ $N = "Anzahl Konturpixel einer Flagge"$ wird der nächste Pixel unter den Konturpixeln der anderen Flagge gesucht. Zwischen
diesen Pixeln kann die distanz mit 
$
    d_"pixel" = sqrt((x_2 - x_1)^2 + (y_2 - y_1)^2)
$
berechnet werden. Für die Form-Distanz zwischen zwei Flaggen gilt dann die Mean-Hausdorff-Distance:
$
    d_"Konturen" = sum_(i=0)^N d_"pixel"_i
$
Diese Metrik gibt bessere Auskunft über die tatsächliche geometrische Ähnlichkeit von zwei Flaggen, da Flaggen mit Ähnlichen Formen meist Ähnliche Konturen haben. 
Die Metrik kan aber keine Kongruenz von Formen in den Flaggen erkennen. 
Beispielsweise haben die Flaggen von Burkina Faso und Botswana ähnliche Konturen, und ihre geometrische Ähnlichkeit kann von der Metrik erkannt werden:
#align(center)[
  #grid(
    columns: 3,
    gutter: 8pt,

    figure(
      flag-overlay(
        "flaggen/Burkina Faso.png",
        "out/Burkina Faso_outline.png",
      ),
      caption: [Burkina Faso],
    ),

    figure(
      flag-overlay(
        "out/Burkina Faso_outline.png",
        "out/Botswana_outline.png",
      ),
      caption: [Vergleich der Outlines],
    ),

    figure(
      flag-overlay(
        "flaggen/Botswana.png",
        "out/Botswana_outline.png",
      ),
      caption: [Botswana],
    ),
  )
]
#pagebreak()
Für Flaggen wie die der Niederlande und Frankreich, bestehen beide aus Rechtecken mit jeweils anderen Ausrichtungen. Unsere Metrik kann diese Ähnlichkeit nicht erkennen, wir definieren 
die geometrische Ähnlcihkeit ausschließlich über Konturen:

#grid(
  columns: 3,
  gutter: 8pt,

  figure(
    flag-overlay(
      "flaggen/Niederlande.png",
      "out/Niederlande_outline.png",
    ),
    caption: [Niederlande],
  ),

  figure(
    flag-overlay(
      "out/Frankreich_outline.png",
      "out/Niederlande_outline.png",
    ),
    caption: [Vergleich der Outlines],
  ),

  figure(
    flag-overlay(
      "flaggen/Frankreich.png",
      "out/Frankreich_outline.png",
    ),
    caption: [Frankreich],
  ),
)

== Farbvergleich
Um die farbliche Ähnlichkeit zweier Flaggen zu vergleichen verwenden wir zwei verschiedene Metriken. Die erste vergleicht nur Anteile von Farben in den Flaggen, 
ohne deren geometrische Ähnlichkeit einzuberechnen. Die zweite ist dann vorallem für diese gedacht.
=== Farbanteilmetrik
Für diese Metrik werden zunächst jeweils alle Farben beider Flaggen zusammen mit ihren Quantitativen Anteilen in eine Liste sortiert.
Anschließend wird für jede Farbe in der einen Liste, die jeweils nächste in der Liste der anderen Flagge gesucht, und deren Farbdistanz 
mittels euklidischer Distanz im 4d Kanalraum berechnet. 
Diese Distanzen werden dann, gewichtet mit den jeweiligen Quantitativen Farbanteilen, aufsummiert und gemittelt.
Für ein solches Farbpaar wird jeweils von beiden partnern der jeweils kleinere Abgezogen um keine Quantitätsinformationen zu verlieren.
Durch diese Metrik lassen sich die tatsächlichen Farben und ihre Anteile verleichen.
=== Geometrische Farbähnlichkeit
Um die geometrische Farbähnlichkeit zu bestimmen, werden beide Flaggen Pixel by Pixel verglichen, für beide Pixel wird die euklidische Distanz 
berechnet. Das Mittel aus diesen Distanzen ergibt die geeometrische-farbliche Distanz. Diese Metrik funktioniert, da Flaggen die Ähnliche Farben an den selbem Stellen haben eine niedrigere Distanz als solche haben, welche zwar ähnlcihe Farben, aber an anderen Flaggenstellen haben.