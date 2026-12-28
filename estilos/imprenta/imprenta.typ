// Versión de imprenta: 170 × 240 mm más sangrado, con columna exterior para definiciones, notas y figuras.
#import "@preview/marginalia:0.3.1": note, wideblock, get-left, get-right
#import "/estilos/libro.typ": encajar

#let sangrado = 0.125in // KDP: 0,125 pulgadas arriba, abajo y en el borde exterior

#let azul = rgb("#1F3A5F")
// Libro abierto que precede a las remisiones a capítulos
#let icono-libro = box(height: 0.68em, baseline: 0.04em, image(bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 18'><g fill='none' stroke='#1F3A5F' stroke-width='1.9' stroke-linejoin='round' stroke-linecap='round'><path d='M12 3.6C9.6 1.7 6 1.1 1.2 1.3V14.6C6 14.4 9.6 15 12 16.8C14.4 15 18 14.4 22.8 14.6V1.3C18 1.1 14.4 1.7 12 3.6Z'/><path d='M12 3.6V16.8'/></g></svg>"), format: "svg", height: 100%, alt: "Véase"))
#let ocre = rgb("#B5651D")
#let azul-claro = rgb("#E3EBF3")
#let crema = rgb("#FBF1DC")
#let sans = "Source Sans 3"
#let es-apendice = state("appendix-state", none)

// Fotografía de apertura de cada capítulo: etiqueta del título → imagen
#let aperturas = (
  "sec-introduccion": "/imagenes/000/prado_florido.jpg",
  "sec-coagulacion": "/imagenes/004/prueba_corte_usda.jpg",
  "sec-desuerado": "/imagenes/005/agitacion_cuba_usda.jpg",
  "sec-maduración": "/imagenes/006/camembert_corte.jpg",
  "sec-defectos": "/imagenes/007/foto_gamoneu_desuerado_irregular.jpg",
)
#let con-foto = state("con-foto", false)

// ---------- Columna exterior ----------
#let termino(it) = text(font: sans, size: 0.95em, weight: "semibold", fill: azul, it)
#let definicion(t, d) = note(
  counter: none, shift: true, keep-order: true, alignment: "baseline",
  text-style: (font: sans, size: 7.6pt, hyphenate: true),
  par-style: (justify: false, leading: 0.5em, spacing: 0.6em),
  block-style: (width: 100%, fill: azul-claro, inset: (x: 5pt, y: 5pt)),
  [#text(weight: "bold", fill: azul, t)#h(0.5em)#d],
)

// ---------- Figuras a página completa ----------
// Ocupan una página propia (texto y columna); el texto sigue sin dejar hueco
#let mancha = (ancho: 141mm, alto: 202mm)
#let a-pagina(it) = place(top, float: true, clearance: 0pt, block(width: 100%, height: mancha.alto - 0.1mm, context {
  let dx = if calc.even(here().page()) { -(mancha.ancho - 100mm) } else { 0mm }
  place(top + left, dx: dx, it)
}))
#let pagina(ancho: 141mm, cuerpo) = a-pagina({
  set figure(placement: none)
  box(width: mancha.ancho, height: mancha.alto - 0.1mm, align(center + horizon, box(width: ancho, cuerpo)))
})
// A todo el ancho (texto y columna exterior), al principio de la página (o al final, con lugar="bottom")
#let ancha(ancho: 141mm, lugar: top, cuerpo) = place(lugar, float: true, context {
  let extra = -(mancha.ancho - 100mm)
  let par = calc.even(here().page())
  pad(left: if par { extra } else { 0mm }, right: if par { 0mm } else { extra }, {
    set figure(placement: none)
    align(center, box(width: ancho, cuerpo))
  })
})
// Girada 90°, con el pie hacia el corte exterior tanto en par como en impar
#let apaisada(ancho: 165mm, cuerpo) = a-pagina(context {
  set figure(placement: none)
  let caja = box(width: mancha.alto - 0.1mm, height: mancha.ancho, align(center + horizon, box(width: ancho, cuerpo)))
  let par = calc.even(here().page())
  box(width: mancha.ancho, height: mancha.alto - 0.1mm, place(center + horizon,
    rotate(if par { 90deg } else { -90deg }, reflow: false, caja)))
})

