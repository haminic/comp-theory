/* MARK: PREAMBLE
┏━━━━━━━━━━━━━━━━━━┓
┃ --- Preamble --- ┃
┗━━━━━━━━━━━━━━━━━━┛
*/

#import "preamble.typ": *

#set document(
  title: "Computational Theory",
  author: "Ham Kittichet",
  date: datetime.today()
)
#show: prehamble.with(style: "serif")

/* MARK: DOCUMENT
┏━━━━━━━━━━━━━━━━━━┓
┃ --- Document --- ┃
┗━━━━━━━━━━━━━━━━━━┛
*/

#show raw: set text(
  font: "Maple Mono NF"
)

#include "chapters/01_reglang.typ"
#include "chapters/02_context-free-lang.typ"
#include "chapters/03_churchturing.typ"
#include "chapters/04_decidability.typ"
