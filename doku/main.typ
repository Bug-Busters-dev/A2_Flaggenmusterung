#import "template.typ": conf


#show: conf.with(
  title: "Aufgabe 2: Flaggenmusterung",
  team-id: "00545",
  team-name: "BugBusters",
  authors: (
    "Benjamin Kania, Arne Waldschütz",
  ),
)

#let flag-overlay(base, outline) = box(
  width: 100%,
)[
  #image("../" + base, width: 100%)
  #place(
    top + left,
    image("../" + outline, width: 100%)
  )
]

#pagebreak()
= Lösungsidee
Als Hauptkriterien für die Ähnlichkeit von zwei Flaggen haben wir Form und Farbe ausgemacht. Für den Vergleich verwenden wir drei Algorithmen mit unterschiedlichen Gewichtungen für das Endergebnis.
Für die Distanz zweier Flaggen $A$ und $B$ gilt
$
    d(A, B) = 0.5 dot d_"Konturen"(A, B) + 0.3 dot d_"Farblokalität"(A, B) + 0.2 dot d_"Farbanteile"(A, B).
$
Je kleiner die Distanz, desto ähnlicher sind die Flaggen nach unserem Verfahren. Die Gewichte legen fest, wie stark die drei Teilwerte in das Ergebnis eingehen. Die Teilwerte werden vor der Gewichtung nicht normiert. Deshalb bedeutet das Gewicht $0.5$ keine feste Beteiligung von 50 Prozent am Ergebnis.

== Formvergleich
Um die geometrische Struktur von zwei Flaggen zu vergleichen, berechnen wir die euklidischen Abstände zwischen ihren Konturpixeln. Dazu prüfen wir bei jedem Pixel die Nachbarn oben links, links, unten links und oben. Sobald mindestens einer dieser vorhandenen Nachbarn einen anderen RGBA-Wert hat, wird der Pixel als Konturpixel gezählt. Ein Bildrand wird allein durch seine Lage am Rand noch nicht zur Kontur.

Für jeden Konturpixel der ersten Flagge wird der nächste Konturpixel der anderen Flagge gesucht. Zwischen zwei Pixeln kann die Distanz mit
$
    d_"Pixel" = sqrt((x_2 - x_1)^2 + (y_2 - y_1)^2)
$
berechnet werden. Diese Suche führen wir in beide Richtungen durch. Für die Konturpunktmengen $K_A$ und $K_B$ definieren wir den Abstand eines Punktes zur Kontur durch
$
    delta(x, K) = min_(y in K) sqrt((x_1 - y_1)^2 + (x_2 - y_2)^2)
$
Damit lässt sich der Bezug zur Hausdorff-Distanz herstellen. Veltkamp beschreibt in Abschnitt 4.4 die mittlere Hausdorff-Distanz der Ordnung $p$ für $p >= 1$ und nichtleere Teilmengen $K_A, K_B subset.eq X$ eines endlichen Grundraums $X$ durch
$
    Delta^p(K_A, K_B) =
    (1/(|X|) sum_(x in X) |delta(x, K_A) - delta(x, K_B)|^p)^(1/p).
$
Dabei wird über alle Punkte von $X$ gemittelt. Als Grundraum könnte hier beispielsweise das gesamte Pixelraster dienen. Die Formel und ihre Bezeichnung stammen aus dem verlinkten Paper.

#link("https://webspace.science.uu.nl/~veltk101/publications/art/smi2001.pdf")[Remco C. Veltkamp, Shape Matching: Similarity Measures and Algorithms, Abschnitt 4.4, PDF-Seite 5]

Unsere Implementierung wertet nur die Konturpunkte aus. Für $x in K_A$ gilt $delta(x, K_A) = 0$, da der Punkt selbst zur eigenen Kontur gehört. Damit ist
$
    |delta(x, K_A) - delta(x, K_B)| = delta(x, K_B).
$
Entsprechend gilt für $y in K_B$ der Abstand $delta(y, K_B) = 0$. Diese Abstände zur eigenen Kontur müssen wir deshalb nicht berechnen. Für beliebige Pixel außerhalb der eigenen Kontur gilt diese Vereinfachung nicht.

