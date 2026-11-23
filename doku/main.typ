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
    image("../" + outline, width: 100%),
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
Um die geometrische Struktur von zwei Flaggen zu vergleichen, berechnen wir die euklidischen Abstände zwischen ihren Konturpixeln. Dazu prüfen wir bei jedem Pixel die Nachbarn oben links, links, unten links und oben. Sobald mindestens einer dieser vorhandenen Nachbarn einen anderen RGBA-Wert hat, wird der Pixel als Konturpixel gezählt. Wir suchen nur an den vier Nachbarn, da wir sonst die Kontur doppelt so breit erfasst werden würde. Ein Bildrand wird allein durch seine Lage am Rand noch nicht zur Kontur.

Für jeden Konturpixel der ersten Flagge wird der nächste Konturpixel der anderen Flagge gesucht. Zwischen zwei Pixeln kann die Distanz mit
$
  d_"Pixel" = sqrt((x_2 - x_1)^2 + (y_2 - y_1)^2)
$
berechnet werden. Diese Suche führen wir in beide Richtungen durch. Für die Konturpunktmengen $K_A$ und $K_B$ definieren wir den Abstand eines Punktes zur Kontur durch
$
  delta(x, K) = min_(y in K) sqrt((x_1 - y_1)^2 + (x_2 - y_2)^2)
$
Damit lässt sich der Bezug zur Hausdorff-Distanz herstellen. Veltkamp @veltkamp2001shape beschreibt in Abschnitt 4.4 die mittlere Hausdorff-Distanz der Ordnung $p$ für $p >= 1$ und nichtleere Teilmengen $K_A, K_B subset.eq X$ eines endlichen Grundraums $X$ durch
$
  Delta^p(K_A, K_B) =
  (1/(|X|) sum_(x in X) |delta(x, K_A) - delta(x, K_B)|^p)^(1/p).
$
Dabei wird über alle Punkte von $X$ gemittelt. Als Grundraum nutzen wir in unserer Implementierung die Vereinigung der beiden Konturpunktmengen $X = K_A union K_B$.

Für $x in K_A$ gilt $delta(x, K_A) = 0$, da der Punkt selbst zur eigenen Kontur gehört. Damit ist
$
  |delta(x, K_A) - delta(x, K_B)| = delta(x, K_B).
$
Entsprechend gilt für $y in K_B$ der Abstand $delta(y, K_B) = 0$. Diese Abstände zur eigenen Kontur müssen wir deshalb nicht berechnen.

Im Code durchlaufen wir beide Konturlisten und teilen durch die Gesamtzahl ihrer Einträge. Für $p = 2$ ergibt sich daraus
$
  d_"Konturen"(A, B) =
  sqrt(
    (sum_(x in K_A) delta(x, K_B)^2 + sum_(y in K_B) delta(y, K_A)^2)
    / (|K_A| + |K_B|)
  ).
$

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
  d_"Farbe"(c, e) = sqrt((r_c-r_e)^2 + (g_c-g_e)^2 + (b_c-b_e)^2 + (a_c-a_e)^2).
$
Der vierte Kanal $a$ beschreibt die Deckkraft. Jeder Kanal liegt zwischen 0 und 255.

=== Farbanteilmetrik
Zunächst zählen wir die Pixel jeder Farbe und teilen diese Anzahl durch die Gesamtzahl der Pixel. Vollständig transparente Pixel werden dabei zu einer gemeinsamen Farbe zusammengefasst. Die Farben werden nach absteigendem Anteil sortiert. Bei gleichem Anteil entscheidet der RGBA-Wert.

Anschließend wird für jede Farbe der ersten Flagge die nächstgelegene noch vorhandene Farbe der zweiten Flagge gesucht. Von beiden Anteilen ziehen wir jeweils den kleineren Anteil ab. Die Farbdistanz wird mit diesem zugeordneten Anteil multipliziert und zum Ergebnis addiert. Ein aufgebrauchter Anteil wird entfernt.

Die Summe ergibt die Farbanteildistanz. Eine weitere Division durch die Anzahl der Farben findet nicht statt, da die Anteile bereits auf die Gesamtzahl der Pixel bezogen sind. Die Zuordnung ist Greedy und kann deshalb von der Reihenfolge der Flaggen abhängen.

=== Geometrische Farbähnlichkeit
Um die geometrische Farbähnlichkeit zu bestimmen, werden beide Flaggen Pixel für Pixel an denselben Koordinaten verglichen. Das Mittel der Farbdistanzen ergibt die Farblokalitätsdistanz
$
  d_"Farblokalität"(A, B) = 1/(w dot h) sum_(y=0)^(h-1) sum_(x=0)^(w-1)
  d_"Farbe"(A(x,y), B(x,y)).
$
Dabei sind $w$ und $h$ die gemeinsame Breite und Höhe der Bilder. Flaggen mit ähnlichen Farben an denselben Stellen erhalten einen kleineren Wert. Ein identisches Bild hat insgesamt Distanz null. Beispielsweise haben Deutschland und Bulgarien zwar dieselben Konturen, aber wegen ihrer unterschiedlichen Farben eine Gesamtdistanz von 68,2694.

