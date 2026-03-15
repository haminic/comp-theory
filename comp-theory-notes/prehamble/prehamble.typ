#import "@preview/showybox:2.0.4": *
#import "@preview/physica:0.9.8": *
#import "@preview/cuti:0.4.0": fakeitalic, fakebold, fakesc
#import "loverice/loverice.typ": *


/* MARK: + MACROS
┏━━━━━━━━━━━━━━━━━━━━━┓
┃ --- Math Macros --- ┃
┗━━━━━━━━━━━━━━━━━━━━━┛
*/

// physicsa overrides

#let braket(..sink) = {
  let args = sink.pos()  // array

  let bra = args.at(0, default: none)
  let ket = args.at(-1, default: bra)
  let padding = h(0.05em)

  if args.len() <= 2 {
    $ lr(angle.l bra padding mid(|) padding ket angle.r) $
  } else {
    let middle = args.at(1)
    $ lr(angle.l bra padding mid(|) padding middle padding mid(|) padding ket angle.r) $
  }
}

#let differential(..sink) = {
  let (args, kwargs) = (sink.pos(), sink.named())  // array, dictionary

  let orders = ()
  let var_num = args.len()
  let default_order = [1]  // a Content holding "1"
  let last = args.at(args.len() - 1)
  if type(last) == content {
    if last.func() == math.lr and last.at("body").at("children").at(0) == [\[] {
      var_num -= 1
      orders = __extract_array_contents(last)  // array
    } else if __content_holds_number(last) {
      var_num -= 1
      default_order = last  // treat as a single element
      orders.push(default_order)
    }
  } else if type(last) == int {
    var_num -= 1
    default_order = [#last]  // make it a Content
    orders.push(default_order)
  }

  let dsym = kwargs.at("d", default: $upright(d)$)
  let compact = kwargs.at("compact", default: false)
  // Why a very thin space is the default joiner: see TeXBook, Chapter 18.
  // math.thin (1/6 em, thinspace in typography) is used to separate the
  // differential with the preceding function, so to keep visual cohesion, the
  // width of this joiner inside the differential shall be smaller.
  let prod = kwargs.at("p", default: if compact { none } else { math.thin })

  let difference = var_num - orders.len()
  while difference > 0 {
    orders.push(default_order)
    difference -= 1
  }

  let arr = ()
  for i in range(var_num) {
    let (var, order) = (args.at(i), orders.at(i))
    if order != [1] {
      arr.push($dsym^#order#var$)
    } else {
      arr.push($dsym#var$)
    }
  }
  // Smart spacing, like Typst's built-in "dif" symbol. See TeXBook, Chapter 18.
  $op(#arr.join(prod))$
}

#let dd = differential

#let avg = expectationvalue

#let ang(..sink) = $angle.l #sink.pos().join($,$) angle.r$

#let dvil = dv.with(s: "/")

#let pdvil = pdv.with(s: "/")

#let bcancel = math.cancel.with(inverted: true)

#let test = evaluated
#let evaluated(delim: math.paren, expression) = $lr(delim expression |)$

#let colon = math.class("punctuation", math.colon)
// (use : for division colon)

#let hbar = math.planck

#let pm = math.plus.minus
#let mp = math.minus.plus


/* MARK: + ALT SCRIPTS
┏━━━━━━━━━━━━━━━━━━━━━━━━━━━┓
┃ --- Alternate Scripts --- ┃
┗━━━━━━━━━━━━━━━━━━━━━━━━━━━┛
*/

// A hack to use another font for blackboard bold
#let bb(it) = context math.class("normal", box(height: 0.5em, inset: (left: -0.05em, right: -0.04em), align(bottom, {
  show math.equation: set text(font: "TeX Gyre Schola Math")
  let size = 1em.to-absolute(); let res = math.bb(it)
  if size >= 11pt { $#res$ }
  else if size >= 7.7pt { $script(#res)$ }
  else { $sscript(#res)$ }
})) + h(0pt))

#let AA = $bb(A)$; #let BB = $bb(B)$; #let CC = $bb(C)$; #let DD = $bb(D)$; #let EE = $bb(E)$; #let FF = $bb(F)$; #let GG = $bb(G)$; #let HH = $bb(H)$; #let II = $bb(I)$; #let JJ = $bb(J)$; #let KK = $bb(K)$; #let LL = $bb(L)$; #let MM = $bb(M)$; #let NN = $bb(N)$; #let OO = $bb(O)$; #let PP = $bb(P)$; #let QQ = $bb(Q)$; #let RR = $bb(R)$; #let SS = $bb(S)$; #let TT = $bb(T)$; #let UU = $bb(U)$; #let VV = $bb(V)$; #let WW = $bb(W)$; #let XX = $bb(X)$; #let YY = $bb(Y)$; #let ZZ = $bb(Z)$

// Same goes for scr font
#let scr(it) = context math.class("normal", box(height: 0.5em, align(bottom, {
  show math.equation: set text(font: "STIX Two Math", stylistic-set: 1)
  let size = 1em.to-absolute(); let res = math.cal(it)
  if size >= 11pt { $#res$ }
  else if size >= 7.7pt { $script(#res)$ }
  else { $sscript(#res)$ }
})) + h(0pt))


/* MARK: + FORMAT
┏━━━━━━━━━━━━━━━━━━━━┓
┃ --- Formatting --- ┃
┗━━━━━━━━━━━━━━━━━━━━┛
*/

#let fakeitalic = fakeitalic.with(ang: -10deg)

#let sf-style = (font: "K2D")
#let sf(body) = {
  text(..sf-style)[#body]
}

#let accent-color = color.rgb(191, 0, 64)
#let accent(body) = {
  text(fill: accent-color)[#body]
}

#let shaded(
  color: accent-color,
  transparent: true,
  radius: 3pt,
  padding: 0.28em,
  body
) = {
  box(
    fill: if transparent { color.transparentize(80%) } else { color }, inset: (x: padding, y: 0pt),
    outset: (y: 4pt),
    radius: radius,
    body
  )
}


/* MARK: + PLACES
┏━━━━━━━━━━━━━━━━━━━━━━┓
┃ --- Places Macro --- ┃
┗━━━━━━━━━━━━━━━━━━━━━━┛
*/

#let the-heading(level) = {
  let h1 = query(heading.where(level: level).before(here()))
  if h1.len() == 0 { return (0, []) }
  return (counter(heading).get().at(level - 1), h1.at(-1).body)
}


/* MARK: + BOXES
┏━━━━━━━━━━━━━━━┓
┃ --- Boxes --- ┃
┗━━━━━━━━━━━━━━━┛
*/

#let round-box(box-color: color.rgb(15, 130, 172), head-bar: true, title, body) = showybox(
  frame: (
    border-color: box-color,
    title-color: box-color,
    body-color: box-color.lighten(90%),
    radius: 10pt,
    thickness: 1.5pt
  ),
  shadow: (
    offset: 3.5pt,
    color: color.black.transparentize(80%)
  ),
  title-style: (
    color: color.white,
    weight: "bold",
    sep-thickness: 1.5pt,
  ),
  title: if head-bar { sf[#title] } else { "" }
)[#if not head-bar [*#sf[#text(fill: box-color.darken(20%))[#title]]* ]#body]


#let quote-box(box-color: color.rgb(11, 150, 117), title, body) = showybox(
  frame: (
    border-color: box-color,
    body-color: box-color.lighten(90%),
    thickness: (left: 3pt),
    radius: 0pt
  ),
)[*#sf[#text(fill: box-color.darken(20%))[#title]]* #body]


#let rect-box(box-color: color.rgb(72, 57, 158), head-bar: true, title, body) = showybox(
  frame: (
    border-color: box-color,
    title-color: box-color,
    body-color: box-color.lighten(90%),
    radius: 3pt,
    thickness: 1.5pt
  ),
  shadow: (
    offset: 3.5pt,
    color: color.black.transparentize(80%)
  ),
  title-style: (
    color: color.white,
    weight: "bold",
    sep-thickness: 1.5pt,
  ),
  sep: (
    thickness: 1.5pt,
    dash: "densely-dashed"
  ),
  title: if head-bar { sf[#title] } else { "" }
)[#if not head-bar [*#sf[#text(fill: box-color.darken(20%))[#title]]* ]#body]


#let proof(color: accent-color, head: "Proof", has-top: true, has-qed: true, body) = [
  #if has-top [
    #block(sticky: true)[
      #line(length: 100%)
      #v(-0.2em)
    ]
  ]
  #block(sticky: true)[
    #if head != "" [*#shaded(color: color)[#head.]* #h(0.2em)]
    #body
    #if has-qed [#h(1fr) #text(size: 1.5em, top-edge: 0pt)[#sym.square]]
  ]
  #v(-0.2em)
  #line(length: 100%)
]

#let soln = proof.with(head: "Sol")


/* MARK: + BOXES+
┏━━━━━━━━━━━━━━━━┓
┃ --- Boxes+ --- ┃
┗━━━━━━━━━━━━━━━━┛
*/

#let def-box(body) = quote-box([Definition.], body)

#let thm-color = color.rgb(15, 130, 172)
#let thm-box(body) = quote-box(box-color: thm-color, [Theorem.], body)
#let thm-box-with-proof(thm-body, proof-body) = [
  #thm-box(thm-body)
  #proof(color: thm-color, has-top: false, proof-body)
]

#let problem-box(
  title: "",
  n,
  p: 1,
  number-format: n => { str(the-heading(1).at(0)) + "." + str(n) },
  box-color: color.rgb("#bf0040"),
  attachment: soln,
  body,
  sol
) = context [
  #let choice = calc.rem-euclid((the-heading(1).at(0) + the-heading(2).at(0)), 7)
  #let actual-color = if box-color == "rainbow" {
    if choice == 0 { color.green.rotate(40deg).darken(20%) }
    else if choice == 1 { color.purple }
    else if choice == 2 { color.blue }
    else if choice == 3 { color.yellow.rotate(-30deg).darken(5%) }
    else if choice == 4 { color.rgb("#bf0040") }
    else if choice == 5 { color.green.desaturate(10%).darken(30%) }
    else { color.orange }
  } else { box-color }
  #counter("problem").update(n)
  #set math.equation(numbering: (..nums) => [(#smallcaps[p]#number-format(n).#nums.pos().map(str).join("."))], supplement: none)
  #counter(math.equation).update(0)
  #set enum(numbering: "(a)")
  #rect-box(
    box-color: actual-color
  )[
    Problem #number-format(n)#text(weight: "regular")[#if title.len() > 0 [ (#title)].
    #h(1fr)] #if p > 0 {
      text(size: 0.8em, fill: actual-color)[#shaded(
        color: white, transparent: false, radius: 100pt, padding: 6pt
      )[PAGE #p]]
    }
  ][#body]
  #attachment(color: actual-color, has-top: false)[
    #sol
  ]
]