Im Code durchlaufen wir beide Konturlisten und teilen durch die Gesamtzahl ihrer Einträge. Für $p = 2$ ergibt sich daraus
$
    d_"Konturen"(A, B) =
    sqrt((sum_(x in K_A) delta(x, K_B)^2 + sum_(y in K_B) delta(y, K_A)^2)
    / (|K_A| + |K_B|)).
$
Wir verwenden also das quadratische Mittel der Abstände in beide Richtungen. Gegenüber der Paper-Formel ändern sich auch die betrachteten Punkte und die Normierung. Selbst bei der Wahl $X = K_A union K_B$ zählt unsere Implementierung gemeinsame Konturpunkte im Nenner zweimal, während die Vereinigung sie einmal zählt. Ihre Beiträge zur Summe sind jeweils null. Deshalb stimmt unsere Variante für disjunkte Konturen mit dieser Wahl von $X$ überein, kann bei überlappenden Konturen aber einen kleineren Wert liefern. Die Metrikeigenschaften der Paper-Formel auf einem festen Grundraum lassen sich daraus nicht automatisch auf unsere Variante übertragen. Sind beide Konturen leer, liefert die Funktion null. Ist nur eine Kontur leer, liefert sie unendlich.

Die Metrik berücksichtigt die Lage der Formen im Bild. Sie führt keine Drehung, Verschiebung oder Skalierung aus. Beispielsweise haben Burkina Faso und Botswana beide waagerechte Konturen. Der Stern von Burkina Faso und die zusätzlichen Streifengrenzen von Botswana tragen trotzdem zur Distanz bei.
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
Die Flaggen der Niederlande und Frankreich bestehen beide aus drei Streifen, deren Ausrichtungen unterschiedlich sind. Unsere Metrik bewertet die Abstände der Konturen an ihren tatsächlichen Positionen. Deshalb führt die gemeinsame Eigenschaft „drei Streifen“ allein noch nicht zu einer kleinen Formdistanz.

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
Um die farbliche Ähnlichkeit zweier Flaggen zu vergleichen, verwenden wir zwei verschiedene Verfahren. Das erste vergleicht die Anteile der Farben in den Flaggen. Das zweite berücksichtigt zusätzlich, an welchen Stellen diese Farben vorkommen. Beide Verfahren arbeiten auf den ursprünglichen Flaggenbildern.

Als Abstand zweier Farben verwenden wir die euklidische Distanz im vierdimensionalen RGBA-Raum
$
    d_"Farbe"(c, e) = sqrt(
        (r_c-r_e)^2 + (g_c-g_e)^2 + (b_c-b_e)^2 + (a_c-a_e)^2
    ).
$
Der vierte Kanal $a$ beschreibt die Deckkraft. Jeder Kanal liegt zwischen 0 und 255.

=== Farbanteilmetrik
Zunächst zählen wir die Pixel jeder Farbe und teilen diese Anzahl durch die Gesamtzahl der Pixel. Vollständig transparente Pixel werden dabei zu einer gemeinsamen Farbe zusammengefasst. Die Farben werden nach absteigendem Anteil sortiert. Bei gleichem Anteil entscheidet der RGBA-Wert.

Anschließend wird für jede Farbe der ersten Flagge die nächstgelegene noch vorhandene Farbe der zweiten Flagge gesucht. Von beiden Anteilen ziehen wir jeweils den kleineren Anteil ab. Die Farbdistanz wird mit diesem zugeordneten Anteil multipliziert und zum Ergebnis addiert. Ein aufgebrauchter Anteil wird entfernt. Bei einem Rest von höchstens $10^(-12)$ gilt der Anteil als aufgebraucht.

Die Summe ergibt die Farbanteildistanz. Eine weitere Division durch die Anzahl der Farben findet nicht statt, da die Anteile bereits auf die Gesamtzahl der Pixel bezogen sind. Die Zuordnung ist gierig und kann von der Reihenfolge der Flaggen abhängen. Deshalb ist der gesamte Vergleichswert im mathematischen Sinn nicht zwingend eine symmetrische Metrik.

