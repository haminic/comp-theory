#import "../preamble.typ": *

#let EQ = math.italic("EQ")
#let Accept = [*accept*]
#let Reject = [*reject*]
#let Tm(tm, input) = [*Turing machine* #tm = On input $ang(#input)$:]

= Decidability

== Decidable Languages

The following are some decidability results involving regular languages.

#thm-box-with-proof[
  $A_"DFA" = { ang(B, w) | #[$B$ is a DFA that accepts input $w$] }$ is a decidable language.
][
  We construct a TM $M$ that decides $A_"DFA"$ as follows. We keep track of the current state and follow $w$ symbol by symbol, following $B$'s transition function. If we run out of symbols and is in an accepting state, we accept, else, we reject. We will use this notation in the notes when it's easier to show the pseudocode:

  #pseudocode-figure[
    + #Tm[$M$][$B colon #Type[DFA], w colon #Type[Str]$]
      + simulate $B$ on input $w$
      + #Ifi[simulation ends in $B.F$] #Accept
      + #Elsei #Reject
  ]
]

As a corollary, this means that $A_"NFA"$ and $A_"REX"$ (defined similarly) are both decidable as well. (Simply add an intermediate step of converting the NDA or the regular expression into a DFA via the procedure in chapter 1.)

#thm-box-with-proof[
  $E_"DFA" = { ang(A) | #[$A$ is a DFA and $L(A) = emptyset$] }$ is a decidable language.
][
  By performing BFS from the start state and marking which state we have already covered, if it reaches an accept state of $A$, reject; else, accept. (Note that there are finitely many states, so it always halts. This is crucial to the proof because if it never halts then the machine is not a decider.)
]

#thm-box-with-proof[
  $EQ_"DFA" = { ang(A, B) | #[$A$ and $B$ are DFAs and $L(A) = L(B)$] }$ is a decidable language.
][
  First, construct the DFA $C$ that recognizes the symmetric difference of $L(A)$ and $L(B)$. (Symmetric differences consist of unions, intersections, and complements---all are constructable. Thus, we can always construct such DFA.) Then we can invoke $E_"DFA"$ with input $ang(C)$. If it accepts, we accept; else, we reject.
]

Next, we look at context-free languages.

#thm-box-with-proof[
  $A_"CFG" = { ang(G, w) | #[$G$ is a CFG that accepts input $w$] }$ is a decidable language.
][
  Since the Chomsky normal form has this cool property that any derivation of $w$ has $2|w| - 1$ steps, which makes our derivation _bounded_ (again, important because we require the machine to halt), we first convert our $G$ to that form. Then, perform any tree traversal to depth $2|w| - 1$. If any of the derivations generate $w$, accept.
]

#thm-box-with-proof[
  $E_"CFG" = { ang(G) | #[$G$ is a CFG and $L(G) = emptyset$] }$ is a decidable language.
][
  Since $|V| + |Sigma|$ is finite, we can iterate over and over, marking variables we know for sure aren't empty:

  #pseudocode-figure[
    + #Tm[$R$][$G colon #Type[CFG]$]
      + mark all terminal symbols in $G$
      + #Loopuntil[no new variables get marked]
        + #For[$A$ in $G.V$ if $A$ is not marked]
          + mark $A$ if for each $A$ rule there exists a marked\ symbol on the right
      + #Ifi[the start variable is not marked] #Accept
      + #Elsei #Reject
  ]
]

#thm-box-with-proof[
  Every context-free language is decidable.
][
  For a given CFG $G$, simply run $A_"CFG"$ with a locked argument $G$.
]

Thus, after all the pain and suffering, we have derived a hierarchy of languages:
#align(center)[
  regular #sym.arrow context-free #sym.arrow decidable #sym.arrow turing-recognizable
]

== Undecidability

To prove the undecidability of languages, one useful method is to use a diagonalization argument. It is essentially what we use to prove that $|RR| < |NN|$. We show its applications here:

#thm-box-with-proof[
  Some languages are not turing-recognizable.
][
  We are going to show this by proving that the set of all turing machines over $Sigma$ is countable, whereas the set of all languages is uncountable.

  First, note that a turing machine $M$ has a string encoding $ang(M)$, and the set of all strings $Sigma^*$ is countable. Since ${ ang(M) | #[$M$ is a turing machine over $Sigma$] } subset.eq Sigma^*$, then the set of all turing machines must also be countable.

  Next, assume the set of all languages is countable. We first show that there is a bijection from the set of all languages $cal(L)$ and the set of all infinite binary sequences $cal(B)$. Do this by noticing that $Sigma^*$ has an ordering, say $Sigma^* = { s_1, s_2, ... }$, and we can map a language $L in cal(L)$ with a binary sequence $l_i$ indicating that string $s_i in L$. Thus, the cardinality of $cal(L)$ is equal to that of $cal(B)$. Therefore, $cal(L)$ is uncountable. Done.
]

#thm-box-with-proof[
  $A_"TM" = { ang(M, w) | #[$M$ is a TM that accepts input $w$] }$ is an undecidable language.
][
  Let's say such a decider $H$ exists. Then, we can construct a decider $S$ that takes in a string $ang(M)$ it outputs the opposite of $H ang(M, ang(M))$. This is our diagonalization argument. Let's consider the table with pairs of input for $H$ and the result of passing it to $H$:

  #figure(
      table(
        columns: 6,
        stroke: none,
        table.hline(),
        [], [$ang(M_1)$], [$ang(M_2)$], [$ang(M_3)$], [...], [$ang(D)$],
        table.hline(),
        [$M_1$], [acc], [rej], [acc], [...], [rej],
        [$M_2$], [rej], [rej], [acc], [...], [acc],
        [$M_3$], [acc], [acc], [rej], [...], [rej],
        [$dots.v$], [$dots.v$], [$dots.v$], [$dots.v$], [$dots.down$], [$dots.v$],
        [$D$], [rej], [acc], [acc], [...], [???],
        table.hline(),
      ),
    )

    We can see that cell $ang(D, ang(M_i))$ is always the opposite of $ang(M_i, ang(M_i))$, leading to a contradiction at the diagonal of $D$ itself, since we assumed $D$ exists.
]

Lastly, we find an example for non-turing-recognizable languages. (Since we proved they exist earlier.) In general, we prove that if a language is turing-recognizable and undecidable, then its complement is not. (We call a language *co-turing-recognizable* if its complement is turing-recognizable.)

#thm-box-with-proof[
  A language is decidable iff it is turing-recognizable and co-turing-recognizable.
][
  ($==>$) This is trivial.

  ($<==$) Call the language $L$. Let $M_1$ and $M_2$ be the recognizer for $L$ and $L^'$, respectively. We construct a decider $M$ as follows.

  #pseudocode-figure[
    + #Tm[$M$][$w$]
      + run both $M_1$ and $M_2$ in parallel
        + #Ifi[$M_1$ accepts] #Accept
        + #Elseifi[$M_2$ accepts] #Reject
  ]
]
