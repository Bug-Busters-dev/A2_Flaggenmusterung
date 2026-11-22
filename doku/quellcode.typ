// In einer Rust-Datei zwei Kommentarzeilen um den gewünschten Abschnitt setzen:
//   // ANCHOR: bitlaenge
//   fn binary_len(n: u64) -> u32 {
//       u64::BITS - n.leading_zeros()
//   }
//   // ANCHOR_END: bitlaenge
//
// In Dokumentation.typ:
//   #import "quellcode.typ": rust-code
//   #rust-code("/src/main.rs", "bitlaenge")
// Aus dem Projektstamm kompilieren: typst compile --root . docs/Dokumentation.typ

#let rust-code(datei, name) = {
  let zeilen = read(datei).replace("\r\n", "\n").split("\n")
  let startmarke = "// ANCHOR: " + name
  let endmarke = "// ANCHOR_END: " + name
  let marken = zeilen.map(zeile => zeile.trim())

  for marke in (startmarke, endmarke) {
    assert(marken.filter(it => it == marke).len() == 1,
      message: "Erwarte genau eine Zeile mit `" + marke + "` in " + datei)
  }
  let start = marken.position(it => it == startmarke)
  let ende = marken.position(it => it == endmarke)
  assert(start < ende, message: "Endmarke vor Startmarke für " + name + " in " + datei)

  let einzug = zeilen.at(start).split(startmarke).first()
  let code = zeilen.slice(start + 1, ende).map(zeile => {
    if zeile.starts-with(einzug) { zeile.slice(einzug.len()) } else { zeile }
  })
  raw(code.join("\n"), lang: "rust", block: true)
}
