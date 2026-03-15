#import "../preamble.typ": *

#let blank = $␣$

= The Church-Turing Thesis

== Turing Machines

The final machine up top the real-world computing hierarchy is the *turing machine*. It is the most _robust_ and generalizable machine that is still realizable:

#def-box[
  A *turing machine* (TM) is a 7-tuple $(Q, Sigma, Gamma, delta, q_0, q_"accept", q_"reject")$, where
  - ...
  - $Sigma$ is the alphabet not containing the _blank symbol_ $blank$.
  - $Gamma$ is the _tape alphabet_, with $blank in Gamma$ and $Sigma subset.eq Gamma$,
  - $delta : Q times Gamma -> Q times Gamma times { L, R }$ is the transition function,
  - ...
]

A TM is, like a PDA, a state machine with extra fluff. Here, instead of a restricted access to a stack tape, we allow _infinite memory_ with _unrestricted access_ on the tape via the tape head. The tape initially starts with the input string $w in Sigma^*$, followed by an infinite number of $blank$'s, and the tape head starts at the first address of the tape.

Upon computation, the function $delta$ decides from the current state and the symbol head points to, the next state, the symbol to write to the head, and the direction the head goes to next.

Since obviously, the current state of all the happenings is described by the triple $("current state", "tape contents", "head location")$, we will call such triple a *configuration* of the TM, and we say a configuration $C_1$ *yields* $C_2$ if the turing machine can legally go from $C_1$ to $C_2$ in a single step.

Lastly, unlike other machines, TMs accepting and rejecting states _immediately_ do so. (So actually, we may restrict the domain of $delta$ to be $Q \\ { q_"accept", q_"reject" } times Gamma$.) That, along with the fact that a given input can trigger a sequence of computation indefinitely, means there are actually _three_ possible outcomes for a given input string:
+ the machine never halts,
+ the machine halts and accepts,
+ the machine halts and rejects.
Therefore, we define two notions of "description" of a language by a TM: *recognizing* and *deciding*. A TM $M$ recognizes a language $L$ if all strings in $L$ get accepted by $M$, and it decides $L$ if in addition, it also rejects all string not in $L$. The class of languages that can be recognized and decided by a TM are called *turing-recognizable* and *turing-decidable*, respectively.

== Variants of Turing Machines

As said before, turing machines are quite robust, meaning that almost any additional feature we give to the definition of the turing machine still give you the same computing capability. For instance, a simple modification is to add an $S$ (stay) option in the choice of tape head direction. We can show that this has the same computing power as the turing machine because we can easily simulate it. In fact, even for other models that seem much different than a TM, if it has unrestricted access to (countably) unlimited memory, are all equivalent (or worse) than a TM.

=== Multitape Turing Machines

A *multitape turing machine* is a turing machine with multiple tapes. Essentially, we modify $delta$ to $delta colon Q times Gamma^k -> Q times Gamma^k times { L, R, S }^k$ for a multitape turing machine with $k$ tapes, and we initialize the input string only on the first tape (rest are left blank).

#thm-box-with-proof[
  Multitape turing machines and (single-tape) turing machines are equivalent in computing capability.
][
  Essentially, we prove that we can simulate a multitape TM with a regular TM (the other direction is obvious). We do this by first, defining a separator symbol, say $#`#`$, that acts as a "divider" between tapes, and then for every symbol $a$ in $Sigma union { blank }$, we define a marked variant, say $dot(a)$.

  Then, to simulate a multitape TM, we first transform our input string from $#`w`$ to look like $#`#`dot(w_1) w_2 dots w_n#`#`dot(blank)#`#`dot(blank)#`#` ... #`#`$. (This can easily be done.) Then, to make a move, we go back to the leftmost $#`#`$ and scan through the entire string to determine the symbols under our markers (which simulate the multiple heads), then we make a second pass to update the string accordingly.

  If at any point we move a marker off to the next $#`#`$, we insert a blank into that tape and mark the blank symbol.
]

=== Nondeterministic Turing Machines

A *nondeterministic turing machine* follows the same sort of rule as you'd expect---we modify $delta$ to be $delta colon Q times Gamma -> cal(P) (Q times Gamma times { L, R })$. (Note that here, unlike NPDA or NFA, we can't properly define an $epsilon$-transition.) Also, if a single branch accepts the input string, it is considered to be accepted by the whole NTM. On the other hand, if all branches rejects, then it is rejected by the NTM.

#thm-box-with-proof[
  Nondeterministic turing machines and (deterministic) turing machines are equivalent in computing capability
][
  The big idea is to use a multitape TM (which we've proven is equivalent to a TM). We do this by having 3 tapes: the original input, the copy, and the branch we're in. The third tape is where we store the moves we _want_ to do.

  To see how the third tape is stored and updated, let $b$ be the maximum number of elements in the result of applying $delta$. Let's consider the tree of configurations of our NTM. Each node may only have at most $b$ children, so we can label our choice by the set of symbols $Sigma_c = { #`1`, #`2`, dots, #`b` } $. Then, a string ordered sequence of $Sigma_c$ will be a sort of BFS through all the nondeterministic branches.

  We now start our simulation: For each branch exploration, we copy the string from tape 1 to 2. Then, by passing through the entire string in tape 3, perform the computation on tape 2 step by step. If we hit a reject state during computation or if we had not hit an accept state, we modify tape 3 to be the next string in the sequence and repeat. To add support for rejecting strings, when we are going through all _branch string_ of a given length $k$, we keep track of whether or not we've encountered any branches that hasn't been rejected. Then once tape 3 hits a term with length $k + 1$, if the flag says all branches were rejected, reject the string.
]

=== Enumerators

An *enumerator* is not a standard variant of a turing machine, per se. It is a modified turing machine with an attached printer. The turing machine can use that printer as an output device to print strings. We say a string is *enumerated* by an enumerator if after some time, the enumerator prints it.

#thm-box-with-proof[
  A language is turing-recognizable iff some enumerator enumerates it
][
  Say the turing machine is $M$ and the enumerator is $E$. To simulate $E$ on $M$, we simply have $M$ run $E$, and for every print, compare the input to the printed result. To simulate $M$ on $E$, we do the following:

  #pseudocode-figure[
    + #For[$i = 1, 2, 3, ...$]
      + run $M$ for $i$ steps on each input $s_1$, $s_2$, ..., $s_i$
      + if any computations accept, print out the corresponding string
  ]
]

== Church-Turing Thesis

Hilbert's tenth problem is actually now proven to be impossible to solve with any algorithm. For mathematicians to have finally proven that, requires a precise definition of "algorithm." This definition came in papers of Church and Turing, where Church used $lambda$-calculus, whereas Turing used his turing machines. Both definitions turned out to be equivalent and the definition is now known as the *Church-Turing thesis*.

Thus, from now, we may now use high-level, "algorithmic" descriptions to describe turing machines. Since formally, TMs work with strings, if we want to compute on an object that is not a string, we must convert it to a string first. We may notate the string encoding of an object $O$ by $ang(O)$, and the string representation of a set of objects $O_1, O_2, ..., O_k$ by $ang(O_1, O_2, ..., O_k)$.