= Umsetzung
Das Programm ist in Rust geschrieben. Wir haben es in die Module `outline`, `shape_similarity` und `color_similarity` aufgeteilt. Sie übernehmen die Konturbestimmung, den Formvergleich und die beiden Farbvergleiche. In `main.rs` werden die Flaggen geladen, die Vergleiche aufgerufen und die Ergebnisse sortiert und ausgegeben.

== Einlesen und Datenhaltung
Ein `Flag` speichert den Ländernamen, das Originalbild und die Konturpunkte. Die verschiedenen Darstellungen haben jeweils eine eigene Aufgabe. Für die Farbvergleiche brauchen wir die ursprünglichen RGBA-Werte. Für den Formvergleich reichen die Koordinaten der Konturpixel.

`Flag::load` leitet den Ländernamen aus dem Dateinamen ohne Endung ab und lädt das Bild mit `image::open`. Anschließend werden die Konturpunkte einmal erzeugt und im `Flag` abgelegt. Weil dieselbe Flagge später mit vielen anderen Flaggen verglichen wird, können diese Daten bei jedem Vergleich wiederverwendet werden.

Die Konturpunkte liegen in einem `Vec<(u32, u32)>`. So speichert der Formvergleich nur die tatsächlich gefundenen Punkte und kann sie der Reihe nach durchlaufen. Die Vergleichsfunktionen erhalten geliehene Referenzen auf die Daten. Deshalb werden die Bilder und Konturlisten beim Aufruf eines Vergleichs nicht kopiert.

`load_flags` liest alle Dateien mit der Endung `.png` aus dem Ordner `flaggen`. Dabei spielt die Groß- und Kleinschreibung der Endung keine Rolle. Die Funktion prüft, ob alle Bilder dieselben Abmessungen haben und mindestens zwei Flaggen vorhanden sind. Gleiche Bildgrößen sind nötig, weil der Pixelvergleich jeweils dieselben Koordinaten in beiden Bildern verwendet.

Nach dem Laden werden die Flaggen nach ihren Namen sortiert. Die Reihenfolge der Verzeichniseinträge hängt vom Dateisystem ab. Durch die Sortierung erhalten wir eine feste Reihenfolge für die Vergleiche und für die Ausgabe bei gleichen Distanzen. Gemeint ist dabei die Zeichenfolgensortierung von Rust.

== Berechnung eines Vergleichs
Die Methode `Flag::compare` fasst die drei Teilberechnungen zusammen. Sie übergibt die Konturpunkte an `pth_order_mean_hausdorff` mit $p = 2$ und die Originalbilder an `cppc_similarity` und `color_proportions_similarity`. Die Teilwerte werden mit den Gewichten $0.5$, $0.3$ und $0.2$ zum Ergebnis zusammengefasst.

Der Rückgabewert `Comparison` enthält sowohl die drei Teilwerte als auch die Gesamtdistanz. Die Suchfunktionen verwenden die Gesamtdistanz zum Sortieren. Beim einzelnen Vergleich werden zusätzlich die Teilwerte ausgegeben, sodass sich erkennen lässt, wie sich das Ergebnis zusammensetzt.

Beim Formvergleich wird für jeden Konturpunkt die gesamte Konturliste der anderen Flagge nach dem nächsten Punkt durchsucht. Die Hilfsfunktion `euklidean_distance` liefert zunächst den quadrierten Abstand. Während der Suche werden diese quadrierten Werte verglichen, und erst beim kleinsten Wert wird die Wurzel gezogen. Das spart Wurzelberechnungen, da Quadrieren für nichtnegative Abstände die Reihenfolge erhält. Wird ein Abstand von null gefunden, endet die Suche für diesen Punkt sofort.

Für die Farbanteile zählt eine `HashMap` die Pixel je RGBA-Wert. Daraus entsteht eine nach Anteil sortierte Liste. Gleiche Anteile werden zusätzlich nach dem RGBA-Wert sortiert, damit die zufällige interne Reihenfolge der `HashMap` das Ergebnis nicht beeinflusst. Die Liste der zweiten Flagge wird während der gierigen Zuordnung verändert. Aufgebrauchte Farben werden entfernt, die verbleibenden Anteile werden für weitere Zuordnungen verwendet. Die Grenze `EPS = 1e-12` verhindert, dass sehr kleine Rundungsreste als relevante Farbanteile weiterverarbeitet werden. Die Histogramme werden im aktuellen Code für jeden Vergleich neu erstellt.

== Suche und Ausgabe
Für eine Länderabfrage sucht `print_neighbors` zuerst die passende Flagge. Dafür werden die Eingabe und die Ländernamen in Kleinbuchstaben umgewandelt. Die gesuchte Flagge steht anschließend an erster Stelle jedes Vergleichs. Sie wird mit allen anderen Flaggen verglichen und selbst aus der Trefferliste ausgeschlossen.