/* MARK: + PSEUDOCODE
┏━━━━━━━━━━━━━━━━━━━━┓
┃ --- Pseudocode --- ┃
┗━━━━━━━━━━━━━━━━━━━━┛
*/

// symbols & macros
#let gets = math.arrow.l
#let pseudocode-list = pseudocode-list.with(hooks: 0.5em)
#let pseudocode-figure(fig-options: (:), pseudocode-options: (booktabs: true, booktabs-stroke: 1pt), body) = [
  #show figure: set block(breakable: true)
  #figure(..fig-options, pseudocode-list(..pseudocode-options, body))
]

// typesetting
#let Cst(body) = $#smallcaps(body)$
#let Call(body) = $#Cst(body) #h(0.05em)$
#let Type(body) = $#smallcaps(body)$
#let Typewith(body, args) = $#smallcaps(body) #h(0.05em) avg(args)$
#let Var(body) = $#[_#body _]$

// logic
#let Not = [*not*]
#let And = [*and*]
#let Or = [*or*]
#let Xor = [*xor*]

// #let no-hook = []
// conditionals
#let Ifi(body) = [*if* #body *then*]
#let If(body) = [#Ifi(body);:]
#let Elsei = [#no-hook *else*]
#let Else = [#Elsei;:]
#let Elseifi(body) = [#no-hook *else if* #body *then*]
#let Elseif(body) = [#Elseifi(body);:]
#let Switch(body) = [*switch* #body:]
#let Casei(body) = [#no-hook *case* #body *do*:]
#let Case(body) = [#Casei(body);:]