=== Geometrische Farbähnlichkeit
Um die geometrische Farbähnlichkeit zu bestimmen, werden beide Flaggen Pixel für Pixel an denselben Koordinaten verglichen. Das Mittel der Farbdistanzen ergibt die Farblokalitätsdistanz
$
    d_"Farblokalität"(A, B) = 1/(w dot h) sum_(y=0)^(h-1) sum_(x=0)^(w-1)
        d_"Farbe"(A(x,y), B(x,y)).
$
Dabei sind $w$ und $h$ die gemeinsame Breite und Höhe der Bilder. Flaggen mit ähnlichen Farben an denselben Stellen erhalten einen kleineren Wert. Ein identisches Bild hat insgesamt Distanz null. Beispielsweise haben Deutschland und Bulgarien zwar dieselben Konturen, aber wegen ihrer unterschiedlichen Farben eine Gesamtdistanz von 68,2694.

= Umsetzung
Das Programm ist in Rust geschrieben. Ein `Flag` speichert den Ländernamen, das Originalbild, die Konturpunkte und ein Konturbild. Die PNG-Dateien werden aus dem Ordner `flaggen` geladen und nach Ländernamen sortiert. Die Bilder müssen dieselben Abmessungen haben. Für die Beispiele verwenden wir alle 199 PNG-Dateien aus dem BWINF-Archiv `Flaggen_neu.zip`, das im Projekt unter `flaggen` entpackt ist. Die Bilder haben jeweils 768 mal 256 Pixel.

Die Methode `Flag::compare` ruft die drei Vergleichsfunktionen auf und gewichtet deren Ergebnisse. Für eine Länderabfrage steht die gesuchte Flagge an erster Stelle des Vergleichs. Sie wird mit allen anderen Flaggen verglichen. Nach dem Sortieren nach aufsteigender Distanz geben wir die ersten fünf Treffer aus. Die Flagge selbst wird dabei ausgelassen.

Für die zehn ähnlichsten Paare wird jedes ungeordnete Paar höchstens einmal berücksichtigt. Die in der Sortierung zuerst stehende Flagge ist dabei das erste Argument des Vergleichs. So ist auch bei der gerichteten Farbanteilzuordnung eine feste Reihenfolge gegeben. Bei gleichen Distanzen bleibt die ursprüngliche Reihenfolge nach Ländernamen erhalten. Sobald zehn Paare mit Distanz null gefunden wurden, kann die Suche beendet werden, da keine negative Distanz möglich ist.

== Laufzeit
Mit Rayon werden unabhängige Vergleiche parallel auf die verfügbaren CPU-Kerne verteilt. Die Rechnungen innerhalb eines einzelnen Vergleichs erfolgen weiterhin in derselben Reihenfolge. Wenn die Suche nach dem nächsten Konturpunkt einen Abstand von null findet, kann sie sofort enden.

Für zwei Flaggen mit $k_A$ und $k_B$ Konturpunkten benötigt der Formvergleich im ungünstigsten Fall $O(k_A k_B)$ Zeit. Der Pixelvergleich benötigt $O(w h)$. Für $u$ und $v$ verschiedene Farben umfasst der gierige Abgleich höchstens $u+v$ Zuordnungen. Jede sucht unter bis zu $v$ Farben, wodurch sich $O((u+v)v)$ ergibt. Zusätzlich werden die Histogramme pro Vergleich aufgebaut und sortiert.

Bei $n$ Flaggen umfasst eine Länderabfrage $n-1$ Vergleiche. Für alle Paare sind es höchstens $n(n-1)/2$, bei 199 Flaggen also 19.701. Die Parallelisierung reduziert die Laufzeit abhängig von den verfügbaren Kernen, aber nicht die Anzahl der nötigen Vergleiche.

== Bedienung
Die Aufrufe erfolgen aus dem Projektverzeichnis mit dem Ordner `flaggen`. Zum Kompilieren wird Rust mit Cargo benötigt. Wir verwenden den optimierten Release-Build.