Die Trefferliste enthält Referenzen auf die Ländernamen und die berechneten Distanzen. Wir sammeln alle Treffer, sortieren sie aufsteigend und geben mit `take(5)` die ersten fünf aus. Die vollständige Sortierung hält den Ablauf einfach und legt zugleich eine Reihenfolge aller Kandidaten fest. Wenn weniger als fünf andere Flaggen vorhanden sind, werden entsprechend weniger Treffer ausgegeben.

Für die Paarsuche durchläuft `print_pairs` die sortierte Flaggenliste. Zur Flagge mit Index $i$ werden nur die nachfolgenden Flaggen ab Index $i+1$ verglichen. Dadurch entfallen Selbstvergleiche und doppelte Paare. Die zuerst einsortierte Flagge ist immer das erste Argument. Das ist für die gierige Farbanteilzuordnung wichtig, weil diese von der Reihenfolge der beiden Flaggen abhängen kann.

Sobald zehn Paare mit exakt null Distanz gesammelt wurden, beendet das Programm die äußere Suche. Da alle Teilwerte nichtnegativ sind, können spätere Paare keinen kleineren Wert erreichen. Die Vergleiche zur aktuellen ersten Flagge sind zu diesem Zeitpunkt bereits vollständig berechnet. Der Abbruch spart daher nur die noch folgenden äußeren Durchläufe.

Die Funktion `run` wählt anhand der Kommandozeilenargumente zwischen Länderabfrage, Paarsuche und dem gemeinsamen Beispiellauf. Fehler beim Laden und unbekannte Ländernamen werden als `Result` weitergegeben. `main` schreibt die Fehlermeldung auf die Standardfehlerausgabe und beendet das Programm mit einem Fehlerstatus.


= Verwendete Werkzeuge
Für die Implementierung verwenden wir Rust und Cargo zum Ausführen des Programms. Die Bibliothek `image` (Version 0.25.10) liest die PNG-Dateien ein und ermöglicht den Zugriff auf die Pixel und das Speichern der Konturbilder. Rayon (Version 1.12) verteilt die unabhängigen Vergleiche auf mehrere Threads.

Codex/ChatGPT wurde zur Ergänzung des Programms um die Länder- und Paarsuche, zur Fehlersuche bei den Eingaben der Farbvergleiche und zur Parallelisierung eingesetzt. Außerdem unterstützte es die Prüfung durch Testläufe sowie die Überarbeitung dieser Dokumentation.

Die Dokumentation wird mit Typst und der vorhandenen Dokumentvorlage gesetzt.

#pagebreak()
= Beispiele
Die folgenden Ergebnisse stammen aus dem Aufruf mit `--beispiele` auf den 199 Flaggen im Projektordner. Die Distanzen sind auf vier Nachkommastellen gerundet. Die vier Länderlisten und die zehn Paare entsprechen dem geforderten Umfang auf der BWINF-Website.


== Deutschland
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flagge], [Distanz]),
  [1], [Uganda], [46,6312],
  [2], [Litauen], [50,0204],
  [3], [Kenia], [50,5857],
  [4], [Mosambik], [52,3467],
  [5], [Malawi], [55,3472],
)

== Costa Rica
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flagge], [Distanz]),
  [1], [Thailand], [42,3234],
  [2], [Suriname], [42,3238],
  [3], [Vereinigtes Königreich], [45,5812],
  [4], [Kuba], [52,4378],
  [5], [Kambodscha], [52,5614],
)

== Peru
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flagge], [Distanz]),
  [1], [Frankreich], [19,5828],
  [2], [Italien], [24,2271],
  [3], [Elfenbeinküste], [32,0360],
  [4], [Österreich], [40,1063],
  [5], [Tunesien], [42,2005],
)

== Nepal
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flagge], [Distanz]),
  [1], [Schweiz], [62,5830],
  [2], [Vatikanstadt], [65,4826],
  [3], [Niger], [75,0621],
  [4], [Belgien], [75,4015],
  [5], [San Marino], [80,6565],
)

#pagebreak()
== Die zehn ähnlichsten Paare
#table(
  columns: (auto, 1fr, auto),
  inset: 5pt,
  table.header([Rang], [Flaggenpaar], [Distanz]),
  [1], [Rumänien – Tschad], [5,3415],
  [2], [Irak – Ägypten], [7,4372],
  [3], [Jemen – Ägypten], [8,7789],
  [4], [Irak – Jemen], [9,9248],
  [5], [Australien – Neuseeland], [11,6414],
  [6], [Frankreich – Italien], [11,6640],
  [7], [Mali – Rumänien], [12,9650],
  [8], [Cookinseln – Neuseeland], [13,2035],
  [9], [Bolivien – Ghana], [14,3757],
  [10], [Marokko – Vietnam], [14,5134],
)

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
#raw(
  "fn distance_to_set" + read("../src/shape_similarity.rs").split("fn distance_to_set").last(),
  lang: "rust",
  block: true,
)

== Farbvergleich
#raw(read("../src/color_similarity.rs"), lang: "rust", block: true)

== Auswahl der Treffer
#code-section("../src/main.rs", "fn print_neighbors", "
fn original_comparison")

= Quellen
#bibliography("quellen.bib")