// ---------- Créditos de las imágenes ----------
#let credito(id, cuerpo) = [#metadata((id: id, cuerpo: cuerpo))<credito>]
#let pagina-creditos() = context {
  let todos = query(<credito>)
  if todos.len() == 0 { return }
  heading(level: 1, numbering: none)[Créditos de las imágenes]
  set text(size: 9pt)
  set par(justify: false, first-line-indent: 0pt, spacing: 0.9em)
  let capitulos = query(heading.where(level: 1)).filter(h => h.has("label") and str(h.label) in aperturas)
  [Las fotografías que abren los capítulos #capitulos.map(h => numbering("1", ..counter(heading).at(h.location()))).join(", ", last: " y ") son recortes de figuras del mismo capítulo.]
  // En papel no hay enlaces: se imprime la dirección
  show link: it => if type(it.dest) == str { [#it.body (#text(size: 7.5pt, it.dest.trim("https://", at: start)))] } else { it }
  for c in todos {
    let v = c.value
    par[#text(font: sans, weight: "bold", fill: azul, ref(label(v.id), supplement: [Figura])) (p. #counter(page).at(c.location()).first()). #v.cuerpo]
  }
}

// ---------- Recuadros ----------
#let rotulo(t, color: azul, size: 11pt) = block(above: 0pt, below: 6pt, sticky: true,
  text(font: sans, size: size, weight: "bold", fill: color, t))

#let objetivos(t, cuerpo) = {
  block(width: 100%, fill: white, stroke: (left: 2.5pt + ocre), inset: (left: 10pt, y: 6pt), above: 0pt, {
    set text(font: sans, size: 9.5pt)
    set par(justify: false)
    rotulo(t); cuerpo
  })
  context if con-foto.get() { pagebreak(weak: true) } else { v(6mm) }
}
#let ancho(fondo, color, t, cuerpo) = v(1em, weak: true) + wideblock(block(
  width: 100%, breakable: false, fill: fondo, inset: (x: 12pt, y: 10pt), above: 1.4em, below: 1.6em, {
    set text(font: sans, size: 9.2pt)
    set par(justify: false)
    rotulo(t, color: color); cuerpo
  })) + v(1.3em, weak: true)
#let breve = ancho.with(crema, ocre)
#let resumen = ancho.with(azul-claro, azul)
#let saber-mas = ancho.with(crema, ocre)
#let recuadro = ancho.with(crema, ocre)
// Con la clase .columna, el recuadro ocupa solo la columna de texto
#let recuadro-columna(t, cuerpo) = block(
  width: 100%, breakable: false, fill: crema, inset: (x: 12pt, y: 10pt), above: 1.4em, below: 1.6em, {
    set text(font: sans, size: 9.2pt)
    set par(justify: false)
    rotulo(t, color: ocre); cuerpo
  })

// ---------- Títulos ----------
#let titulo-apendices(it) = it.numbering == none and it.body == [Apéndices]

// Los capítulos empiezan en página impar; la página en blanco queda sin cabecera
#let salto() = {
  pagebreak(weak: true)
  { set page(header: none); pagebreak(weak: true, to: "odd") }
}

