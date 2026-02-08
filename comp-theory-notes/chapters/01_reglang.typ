#import "../preamble.typ": *

= Regular Languages

== Finite Automata

#def-box[
  A *deterministic finite automaton* (DFA) is a 5-tuple $(Q, Sigma, delta, q_0, F)$, where

  - $Q$ is a finite set of _states_,
  - $Sigma$ is a finite set called the _alphabet_,
  - $delta colon Q times Sigma -> Q$ is the _transition function_,
  - $q_0 in Q$ is the _start state_, and
  - $F subset.eq Q$ is the set of _accept states_.

  Moreover, a language is *regular* if some finite automaton $R$ _recognizes_ it. The language recognized by $R$ can be notated as $L(R)$.
]

The term *recognize* here, means that, starting from $q_0$, then the iterative process of applying $delta$ to the pair $("current state", "next string char")$ will land you on a state in $F$.

We define 3 operations on languages as follows:

- *Union*: $A union B = { x bar x in A "or" x in B }$.
- *Concatenation*: $A compose B = A B = { x y bar x in A "and" x in B }$.
- *Star*: $A^* = { x_1 x_2 dots.c x_k | k >= 0 "and" x_i in A }$

We will now show that these operations are closed over all regular languages. But first, we require auxiliary objects called *nondeterministic finite automata*.

== Nondeterminism

#def-box[
  A *nondeterministic finite automaton* (NFA) is a 5-tuple $(Q, Sigma, delta, q_0, F)$, where

  - ...
  - $delta colon Q times Sigma_epsilon -> cal(P) (Q)$ is the transition function,
  - ...

  where $Sigma_epsilon = Sigma union epsilon$, which is kind of an auto-propagation symbol.
]

Basically, unlike a DFA, a NFA allows you to "split" into multiple states. Instead of starting from a single state $q_0$, we start with a set ${q_0}$, then iteratively apply $delta$ to each of the states in the current set of states then union them. A string is recognized if that computation process lands you with a set of states containing some state in $F$.

Funny thing about DFAs and NFAs is that they are _equivalent_. That is, there exists a way to map one object to the other. The proof for the backward direction is trivial, so let's look at the forward direction:

#thm-box-with-proof[
  Every NFA has an equivalent DFA.
][
  Simply construct a DFA with $Q_"DFA" = cal(P) (Q_"NFA")$, the rest follows intuitively.
]

Now, with the notion of NFA, proving the closure of union, concatenation, and start will be simple:

#thm-box-with-proof[
  Union, concatenation, and star operations are closed over all regular languages. Consequently, we call these operations *regular*.
][
  *Union* is simple: given automata $A$ and $B$, simply construct a new automaton with start state $q_s$, and define $delta(q_s, epsilon) = { q_(0, A), q_(0, B) }$.

  *Concatenation* can be done by "connecting" $A$ and $B$ together. That is, we define the new transition function with $delta(q, epsilon) = { q_(0, B) }$ for all $q in F_A$.

  *Star* can be proven in a similar way to concatenation, but instead of connecting $A$ to $B$, we connect $A$ to itself.
]

== Regular Expressions

#def-box[
  We say $R$ is a *regular expression* (over an alphabet $Sigma$) if $R$ is

  - $a$ for some $a in Sigma$,
  - $epsilon$,
  - $emptyset$,
  - $R_1 union R_2$, where $R_1$, $R_2$ are regular expressions,
  - $R_1 compose R_2$, where $R_1$, $R_2$ are regular expressions, or
  - $R^*$, where $R$ is a regular expression.

  We think of each regular expression as a sort of set describing a language $L(R)$, where $a$ represents the set ${ a }$, $epsilon$ represents ${ epsilon }$ which is an empty string set --- we "omit" the braces for single-element "sets" for clarity.
]

Surprisingly (or not surprisingly so, as seen from how we define regular expressions to be closed under the regular operations), regular languages can all be described by a regular expression:

#thm-box[
  A language is regular iff a regular expression describes it.
]

The proof is trivial in the backward direction. The forward direction will benefit from the notion of a *generalized nondeterministic finite automaton*, defined as follows:

#def-box[
  A *generalized nondeterministic finite automaton* (GNFA) is a 5-tuple $(Q, Sigma, delta, q_"start", q_"accept")$, where

  - ...
  - $delta colon ( Q \\ { q_"accept" } ) times ( Q \\ { q_"start" } ) -> cal(R) $, where $cal(R)$ is the set of all regular expressions over $Sigma$,
  - $q_"start"$ is the start state, and
  - $q_"accept"$ is _the_ accept state.

  Note that unlike other FAs, $delta$ here actually represents whats "written" on the arrow between two states.
]

A GNFA recognizes a string $w$ if $w = w_1 w_2 dots.c w_k$ and there exists a sequence of states, $(g_0, g_1, ..., g_k)$ with $g_0 = g_"start"$ and $g_k = g_"accept"$, and $w_i in L(delta (g_(i - 1), g_i))$ for every $i$.

Note that we can easily convert any DFA to a GNFA by collapsing accepting states via $epsilon$ arrows to a new $g_"accept"$, and defining the nonexistent arrows to be labeled with $emptyset$.

We may now prove the forward direction of the theorem:

#proof(color: thm-color)[
  Let $R_0$ be the GNFA that recognizes said language, and let it have $n$ states. We're going to create a recursive procedure that returns the regular language described by that $R_0$ as follows:

  #pseudocode-figure[
    + #Procedure[Get-Reg-Exp][$R colon #Type[GNFA]$]
      + #If[$|R.Q| <= 2$]
        + #Return[$R.delta (q_"start", q_"accept")$]
      + let $q_"rip" in R.Q \\ { q_"start", q_"accept" }$
      + #Comment[we construct a new RNFA, $R_"rip"$ without $q_"rip"$]
      + let $delta$ be defined as:
        + $delta (q_i, q_j) = ( R.delta(q_i, q_j) ) union ( R.delta(q_i, q_"rip") compose R.delta(q_"rip", q_"rip")^* compose R.delta(q_"rip", q_j) )$, \
          for any $q_i, q_j != q_"rip"$ (that still follows the GNFA restrictions)
      + let $R_"rip"$ be the RNFA defined by $( R.Q \\ { q_"rip" }, R.Sigma, delta, R.q_"start", R.q_"accept" )$
      + #Return[$#Call[Get-Reg_Exp] (R_"rip")$]
  ]

  This procedure correctly returns the regular expression described by $R$ (proof is trivial via induction) and it always returns. Thus, any regular language have a corresponding regular expression.
]

== Nonregular Languages

#thm-box-with-proof[
  (Pumping lemma) If $A$ is a regular language, then there is a number $p$ (the pumping length) where if $s in A$ and $|s| >= p$, then we can rewrite $s = x y z$ with the properties:

  - for each $i >= 0$, $x y^i z in A$,
  - $|y| > 0$, and
  - $|x y| <= p$.
][
  Let $R$ be a finite automaton that recognizes the language. Choose $p$ as the number of states in $R$. Let $s$ be a string with $|s| >= p$. If we look at the number of states "traversed" by $s$ over the first $p$ letters, we can see that it goes through exactly $p + 1$ states. By the pigeonhole principle, there exists a state $q$ that's been traversed over twice. Taking $x$ to be the substring before the first $q$, $y$ to be the substring from $q -> q$, and $z$ to be the rest of the string, we clearly see that this partition satisfies the three properties.
]

The main use for this theorem is to prove that a language is nonregular by way of contradiction. That is, by showing there isn't a $p$ where those three properties hold.
