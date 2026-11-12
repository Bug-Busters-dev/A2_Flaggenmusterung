#import "@preview/algorithmic:1.0.5"
#import "template_official.typ": conf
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
#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  figure(
    stack(
        dir: ttb,
        spacing: 0pt,
        image("flaggen/Burkina Faso.png", width: 200pt),
        image("out/Burkina Faso_outline.png", width: 200pt),
    ),
    caption: [Burkina Faso]
  ),
  figure(
    stack(
        dir: ttb,
        spacing: 0pt,
        image("out/Burkina Faso_outline.png", width: 200pt),
        image("out/Botswana_outline.png", width: 200pt),
    ),
    caption: [Burkina Faso]
  ),
  figure(
    stack(
        dir: ttb,
        spacing: 0pt,
        image("flaggen/Botswana.png", width: 200pt),
        image("out/Botswana_outline.png", width: 200pt),
    ),
    caption: [Botswana]
  )
)
#pagebreak()
Für Flaggen wie die der Niederlande und Frankreich, bestehen beide aus Rechtecken mit jeweils anderen Ausrichtungen. Unsere Metrik kann diese Ähnlichkeit nicht erkennen, wir definieren 
die geometrische Ähnlcihkeit ausschließlich über Konturen:

#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  figure(
    stack(
        dir: ttb,
        spacing: 0pt,
        image("flaggen/Burkina Faso.png", width: 200pt),
        image("out/Burkina Faso_outline.png", width: 200pt),
    ),
    caption: [Burkina Faso]
  ),
  figure(
    stack(
        dir: ttb,
        spacing: 0pt,
        image("out/Burkina Faso_outline.png", width: 200pt),
        image("out/Botswana_outline.png", width: 200pt),
    ),
    caption: [Burkina Faso]
  ),
  figure(
    stack(
        dir: ttb,
        spacing: 0pt,
        image("flaggen/Botswana.png", width: 200pt),
        image("out/Botswana_outline.png", width: 200pt),
    ),
    caption: [Botswana]
  )
)
#grid(
  columns: (1fr, 1fr),
  gutter: 10pt,
  figure(
    image("flaggen/Niederlande.png", width: 130%),
    caption: [Niederlande]
  ),
  figure(
    image("flaggen/Frankreich.png", width: 130%),
    caption: [Frankreich]
  )
)
