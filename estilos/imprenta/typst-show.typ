#import "@preview/marginalia:0.3.1" as marginalia
#import "/estilos/imprenta/imprenta.typ": *
#show: marginalia.setup.with(
  inner: (far: $margin-geometry.inner.far$, width: $margin-geometry.inner.width$, sep: $margin-geometry.inner.separation$),
  outer: (far: $margin-geometry.outer.far$ + sangrado, width: $margin-geometry.outer.width$, sep: $margin-geometry.outer.separation$),
  top: 24mm + sangrado, bottom: 18mm + sangrado, book: true, clearance: $margin-geometry.clearance$,
)
#show: imprenta.with(titulo: "$title$", autor: "Juan Riera", anio: "2026")
// Pie y tipografía de las figuras colocadas en la columna exterior
#let notefigure = notefigure.with(
  text-style: (font: sans, size: 7.6pt),
  par-style: (justify: false, leading: 0.5em, first-line-indent: 0pt),
)
