#import "../preamble.typ": *

= Context-Free Languages

== Context-Free Grammars

#def-box[
  A *context-free grammar* (CFG) is a 4-tuple $(V, Sigma, R, S)$, where
  - $V$ is a finite set of _variables_,
  - $Sigma$ is a finite set of _terminals_, which are disjoint from $V$,
  - $R$ is a finite set of _rules_, each being a variable mapped to a string of variables and terminals,
  - $S in V$ is the start variable.
]

Basically, a grammar $G$ will consist of rules (called _productions_) that determines how a given string of terminals and variables get transformed --- we say that a string $u$ _derives_ $v$ if there exists a sequence of productions $u => dots.c => v$.

The language of the grammar is, then, defined as $L(G) = { w in Sigma^* | S => dots.c => w }$, and is called a *context-free language* (CFL).

Some grammars may create what's called *ambiguities*. This is when a string in $L(G)$ can have different productions, and compilers will take issue with that. This below is its formal definition:

#def-box[
  A string $w$ is derived *ambiguously* in CFG $G$ if it has different leftmost derivations. Grammar $G$ is *ambiguous* if it generates some strings ambiguously.
]

Since there are obviously so many different ways to define a grammar, we present a _canonical form_ called the *Chomsky normal form*. It is the form where every rule is of the form $A -> B C$ or $A -> a$ (with $S -> epsilon$ as an exception). It is always possible to expand any CFG into this form as follows:

+ Create a new start state, $S_0$, that produces the old start state.

+ Reduce all the $epsilon$ productions: Simply "duplicate" all the rules with that variable to have it be emptiable. For example, if we have $R -> a A b A c$ and $A -> epsilon$, we duplicate the first rule with combinations of $A$ being empty: $R -> a A b A c | a b A c | a A b c | a b c$. If we have $R -> A$, simply turn it into $R -> epsilon$ and unless we previously fixed $R$ before, we redo this step until we get an $epsilon$-free grammar.

+ Reduce all the unit ($A -> B$) productions: Duplicate all the $B ->$ productions to $A$ as well.

+ Now we can go and fix everything else by replacing the rule $A -> u_1 u_2 dots.c u_k$ with $A -> u_1 A_1$, $A_1 = u_2 A_2$, $A_2 = u_3 A_3$, etc. Then, replace any terminal $u_i$ with $U_i -> u_i$, and we are done.

== Pushdown Automata

#def-box[
  A *pushdown automaton* (PDA) is an automaton with an additional feature: a *stack*. Formally, it is a 6-tuple $(Q Sigma, Gamma, delta, q_0, F)$, where
  - ...
  - $Gamma$ is the _stack alphabet_,
  - $delta colon Q times Sigma_epsilon times Gamma_epsilon -> cal(P) (Q times Sigma_epsilon)$ is the transition function,
  - ...
]

A pushdown automaton starts out with an empty stack, and this automata computes by it's $delta$. If $delta(q_1, a, s_1) = (q_2, s_2)$, it means that if at state $q_1$, the next character is $a$, and top of stack is $s_1$, then the next state is $q_2$ and the top of stack will change from $s_1 -> s_2$. Thus, a pop is represented by $a -> epsilon$ and a push is represented by $epsilon -> a$.

Unlike FAs, this kind of automata do not have an equivalency in their determinism. A nondeterministic pushdown automaton can recognize more languages than a deterministic one, and apparently, the nondeterministic variant (the one in the definition) is equivalent to CFGs:

#thm-box-with-proof[
  A language is context-free iff a PDA recognizes it.
][
  (#sym.arrow.double.long) We can construct a PDA that recognizes a CFG's language by pushing symbols on the stack, and expanding as we go. This is done nondeterministically. First, initialize the stack with $S#raw("\u{0024}")$ (left side is top of stack), then it goes to a state $q_"loop"$. At the state $q_"loop"$, there will be "substitution branches." For example, if $S -> #`a`A#`b`B$, then we have a branching arrow $epsilon, S -> #`a`A#`b`B$ going from $q_"loop"$ to itself. Then, once we see $#raw("\u{0024}")$ again, go to $q_"accept"$. (Note: Stack operation of pushing multiple characters is allowed, because we can emulate that by creating intermediate states $q_"loop" stretch(->)^(S, epsilon -> s_1) m_1 stretch(->)^(epsilon, epsilon -> s_2) m_2 stretch(->)^(epsilon, epsilon -> s_3) m_3 -> dots.c -> q_"loop"$.)

  (#sym.arrow.double.long.l)
]