#let titulo-capitulo(it) = if not titulo-apendices(it) {
  let numero = if it.numbering != none { counter(heading).display(it.numbering) }
  let foto = if it.has("label") { aperturas.at(str(it.label), default: none) }
  salto()
  con-foto.update(foto != none)
  for clase in ("quarto-float-fig", "quarto-float-tbl", "quarto-float-lst") {
    counter(figure.where(kind: clase)).update(0)
  }
  counter(math.equation).update(0)
  if foto != none {
    // A sangre: ocupa la mitad inferior de la página, sea par o impar
    context place(bottom + left, dx: -(get-left().far + get-left().width + get-left().sep), dy: 18mm + sangrado,
      box(width: page.width, height: 118mm + sangrado, clip: true, {
        image(foto, width: 100%, height: 100%, fit: "cover")
      }))
  }
  block(above: 0pt, below: 9mm, sticky: true, {
    set par(justify: false, leading: 0.4em)
    set text(font: sans, hyphenate: false)
    if numero != none {
      block(below: 4mm, text(size: 15pt, fill: azul, tracking: 0.12em, weight: "regular",
        upper[#if es-apendice.get() == none [Capítulo] else [Apéndice] #numero]))
    }
    block(above: 0pt, text(size: 27pt, weight: "bold", fill: ocre, it.body))
  })
}

#let appendices(titulo, hide-parent: false, doc) = {
  es-apendice.update(titulo)
  counter(heading).update(0)
  set heading(numbering: "A.1")
  doc
}

// ---------- Cabecera: folio y capítulo en par, apartado y folio en impar ----------
#let cabecera = context {
  let p = here().page()
  let caps = query(heading.where(level: 1)).filter(h => h.location().page() <= p and not titulo-apendices(h))
  if caps.len() == 0 or caps.last().location().page() == p or page.numbering == none { return }
  let cap = caps.last()
  let folio = text(size: 10pt, weight: "bold", fill: azul, counter(page).display("1"))
  let fuera = 41mm
  set text(font: sans, size: 8pt)
  if calc.even(p) {
    pad(left: -fuera, {
      folio; h(1.2em)
      if cap.numbering != none { text(fill: azul, if es-apendice.at(cap.location()) == none [CAPÍTULO #numbering("1", ..counter(heading).at(cap.location()))] else [APÉNDICE #numbering("A", ..counter(heading).at(cap.location()))]); h(1em) }
      text(fill: ocre, weight: "semibold", cap.body)
    })
  } else {
    let sec = query(heading.where(level: 2)).filter(h => h.location().page() <= p and h.location().page() >= cap.location().page())
    pad(right: -fuera, align(right, {
      text(fill: ocre, weight: "semibold", if sec.len() > 0 { sec.last().body } else { cap.body })
      h(1.2em); folio
    }))
  }
}

// ---------- Documento ----------
#let imprenta(titulo: none, autor: none, anio: none, doc) = {
  set document(title: titulo, author: autor)
  set page(width: 6.69in + sangrado, height: 9.61in + 2 * sangrado, numbering: none, header: cabecera, footer: none)
  set text(lang: "es", size: 10pt, font: "Libertinus Serif")
  set par(justify: true, first-line-indent: 1.2em, spacing: 0.65em, leading: 0.62em)
  set heading(numbering: "1.1")
  set figure(numbering: n => numbering(if es-apendice.get() != none { "A.1" } else { "1.1" }, counter(heading).get().first(), n))
  show list: set par(first-line-indent: 0pt)

  show heading: set text(font: sans, hyphenate: false)
  show heading.where(level: 2): set text(size: 14pt, fill: azul)
  show heading.where(level: 3): set text(size: 11.5pt, fill: ocre)
  show heading.where(level: 4): set text(size: 10pt, fill: black, style: "italic")
  show heading.where(level: 2): set block(above: 1.8em, below: 0.8em)
  show heading.where(level: 3): set block(above: 1.5em, below: 0.7em)
  show heading.where(level: 4): set block(above: 1.3em, below: 0.6em)

  show figure.caption: it => block(width: 100%, {
    set text(font: sans, size: 8pt); set par(justify: false, first-line-indent: 0pt)
    align(left, [#text(weight: "bold", fill: azul)[#it.supplement #context it.counter.display(it.numbering).] #it.body])
  })
  show figure: set block(above: 1.3em, below: 1.5em)
  set table(inset: (x: 5pt, y: 4.5pt), stroke: none,
    fill: (_, y) => if y == 0 { azul-claro } else { none })
  show table: set text(font: sans, size: 8.5pt, hyphenate: false)
  show table: set par(justify: false, first-line-indent: 0pt)
  show table.cell.where(y: 0): set text(weight: "bold", fill: azul)

  // Centrada en la página, no en la columna de texto
  pad(right: -41mm, align(center)[
    #set par(justify: false)
    #v(5cm)
    #text(font: sans, size: 28pt, weight: "bold", fill: azul, hyphenate: false, titulo)
    #v(3cm) #text(font: sans, size: 14pt, autor) #v(3mm) #anio
  ])
  salto()
  {
    show outline.entry: it => if it.element.func() == heading and titulo-apendices(it.element) { none } else { it }
    outline(title: [Índice], depth: 2, indent: 1.5em)
  }
  set page(numbering: "1")
  show heading.where(level: 1): titulo-capitulo
  // Figuras y tablas flotantes: van al principio o al final de página y el texto rellena el hueco
  set figure(placement: auto)
  set place(clearance: 1.4em)
  show math.equation.where(block: true): it => encajar(it)
  // Remisiones a capítulos y apartados: con un libro abierto y en negrita (las de figuras, tablas y citas no cambian)
  show ref: it => if it.element != none and it.element.func() == heading { icono-libro + sym.wj + h(0.25em) + sym.wj + strong(it) } else { it }
  doc
  pagina-creditos()
}
