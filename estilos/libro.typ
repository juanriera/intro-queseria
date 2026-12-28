// Diseño del libro en PDF. Es el mismo de «El queso como biorreactor».
// Lo usan las dos versiones: A4 (pantalla y corrección) e imprenta (170 × 240 mm).

#let azul = rgb("#1F4E79")
// Libro abierto que precede a las remisiones a capítulos
#let icono-libro = box(height: 0.68em, baseline: 0.04em, image(bytes("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 18'><g fill='none' stroke='#1F4E79' stroke-width='1.9' stroke-linejoin='round' stroke-linecap='round'><path d='M12 3.6C9.6 1.7 6 1.1 1.2 1.3V14.6C6 14.4 9.6 15 12 16.8C14.4 15 18 14.4 22.8 14.6V1.3C18 1.1 14.4 1.7 12 3.6Z'/><path d='M12 3.6V16.8'/></g></svg>"), format: "svg", height: 100%, alt: "Véase"))
#let sangrado = 3mm
#let es-apendice = state("appendix-state", none)

// ---------- Figuras y fórmulas: en imprenta, reduce lo que no cabe ----------

// Anchura máxima de las imágenes que no llegan a 250 ppp a mayor tamaño
#let anchura-maxima = (
  "actividad-agua-quesos.png": 105mm,
)

#let absoluta(x) = type(x) == length or (type(x) == relative and x.ratio == 0%)

#let encajar(it, ancho: none, alto: none, fijo: true) = layout(hueco => {
  let m = if fijo { measure(it) } else { measure(width: hueco.width, it) }
  let w = if ancho == none { hueco.width } else { calc.min(ancho, hueco.width) }
  let k = calc.min(1, w / m.width)
  if alto != none { k = calc.min(k, alto / m.height) }
  if k < 0.999 {
    scale(k * 100%, reflow: true, if fijo { box(it) } else { box(width: hueco.width, align(center, it)) })
  } else { it }
})

#let encajar-imagen(it) = {
  let ancho = none
  for (nombre, valor) in anchura-maxima {
    if type(it.source) == str and it.source.ends-with(nombre) { ancho = valor }
  }
  encajar(it, ancho: ancho, alto: 175mm,
    fijo: absoluta(it.width) or (it.width == auto and absoluta(it.height)))
}

// ---------- Recuadros: el título no se queda solo a pie de página ----------

#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(breakable: true, fill: background_color, stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"), width: 100%, radius: 2pt,
    block(breakable: false, width: 100%, below: 0pt,
      block(inset: 1pt, width: 100%, below: 0pt,
        block(fill: background_color, width: 100%, inset: 8pt)[#text(icon_color, weight: 900)[#icon] #title]) + v(45pt)) +
    v(-45pt) +
    if body != [] {
      block(inset: 1pt, width: 100%, block(fill: body_background_color, width: 100%, inset: 8pt, body))
    })
}

// ---------- Capítulos ----------

// En imprenta, los capítulos empiezan en página impar; la página en blanco no lleva número
#let salto(imprenta) = {
  pagebreak(weak: true)
  if imprenta {
    set page(numbering: none)
    pagebreak(weak: true, to: "odd")
  }
}

// Quarto escribe un título «Apéndices» antes del primero; aquí no se muestra
#let titulo-apendices(it) = it.numbering == none and it.body == [Apéndices]

#let titulo-capitulo(it, imprenta) = if not titulo-apendices(it) {
  let numero = if it.numbering != none { counter(heading).display(it.numbering) } else { none }
  let capitulo = numero != none and es-apendice.get() == none
  salto(imprenta)
  for clase in ("quarto-float-fig", "quarto-float-tbl", "quarto-float-lst") {
    counter(figure.where(kind: clase)).update(0)
  }
  counter(math.equation).update(0)
  v(15mm)
  set par(justify: false, leading: 0.45em, first-line-indent: 0pt)
  set text(hyphenate: false, weight: "bold")
  block(width: 100%, sticky: true, above: 0pt, below: 0pt, {
    if numero != none {
      let rotulo = if capitulo { "Capítulo" } else { "Apéndice" }
      block(below: 5mm, text(size: 14pt, weight: "regular", fill: azul)[#rotulo #numero])
    }
    block(above: 0pt, text(size: 26pt, it.body))
  })
  // Un cuarto de página en blanco antes del recuadro inicial del capítulo
  v(if not capitulo { 15mm } else if imprenta { 60mm } else { 74mm })
}

// Quarto llama a esta función al empezar los apéndices
#let appendices(titulo, hide-parent: false, doc) = {
  es-apendice.update(titulo)
  counter(heading).update(0)
  set heading(numbering: "A.1")
  doc
}

// ---------- Documento ----------

#let libro(titulo: none, autor: none, anio: none, imprenta: false, doc) = {
  set document(title: titulo, author: autor)
  set page(paper: "a4", margin: (x: 25mm, y: 25mm)) if not imprenta
  set page(
    width: 170mm + sangrado, height: 240mm + 2 * sangrado,
    margin: (inside: 22mm, outside: 17mm + sangrado, top: 20mm + sangrado, bottom: 20mm + sangrado),
  ) if imprenta
  set page(numbering: none)
  set text(lang: "es", size: 11pt, font: "Libertinus Serif")
  set par(justify: true, first-line-indent: 0pt, spacing: 1.2em)
  set heading(numbering: "1.1")

  // Numeración de figuras y tablas por capítulos
  set figure(numbering: n => {
    let c = counter(heading).get().first()
    numbering(if es-apendice.get() != none { "A.1" } else { "1.1" }, c, n)
  })

  set table(column-gutter: if imprenta { 0pt } else { 0.6em }, inset: if imprenta { (x: 3pt, y: 4pt) } else { 6pt })
  show table: set text(size: 8.5pt) if imprenta

  // Portada
  align(center)[
    #set par(justify: false)
    #v(6cm)
    #block(width: 12cm, text(size: 30pt, weight: "bold", hyphenate: false, titulo))
    #v(3.6cm)
    #text(size: 15pt, autor)
    #v(0.4cm)
    #text(size: 12pt, anio)
  ]
  salto(imprenta)
  {
    show outline.entry: it => if it.element.func() == heading and titulo-apendices(it.element) { none } else { it }
    outline(title: [Índice], depth: 2, indent: 1.5em)
  }

  set page(numbering: "1")
  show heading.where(level: 1): it => titulo-capitulo(it, imprenta)
  show image: it => if imprenta { encajar-imagen(it) } else { it }
  show math.equation.where(block: true): it => if imprenta { encajar(it) } else { it }
  // Remisiones a capítulos y apartados: con un libro abierto y en negrita (las de figuras, tablas y citas no cambian)
  show ref: it => if it.element != none and it.element.func() == heading { icono-libro + sym.wj + h(0.25em) + sym.wj + strong(it) } else { it }
  doc
}