// loops
#let Loop = [*loop*:]
#let For(body) = [*for* #body *do*:]
#let While(body) = [*while* #body *do*:]
#let Dowhile(body) = [*do while* #body:]
#let Loopuntil(body) = [*loop until* #body:]
#let Continue = [*continue*]

// body
#let Procedure(body, args) = [*Procedure* $#Call[#body] (args)$:]
#let Function(body, args) = [*Function* $#Call[#body] (args)$:]
#let Struct(body) = [*Struct* #body:]
#let Class(body) = [*Class* #body:]
#let Field = [*field*]
#let Method(body, args) = [*method* $#Call[#body] (args)$:]

// constants
#let True = Cst[true]
#let False = Cst[false]
#let Nil = Cst[nil]

// other
#let New(body) = $#[*new*] body$
#let Return(body) = [*return* #body]
#let End = [*end*]
#let Comment(body) = text(fill: gray.darken(20%))[\/\/ #body]


/* MARK: + PREHAMBLE
┏━━━━━━━━━━━━━━━━━━━┓
┃ --- Prehamble --- ┃
┗━━━━━━━━━━━━━━━━━━━┛
*/

// style: "serif", "formal", "sans"
#let prehamble(chapter-word: "Chapter", max-depth: 2, style: "formal", doc) = {

  /*
  MARK: Show Rules
  */

  // issue on: https://github.com/typst/typst/issues/529
  // code fix from: https://gist.github.com/PgBiel/c530ae8ac937469510ab382e03a6ba2b
  import "fix-lists.typ": fix-lists
  import "@preview/quick-maths:0.2.1": shorthands
  // show: shorthands.with(
  //   ($+-$, $plus.minus$),
  //   ($|-$, math.tack),
  // )
  show: fix-lists

  show figure: set block(above: 0.8em, below: 0.8em)

  show math.equation: set block(breakable: true)

  /*
  MARK: Font Setup
  */

  let font = if style == "serif" { ("stix two text", "noto serif thai") }
  else if style == "formal" { ("new computer modern", "laksaman") }
  else if style == "sans" { ("noto sans", "sarabun") }
  else if style == "modern" { style = "sans"; ("noto sans", "noto sans thai") }

  let stretch = if style == "serif" { 90% }
  else if style == "formal" { 100% }
  else if style == "sans" { 100% }

  set text(
    font: font,
    lang: "th",
    size: 11pt,
    stretch: stretch,
  )

  set par(
    justify: true,
    // first-line-indent: 20pt,
    linebreaks: "optimized"
  )

  let math-font = if style == "serif" { ("stix two math", "noto serif thai") }
  else if style == "formal" { ("new computer modern math", "sarabunny") }
  else if style == "sans" { ("noto sans math", "sarabun") }

  show math.equation: set text(
    font: math-font,
    weight: "regular",
    stylistic-set: 3
  )

  set math.equation(
    numbering: (..nums) => [(#the-heading(1).at(0).#nums.pos().map(str).join("."))],
    supplement: none,
    number-align: bottom
  )

  /*
  MARK: Font Shapes
  */

  set underline(offset: 0.2em, stroke: stroke(thickness: 0.06em))

  let apply-fake-italic(font: "noto serif thai", it) = {
    let has-thai(s) = s.contains(regex("[ก-๙]"))
    if text.font == font or text.font.contains(font) {
      if "text" in it.body.fields() and has-thai(it.body.text) {
        fakeitalic(it)
      } else if "children" in it.body.fields() and {
        let apply-italic = false
        for elem in it.body.children {
          if has-thai(elem.text) {
            apply-italic = true
          }
        }
        apply-italic
      } {
        fakeitalic(it)
      } else {
        it
      }
    } else {
      it
    }
  }

  show emph: it => apply-fake-italic(it)

  // Math font fix

  let text-math-font = if style == "serif" { "stix two text" }
  else if style == "formal" { "new computer modern" }
  else if style == "sans" { "noto sans" }

  show smallcaps: it => {
    if text.font == math-font {
      set text(font: text-math-font)
      it
    } else {
      it
    }
  }

  show emph: it => {
    if text.font == math-font {
      set text(font: text-math-font)
      it
    } else {
      it
    }
  }

  show strong: it => {
    if text.font == math-font {
      set text(font: text-math-font)
      it
    } else {
      it
    }
  }

  /*
  MARK: Head & Foot
  */

  set page(
    header: context {
      if page.numbering != "1" {
        return {}
      }
      let h1-after = query(heading.where(level: 1).after(here()))
      if h1-after.len() == 0 or h1-after.at(0).location().page() != here().page() {
        let the-h1 = the-heading(1)
        let authors = document.author
        return text(size: 10pt)[#sf[
          *#document.title* #if authors.len() > 0 [-- #authors.at(0)] #h(1fr) *#chapter-word #the-h1.at(0).* #the-h1.at(1) \
          #v(-0.6em)
          #line(length: 100%)
          #v(-1em)
        ]]
      }
    },
    footer: context {
      if page.numbering == {} {
        return {}
      }
      return align(center, text(size: 10pt, sf[
        \- #numbering(page.numbering, ..counter(page).get()) -
      ]))
    }
  )

  /*
  MARK: Headings
  */

  let heading-size(level) = {
    if level == 1 { return 22pt }
    if level == 2 { return 18pt }
    if level == 3 { return 16pt }
    return 12pt
  }

  let heading-symbol(level) = {
    if level == 1 { return sym.diamond.filled}
    if level == 2 { return sym.triangle.filled.r }
    if level == 3 { return sym.triangle.stroked.r }
    return {}
  }

  set heading(numbering: "1.")

  // Helper function
  let labelled-body(label, body) = table(
    columns: (auto, 1fr),
    inset: 0pt, stroke: 0pt, align: left,
    label, body
  )

  show heading: it => {
    set text(size: heading-size(it.level))
    sf(labelled-body(
      accent[#heading-symbol(it.level) #if it.level <= max-depth [#counter(heading).get().map(str).join(".").]~],
      it.body
    ))
  }

  let chapter-divider = [#h(12pt)#text(fill: color.gray)[|]#h(12pt)]
  show heading.where(level: 1): it => {
    if counter(page).get().at(0) > 1 [#pagebreak()]
    counter(math.equation).update(0)
    v(50pt)
    set text(size: heading-size(it.level))
    sf(labelled-body(
      accent(
        if the-heading(1).at(0) < 1 [#heading-symbol(it.level)~]
        else [#chapter-word #the-heading(1).at(0) #chapter-divider~]),
      it.body
    ))
    v(24pt)
  }

  /*
  MARK: Outline
  */

  // Not used yet but might be useful for more complex formatting
  let retrieve-raw-nums(it) = {
    it.prefix().text.trim(".").split(".").map(int)
  }

  show outline.entry: it => {
    block(link(
      it.element.location(),
      it.indented(
        text(
          weight: if it.level <= max-depth { "bold" } else { "regular" },
          accent[#heading-symbol(it.level)#if it.level <= max-depth [~#it.prefix()]]
        ),
      it.inner())
    ))
  }

  show outline.entry.where(level: 1): it => {
    set text(weight: "bold", ..sf-style)
    block(link(
      it.element.location(),
      it.indented(accent[#chapter-word #it.prefix()], it.inner()),
    ))
  }

  show outline.entry.where(level: 1): set block(above: 2em, below: 1em)
  show outline.entry.where(level: 2): set block(above: 0.8em)

  set outline.entry(fill: text(fill: gray, repeat(gap: 0.3em)[.]))
  set outline(indent: 1.5em, depth: max-depth, title: "Table of Contents")

  show outline: it => {
    it
    pagebreak()
  }

  /*
  MARK: Title
  */

  let title-page() = [
    #v(1fr)
    #align(center)[#sf[
      #set par(spacing: 0.8em)
      #text(size: 26pt)[*#context document.title*]

      #text(size: 18pt)[#context {
        let authors = document.author
        if authors.len() > 0 [
          by #authors.at(0)
        ]
      }]

      #v(200pt)
      #text(size: 14pt)[#context document.date.display("[month repr:long] [day], [year]")]
    ]]
    #v(1fr)
    #pagebreak()
  ]

  /*
  MARK: Doc Setup
  */

  {
    // title
    counter(page).update(0)
    set page(numbering: {})
    title-page()

    // front matter
    counter(page).update(1)
    set page(numbering: "i")
    outline()

    // doc
    counter(page).update(1)
    set page(numbering: "1")
    doc
  }
}
