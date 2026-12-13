#let template(body) = {
  set text(
    lang: "ru",
    region: "ru",
    size: 14pt,
    overhang: false,
    hyphenate: false,
    font: (
    "Liberation Serif", 
    "Times New Roman", 
    "Libertinus Serif"
  ))
  
  set page(
    binding: left,
    supplement: [стр. ],
    numbering: "1",
    margin: (
      // далее читы на вместимость :)
      top: 1.5cm, bottom: 1.5cm, left: 2.5cm,right: 1cm,
    ),
  )

  set par(
    leading: 0.5em, // TODO: добавить вариации 1 и 1.5
    spacing: 0.5em,
    first-line-indent: (amount: 1.25cm, all: true),
    justify: true,
    justification-limits: (
      spacing: (min: 100%, max: 100%),
    ),
  )

  // TODO: Отступы ровно в одну строку
  let line_width(it, left_inset: 0cm) = context {
    let h = measure([TEXT]).height
    let l = par.leading
    block(above: h + 2 * l, below: h + 2 * l, inset: (left: left_inset), it)
  }


  set heading(numbering: (..args) => numbering("1.1", ..args.pos().slice(1)))
  show heading.where(level: 1): set heading(numbering: none)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): it => {
    counter(heading).step()
    it
    // Номер следующих уровней заголовков сбрасывается; исправление не требуется
  }
  show heading: set text(size: 14pt)
  set heading(supplement: none, hanging-indent: -1.25cm)
  show heading.where(level: 1): set heading(hanging-indent: 0pt)
  show heading: it => line_width(it, left_inset: if it.level == 1 { 0cm } else { 1.25cm })

  // TODO: независимые размеры номера и тела
  show math.equation: set text(
  font: (
    "STIX Two Math", 
    "TeX Gyre Termes Math", 
    "New Computer Modern Math"),
  size: 12pt,
  )
  show math.equation.where(block: true): line_width.with(left_inset: 1.25cm)
  show math.equation.where(block: true): it => align(it, left)
  set math.equation(numbering: "(1)", supplement: none)
  show ref.where(form: "normal"): it => {
    if it.element != none and it.element.func() == math.equation {
      link(it.target)[(#it)]
    } else {
      it
    }
  }
  
  set math.mat(align: right)
  set math.vec(align: right)
  
  let cyr = regex("[\u{0400}-\u{04FF}]")
  let lat = regex("^[A-Za-z]{2,}$")
  
  show math.equation: it => {
    show text.where(style: "normal"): t => {
      let s = t.text
      if s.contains(cyr) or s.contains(lat) {
        text(font: "Liberation Serif", style: "italic", s)
      } else { t }
    }
    it
  }

  show figure: line_width

  show figure.where(kind: table): it => {
    set figure.caption(position: top)
    show figure.caption: set align(left)
    it
  }
  set table(stroke: 0.5pt)
  // TODO: #show table.header: strong
  set table.cell(align: horizon)
  // TODO: исправить колонки максимальной длины
  show table: set text(size: 12pt)

  set figure.caption(separator: [~--~])

  show regex("\\s-(\\s|$)"): [~--~]
  // TODO: короткое тире для диапозонов; решить через regex формул

  show list: it => terms(
    ..it.children.map(item => terms.item([], item.body)),
    separator: [-#h(3pt)],
    hanging-indent: -1.25cm,
  )

  set terms(separator: [~--~], hanging-indent: -1.25cm)
  show terms: it => pad(it, left: 1.25cm)
  show terms: it => {
    show strong: it => emph(it.body)
    it
  }

  show enum: set block(inset: (left: 1.25cm))

  show raw: set text(font: (
    "JetBrains Mono NL", 
    "JetBrainsMonoNL Nerd Font Mono", 
    "DejaVu Sans Mono"
  ))


  show figure.where(kind: raw): set block(breakable: true)
  show raw.where(block: true): set text(size: 10pt)
  show figure.where(kind: raw): set align(left)
  show figure.where(kind: raw): set figure.caption(position: top)
  show raw.where(block: true): set block(
    stroke: (left: 2pt + luma(180)),
    // stroke: (left: 0.5pt),
    inset: (left: 1.5em, top: 0.5em, bottom: 0.5em),
    outset: (left: -0.5em),
  )

  show figure.where(kind: image): set figure(supplement: [Рисунок])

  body
}

// Блок "где" - пояснения символов формулы (СТУ 7.6.5).
#let where(body) = {
  block[
    #set terms(indent: -1em, hanging-indent: (-1.25cm + 1em))
    #place(top + left)[где]
    #body
  ]
}

#import "titlepage.typ": *
