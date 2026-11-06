also zunächst einmal die distanzformel für zwei pixel p und q:
$
  d(p,q) = sqrt( (x_2-x_1)^2 + (y_2-y_1)^2 )
$
Um aus dieser Formel für einen Pixel die Distanz zu einem Outline Pixel zu berechnen, muss man die Distanzformel für alle Outline Pixel anwenden und das Minimum nehmen.
Also sei $B$ die Menge aller Outline Pixel, dann gilt:
$
  D(x) = min_(p in B) d(x, q)
$
Als naive Lösung (die wir hatten) geht man einfach alle Pixel durch und berechnet die Distanz zu allen Outline Pixeln und nimmt das Minimum. Die Laufzeit ist also $O(n * |B|)$ für ein Bild mit n Pixeln.
Also lowkey ist es nicht sooo schlimm, weil die anzahl an Outline Pixeln sehr viel kleiner ist als die anzahl an Pixeln. (kann man safe auch modilieren.)

und wenn man die funktion quadriert bekommt man ja zwei "eindimensionale" teile
also einmal (x_2-x_1)^2 und  (y_2-y_1)^2.
wir können also ersteinmal die horizontalen Distanzen überprüfen und später die vertikalen Distanzen hinzufügen.
dafür definieren wir eine zwischenfunktion: hierbei betrachten wir eine spalte $x$ und suchen den nächstgelegenen Outline Pixel in dieser Spalte.
$
  g(x,y) = min_(y' : (x,y') in B) (y-y')^2
$

danach fügen wir die vertikalen Distanzen hinzu:
$
  D^2(x,y) = min_(x' : (x',y) in B) (x-x')^2 + g(x',y)
$

zunächst betrachten wir das problem ein dimensional. gegeben einer zahlenreihe $f$ wollen wir
$
  d[q] = min_(p)( (q - p)^2 + f[p] )
$
berechnen. (für unser problem ist f(p) am anfang einem entweder 0 oder unendlich, je nachdem ob p ein outline pixel ist oder nicht. und danach einfach g(p) für die spalte p.)

Geometrisch können wir das nun für jedes p eine funktion aufstellen:
$
  P_p (q) = (q - p)^2 + f[p] 
$
Alle diese Parabeln haben die gleiche Form, jeodch andere Scheitelpunkte S(p, f[p]). Das Problem verändert sich nun zu der Frage, welche Parabel an der Stelle q den kleinsten Wert hat.

und weil die alle parabeln die gleiche form haben, haben zwei parabeln immer genau ein schnittpunkt (außer es ist die gleiche).
man kann also zwei parabeln gleich setzen, sprich:
(q − p₁)² + f₁ = (q − p₂)² + f₂ 
nun können wir durch umformen q^2 wegkürzen und erhalten:
$
  (a-b)^2 = a^2 - 2a b + b^2
$
also

$
  (q - p_1)^2 + f_1 &= (q - p_2)^2 + f_2 \
  q^2 - 2q p_1 + p_1^2 + f_1 &= q^2 - 2q p_2 + p_2^2 + f_2  | - q^2 \
  - 2q p_1 + p_1^2 + f_1 &= - 2q p_2 + p_2^2 + f_2 \
$
Danach bringt man alle terme mit q auf eine Seite:
$
  - 2q p_1 + p_1^2 + f_1 &= - 2q p_2 + p_2^2 + f_2 | + 2q p_2 \
  2p q_2 - 2p q_1 + p_1^2 + f_1 &= p_2^2 + f_2 \
  2q(p_2 - p_1) + p_1^2 + f_1 &= p_2^2 + f_2 \
  2q(p_2 - p_1) &= p_2^2 + f_2 - p_1^2 - f_1 \
$
Nun sortiern wir rechts um:
$
  2q(p_2 - p_1) &= p_2^2 + f_2 - p_1^2 - f_1 \
  2q(p_2 - p_1) &= (p_2^2 - p_1^2) + (f_2 - f_1) \
$
Und lösen nach q auf:
$
  q &= ((p_2^2 - p_1^2) + (f_2 - f_1)) / (2(p_2 - p_1)) \
$
Und q ist dann der Schnittpunkt der beiden Parabeln.

der schnittpunkt der beiden Parabeln gibt nun an, ab welchem q die Parabel von p2 kleiner ist als die Parabel von p1.
also links von q ist die Parabel von p1 kleiner, rechts von q ist die Parabel von p2 kleiner.

Unser eigentliches Ziel war es ja, $d(q) = min_(p in NN)( (q - p)^2 + f[p] )$ zu berechnen.
Also die minimale distanz zu einem outline pixel in der spalte q.
$
  min_p( (q - p)^2 + f[p] ) = min_{p_1, p_2, ...} ( (q - p_1)^2 + f[p_1], (q - p_2)^2 + f[p_2], ... )
$

wir können nun in einer Dimension des Euklidischen Abstandes in O(n) die minimale distanz zu einem outline pixel berechnen. (für jede spalte)
Nun können wir das ganze zunächst vertikal in O(n) berechnen und danach horizontal in O(n) berechnen. Somit haben wir eine O(n) Lösung für das Problem.