#let source(..args) = {
  let content = args.pos().at(0, default: [opracowanie własne.])

  v(-0.5em)

  align(center)[
    #text(size: 8pt, style: "italic")[
      Źródło: #content
    ]
  ]
}


#let title-page(
  title: "Tytuł projektu",
) = {
  page(
    paper: "a4",
    margin: 2.5cm,
    numbering: none,
  )[
    #set par(
      justify: false,
      first-line-indent: 0pt,
    )

    #figure(
      image("images/swpw-logo.png", width: 66%),
    )

    #v(3cm)

    #align(center)[
      #text(size: 18pt)[
        Programowanie aplikacji internetowych
      ]

      #v(0.5cm)

      #text(size: 24pt, weight: "bold")[
        #title
      ]
    ]

    #v(1fr)

    #align(right)[
      #text(size: 14pt)[
        Sylwia Ziółkowska \
        Patryk Orłowski 57536
      ]
    ]

    #v(1fr)

    #align(center)[
      #text(size: 14pt)[
        Płock 2026 r.
      ]
    ]
  ]
}


#let template(
  title: "Tytuł projektu",
  body,
) = context {
  set text(
    font: "Fira Sans",
    size: 12pt,
    lang: "pl",
    hyphenate: false,
  )

  set par(
    justify: true,
    leading: 8pt,
  )

  set align(left)

  set heading(
    numbering: "1.1.",
  )

  title-page(
    title: title,
  )

  set page(
    paper: "a4",
    margin: (
      top: 2.5cm,
      bottom: 2.5cm,
      left: 2.5cm,
      right: 2.5cm,
    ),

    header: text(
      style: "italic",
      size: 8pt,
    )[
      #title
    ],

    footer: context {
      let current = counter(page).get().first()
      let total = counter(page).final().first()

      let numbering = "Strona " + str(current) + " z " + str(total)

      set text(size: 9pt)

      if calc.odd(current) {
        align(right, numbering)
      } else {
        align(left, numbering)
      }
    },
  )

  // Headings
  show heading.where(level: 1): set block(
    above: 28pt,
    below: 20pt,
  )

  show heading.where(level: 2): set block(
    above: 26pt,
    below: 16pt,
  )

  show heading.where(level: 3): set block(
    above: 22pt,
    below: 12pt,
  )

  // Figures
  show figure.caption: it => {
    set text(size: 8pt)
    set par(justify: false)
    set align(center)

    it
  }

  // Nie odrywaj podpisu od rysunku/tabeli.
  show figure.caption: set block(
    sticky: true,
  )

  // Tables
  show table.cell: it => {
    set text(size: 10pt)
    set par(justify: false)
    set align(left)

    it
  }

  // Pozwala tabelom przechodzić między stronami.
  show figure.where(kind: table): set block(
    breakable: true,
  )

  // Podpis tabeli nad tabelą.
  show figure.where(kind: table): set figure.caption(
    position: top,
  )

  // Lists
  show list: it => {
    set par(justify: false)
    it
  }

  show enum: it => {
    set par(justify: false)
    it
  }

  set quote(block: true)
  show quote: set text(style: "italic")

  outline(
    title: "Spis treści",
    depth: 3,
  )

  body

  pagebreak()

  outline(
    title: [Spis rysunków],
    target: figure.where(kind: image),
    indent: auto,
  )

  pagebreak()

  outline(
    title: [Spis tabel],
    target: figure.where(kind: table),
    indent: auto,
  )
}