```
cargo run --release -- "Costa Rica"
```
Dieser Aufruf gibt die fünf ähnlichsten Flaggen zu Costa Rica aus. Groß- und Kleinschreibung des Ländernamens spielen keine Rolle.

#raw("cargo run --release -- --paare", block: true)
Dieser Aufruf gibt die zehn ähnlichsten Paare aus.

#raw("cargo run --release -- --beispiele", block: true)
Dieser Aufruf berechnet die vier vorgegebenen Länderlisten und die zehn Paare.

Mit `--hilfe` wird die Aufrufhilfe angezeigt. Ohne Argumente wird der einzelne Vergleich zwischen Burkina Faso und Botswana ausgeführt. Dabei werden die Konturbilder im vorhandenen Ordner `out` gespeichert und die Teilwerte sowie die Laufzeit ausgegeben. Unbekannte Länder, fehlende Bilddateien und unterschiedliche Bildgrößen werden als Fehler gemeldet.

== Grenzen des Verfahrens
Unsere Distanz bildet die ausgewählten Kriterien ab. Eine kleine Distanz muss daher nicht in jedem Fall mit dem menschlichen Eindruck übereinstimmen. Insbesondere beeinflussen die Größenordnung der drei Teilwerte und die gewählten Gewichte die Rangfolge. Eine Anpassung der Bildgröße oder eine Drehung der Flaggen findet nicht statt. Auch transparente Bereiche gehen in die Vergleiche ein.

= Verwendete Werkzeuge
Für die Implementierung verwenden wir Rust und Cargo zum Übersetzen und Ausführen des Programms sowie für den Regressionstest. Die Bibliothek `image` (Version 0.25.10) liest die PNG-Dateien ein und ermöglicht den Zugriff auf die Pixel und das Speichern der Konturbilder. Rayon (Version 1.12) verteilt die unabhängigen Vergleiche auf mehrere Threads.

Codex/ChatGPT wurde zur Ergänzung des Programms um die Länder- und Paarsuche, zur Fehlersuche bei den Eingaben der Farbvergleiche und zur Parallelisierung eingesetzt. Außerdem unterstützte es die Prüfung durch Testläufe und den Abgleich sowie die Überarbeitung dieser Dokumentation anhand des Quelltextes und der BWINF-Vorgaben.

Die Dokumentation wird mit Typst und der vorhandenen Dokumentvorlage gesetzt. Für die Kontrolle der PDF-Ausgabe wird Poppler verwendet. Git dient zur Kontrolle der Änderungen.

#pagebreak()
= Beispiele
Die folgenden Ergebnisse stammen aus dem Aufruf mit `--beispiele` auf den 199 Flaggen im Projektordner. Die Distanzen sind auf vier Nachkommastellen gerundet. Die vier Länderlisten und die zehn Paare entsprechen dem geforderten Umfang auf der BWINF-Website.


== Deutschland
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flagge], [Distanz]),
  [1],
  [Uganda],
  [46,6312],
  [2],
  [Litauen],
  [50,0204],
  [3],
  [Kenia],
  [50,5857],
  [4],
  [Mosambik],
  [52,3467],
  [5],
  [Malawi],
  [55,3472]
)

== Costa Rica
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flagge], [Distanz]),
  [1],
  [Thailand],
  [42,3234],
  [2],
  [Suriname],
  [42,3238],
  [3],
  [Vereinigtes Königreich],
  [45,5812],
  [4],
  [Kuba],
  [52,4378],
  [5],
  [Kambodscha],
  [52,5614]
)

== Peru
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flagge], [Distanz]),
  [1],
  [Frankreich],
  [19,5828],
  [2],
  [Italien],
  [24,2271],
  [3],
  [Elfenbeinküste],
  [32,0360],
  [4],
  [Österreich],
  [40,1063],
  [5],
  [Tunesien],
  [42,2005]
)

== Nepal
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flagge], [Distanz]),
  [1],
  [Schweiz],
  [62,5830],
  [2],
  [Vatikanstadt],
  [65,4826],
  [3],
  [Niger],
  [75,0621],
  [4],
  [Belgien],
  [75,4015],
  [5],
  [San Marino],
  [80,6565]
)

#pagebreak()
== Die zehn ähnlichsten Paare
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flaggenpaar], [Distanz]),
  [1],
  [Rumänien – Tschad],
  [5,3415],
  [2],
  [Irak – Ägypten],
  [7,4372],
  [3],
  [Jemen – Ägypten],
  [8,7789],
  [4],
  [Irak – Jemen],
  [9,9248],
  [5],
  [Australien – Neuseeland],
  [11,6414],
  [6],
  [Frankreich – Italien],
  [11,6640],
  [7],
  [Mali – Rumänien],
  [12,9650],
  [8],
  [Cookinseln – Neuseeland],
  [13,2035],
  [9],
  [Bolivien – Ghana],
  [14,3757],
  [10],
  [Marokko – Vietnam],
  [14,5134]
)

== Auswertung
Rumänien und Tschad bilden mit 5,3415 das ähnlichste Paar in diesem Datensatz. Auch Irak, Jemen und Ägypten weisen untereinander kleine Distanzen auf. Damit findet das Programm weitere ähnliche Flaggenpaare.

Die Länderlisten zeigen zugleich die Grenzen der Bewertung. Für Deutschland steht Uganda an erster Stelle. Die Kombination aus Konturabständen, Farbanteilen und Farblokalität führt hier zu einer anderen Rangfolge, als man sie allein anhand der Streifenanzahl erwarten könnte. Die Werte sind daher als Ergebnis unserer festgelegten Vergleichsfunktion zu verstehen.

Der Regressionstest vergleicht zusätzlich Deutschland mit Bulgarien und Deutschland mit sich selbst. Obwohl Deutschland und Bulgarien dieselben Konturpunkte besitzen, sind beide Farbteilwerte positiv. Für Deutschland mit sich selbst ergeben alle drei Teilwerte und die Gesamtdistanz null.

#pagebreak()
= Quelltext
Die folgenden Auszüge zeigen die wesentlichen Schritte. Der vollständige Quelltext liegt in den Rust-Dateien im Ordner `src`.

#let code-section(file, start, end) = {
  let source = read(file)
  let section = source.split(start).at(1).split(end).first()
  raw(start + section, lang: "rust", block: true)
}
#show raw.where(block: true): set text(size: 8pt)

== Berechnung der Gesamtdistanz
#code-section("../src/main.rs", "    fn compare(", "
}

struct Comparison")

== Konturbestimmung
#code-section("../src/outline.rs", "pub fn generate_outline", "
pub(crate) fn image_from_outline")

== Formvergleich
#code-section("../src/shape_similarity.rs", "pub(crate) fn pth_order_mean_hausdorff", "
// Manhatten")
#code-section("../src/shape_similarity.rs", "fn euklidean_distance", "
fn distance_to_set")
#raw("fn distance_to_set" + read("../src/shape_similarity.rs").split("fn distance_to_set").last(), lang: "rust", block: true)

== Farbvergleich
#raw(read("../src/color_similarity.rs"), lang: "rust", block: true)

== Auswahl der Treffer
#code-section("../src/main.rs", "fn print_neighbors", "
fn original_comparison")

= Quellen
Die Aufgabenbeschreibung, die vorgegebenen Flaggenbilder und die Beispielländer sind auf der Seite zum 45. Bundeswettbewerb verlinkt. Dort wird auch die Erläuterung der verwendeten Werkzeuge einschließlich KI verlangt.

#link("https://bwinf.de/bundeswettbewerb/45/")[BWINF, 45. Bundeswettbewerb Informatik]

Die Hinweise zur Einsendung nennen die geforderten Bestandteile der Dokumentation.

#link("https://bwinf.de/bundeswettbewerb/einsenden/")[BWINF, Struktur der Dokumentation]

Für den Bezug zur mittleren Hausdorff-Distanz verwenden wir Abschnitt 4.4 des folgenden Papers.

#link("https://webspace.science.uu.nl/~veltk101/publications/art/smi2001.pdf")[Remco C. Veltkamp (2001), Shape Matching: Similarity Measures and Algorithms, PDF-Seite 5]

Die Quellen wurden am 22. November 2026 abgerufen.
