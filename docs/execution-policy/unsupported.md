# Unsupported constructs

[Execution policy index](README.md)

These 27 cases sit outside the supported profile. They do not add to the
journal's 36 statechart decisions. Some constructs fail at build time.
Others produce executable code that omits part of the modeled behavior.
A successful run alone cannot establish support.

Each entry gives a selected clause from the [March 2026 specifications](README.md#execution-rules),
the competing readings or model variants, and a SysML fragment. The three
**specification notes** describe fixed cases. They carry no additional policy choice.
For composition examples, assume that a part-addressed event
can reach its exhibited machine, with ports matched by name where applicable.

References to the archive mean the released [Systems Library](https://www.omg.org/spec/SysML/20250201/Systems-Library.kpar)
and [Kernel Semantic Library](https://www.omg.org/spec/KerML/20250201/Semantic-Library.kpar).
Where their declarations differ from the specification text, the examples
distinguish the two readings.

## Historical audit

The observations below come from the 5 December 2026 audit of Core `824e577`,
Quake `4255568`, Rosetta `0ff85db`, Statix `c85a249` and reactor-uc `344d5b2`.
“All five” means Quake, Rosetta Python, Rosetta C, Rosetta reactor-uc and Statix.
The audit compared each construct with a control model. The results apply
to the tested inputs and revisions. The playground uses different pins and
does not include Statix.

## Contents

- **State-specific** · [U01 Links from conditional successions](#u01-links-from-conditional-successions) · [U04 Interruption of an ongoing action](#u04-interruption-of-an-ongoing-action) · [U05 Payload and waiting window of a standalone accept](#u05-payload-and-waiting-window-of-a-standalone-accept) · [U23 Reconsidering a deferrable transfer](#u23-reconsidering-a-deferrable-transfer) · [U24 Model-defined transfer ordering](#u24-model-defined-transfer-ordering) · [U25 Earlier arrivals with trigger timing disabled](#u25-earlier-arrivals-with-trigger-timing-disabled) · [U27 Two waiting accepts for one transfer](#u27-two-waiting-accepts-for-one-transfer)
- **Action flows** · [U06 Which decision successor is selected](#u06-which-decision-successor-is-selected) · [U07 Which incoming branch supplies a merge](#u07-which-incoming-branch-supplies-a-merge) · [U08 Pairing of repeated occurrences at fork and join](#u08-pairing-of-repeated-occurrences-at-fork-and-join) · [U26 Interleaving after a single fork](#u26-interleaving-after-a-single-fork)
- **Loops and data** · [U09 Iteration order of an unordered source](#u09-iteration-order-of-an-unordered-source) · [U10 Loop sequence captured before the body mutates it](#u10-loop-sequence-captured-before-the-body-mutates-it) · [U11 The comma sequence expression](#u11-the-comma-sequence-expression) · [U12 Result of an explicit sequence exclusion test](#u12-result-of-an-explicit-sequence-exclusion-test) · [U13 Equally specific library operator specializations](#u13-equally-specific-library-operator-specializations) · [U14 Indexing a non-array collection](#u14-indexing-a-non-array-collection) · [U15 When a streaming input is read](#u15-when-a-streaming-input-is-read) · [U16 Who performs a referential check](#u16-who-performs-a-referential-check)
- **Composition** · [U17 Which flow occurrences carry available values](#u17-which-flow-occurrences-carry-available-values) · [U18 Which snapshot supplies a variable connector participant](#u18-which-snapshot-supplies-a-variable-connector-participant) · [U20 Dynamic cross-end bounds](#u20-dynamic-cross-end-bounds) · [U21 How long a detached part remains a receiver](#u21-how-long-a-detached-part-remains-a-receiver) · [U22 Explicitly infinite lower bound of a multiplicity](#u22-explicitly-infinite-lower-bound-of-a-multiplicity)
- **Specification notes** · [U02 Classification of a guarded entry succession](#u02-classification-of-a-guarded-entry-succession) · [U03 Default successor in an action body](#u03-default-successor-in-an-action-body) · [U19 Ownership of a nested port](#u19-ownership-of-a-nested-port)

## State-specific

### U01 Links from conditional successions

- **Classification** `Ambiguous`
- **Construct** guarded successions from an ordinary action or state entry

#### Specification

> "The transition usage performs the evaluation of the guard expression and, if true, asserts the existence of the succession." — SysML §7.17.5, p. 135

> "If the guard evaluates to true, then the transitionLink may have a value, meaning that there must be a Performance of the targetFeature of the Succession temporally following the Performance of the sourceFeature." — SysML §8.4.13.3, p. 456

#### Situation

Two true guards follow the same ordinary action. The notation
asserts each succession. The semantics permits a link for each. The same issue
arises after state entry. A false guard rules out its own link.

#### Alternatives

On the no-trigger reading of
[P14](transition-selection.md#p14-transitions-without-a-trigger), require every
true link or permit any subset consistent with the model. Choosing exactly one
is an additional policy within the permissive reading. Requiring a trigger for
each link precludes either link. In an exclusive state, two linked target
performances would also have to occur at separate times.

#### Example

With both guards true, inspect the links from `begin`. The first
reading requires links to both `a` and `b`. The second also admits only one or
neither. An absent link leaves the target's other possible performances
unconstrained.

```sysml
action def A {
    attribute x : Boolean; attribute y : Boolean;
    action begin;
    if x then a;
    if y then b;
    action a; action b;
}
```

#### Audit observation

All five reject the guarded successions from the same action, even when both guards are true.

---

### U04 Interruption of an ongoing action

- **Classification** `Ambiguous`
- **Construct** blocking or ongoing do actions and explicit termination

#### Specification

> "If the source state has a do action that is still being performed, that is interrupted." — SysML §7.18.3, p. 153

#### Situation

A transition fires while a do action waits for a transfer or
has a write in progress. Interruption is required. The quoted rules give
completion conditions for those steps but no checkpoint for interrupting them.
[P32](entry-do-exit.md#p32-interrupting-a-finite-do) covers a finite linear
do action. Explicit termination also bounds when the terminated occurrence
must end.

#### Alternatives

Cancellation can skip the unfinished step and its
successors. A step-boundary interpretation can let an in-progress write
finish. Requiring every started accept to have a complete library performance
excludes a trace in which that accept ends without a transfer. Delaying the
firing until Go arrives is a separate scheduling choice. A completed send
already has a transfer, which can still be in flight.

#### Example

Using [D1](deviations.md#d1-assignment-to-an-enclosing-attribute) for the writes to `x`, if Stop fires with `x = 1` while
the accept waits and Go never comes, cancellation permits entry to `M.t` with
1. Requiring a completed accept excludes that trace. In a second run Go has
been accepted and Stop fires during the write of 2. Immediate cancellation can
leave 1 in `M.t`. Completing that write first gives 2.

```sysml
item def Go; item def Stop;
state def M {
    attribute x : Integer;
    entry; then s;
    state s { do action { assign x := 1; then accept Go; then assign x := 2; } }
    transition first s accept Stop then t;
    state t;
}
```

#### Audit observation

All five reject the blocking accept between two assignments. The machine cannot reach a point where Stop could interrupt the wait.

---

### U05 Payload and waiting window of a standalone accept

- **Classification** `Ambiguous`
- **Construct** standalone accept with an explicit receiver and payload

#### Specification

> "it waits for the acceptance of a conforming MessageTransfer, and then completes if and when such a MessageTransfer is eventually accepted. If so, then the transferred values of the acceptedMessage are placed on the payload output parameter." — SysML §8.4.13.6, p. 462

#### Situation

A standalone accept completes on acceptance and supplies the
payload. Its parameter membership defaults to in, while the semantic expansion
uses inout. The timing rule for the nested transition raises a second question
about when a transfer can be accepted. The archive places the nested source at
start.

#### Alternatives

The inout expansion permits a prebound matching value. An
input value remains readable. Enforcing the membership direction against the
inherited inout parameter can instead give a validation inconsistency. The
whole-wait reading permits an arrival during the wait. Applying the default
timing test in that expansion to the nested start snapshot confines arrival to
that snapshot. Separately, the kernel table allows zero accepted transfers for
direct AcceptPerformance, while its archive requires one.

#### Example

Let 7 arrive at `p` strictly after the start snapshot of
`a.aState` during the outer wait. With no other transfer, a whole-wait accept
can send 7 to `log`. The start-only reading cannot complete this accept on
that transfer. Enforcing the input-only redefinition can instead give a
direction error before either trace.

```sysml
part def P {
    port p;
    part log;
    state waiting {
        do action { action a accept n : Integer via p; then send a.n to log; }
    }
}
```

#### Audit observation

All five reject the standalone accept in the active do action. The assignment that reads its payload needs no send or receiver part.

---

### U23 Reconsidering a deferrable transfer

- **Classification** `Ambiguous`
- **Construct** subsetting the deferrable transfers of a state

#### Specification

> "deferrable : MessageTransfer [0..\*] {subsets acceptable}" — KerML §9.2.11.2.1, p. 374

#### Situation

A state identifies a transfer by subsetting deferrable. It
remains acceptable. The document gives an ordering and a cross-state dispatch
restriction but no procedure for making an unchosen deferrable transfer
eligible later.

#### Alternatives

An unchosen transfer can be reconsidered if a later
receiver, timing and dispatch context admit it. Marking it alone establishes
no replay requirement. With one fixed comparator, the archive still requires
the local winner to rank ahead of each distinct candidate. Marking an earlier
candidate cannot by itself let a later one win.

#### Example

Two transfers arrive at `p`, one carrying A and a later one
carrying B. Let `M.s.held` denote the second transfer. With both acceptable
and the first accepted, the machine reaches `M.t`. If the second remains
eligible there, it can lead to `M.u` without another send. If later
eligibility requires a fresh arrival, no such link exists. Both flags on the
second path allow an earlier arrival (U25).

```sysml
item def A; item def B;
state def M {
    port p;
    entry; then s;
    state s { ref held : Transfers::Transfer[1] subsets deferrable; }
    transition first s accept A via p then t;
    transition first s accept B via p then u;
    state t { attribute redefines isTriggerDuring = false; }
    transition first t accept B via p then u {
        attribute redefines isTriggerDuring = false;
    }
    state u;
}
```

#### Audit observation

All five omit held. With A and B offered together, Quake takes both and Rosetta takes only A. Statix takes A then B on separate posts.

---

### U24 Model-defined transfer ordering

- **Classification** `Ambiguous`
- **Construct** redefining incomingTransferSort in a state

#### Specification

> "incomingTransferSort : IncomingTransferSort [0..\*]" — KerML §9.2.4.2.13, p. 326

#### Situation

A model can supply a comparison predicate. The document
describes pairwise selection but gives the comparator feature multiplicity
[0..*]. With zero values or several disagreeing values it gives no rule for
obtaining one Boolean comparison.

#### Alternatives

A single effective comparator can give earlier-first or
later-first behavior according to its body. With disagreeing comparators,
selecting one needs a selection rule. Requiring agreement leaves a
disagreement unresolved. A tool could diagnose the configuration. An omitted
redefinition has the documented default.

#### Example

Let the transfer carrying A end strictly before the one carrying
B. Assume both are acceptable in `M.s`. Give one sort value reverse = false
and the other reverse = true. Using the former selects the link to `M.a`.
Using the latter selects the link to `M.b`. Requiring agreement yields no
common winner. With the redefinition omitted, the default favors A.

```sysml
private import SequenceFunctions::includes;
item def A; item def B;
state def M {
    entry; then s;
    state s {
        constraint sort[2] : Occurrences::IncomingTransferSort
            redefines incomingTransferSort {
            in t1 : Transfers::Transfer; in t2 : Transfers::Transfer;
            return b : Boolean;
            attribute reverse : Boolean;
            if reverse ? includes(t2.endShot.successors, t1.endShot)
            else includes(t1.endShot.successors, t2.endShot)
        }
    }
    transition first s accept A then a;
    transition first s accept B then b;
    state a; state b;
}
```

#### Audit observation

All five omit the sort. With B and A due together, Quake takes B and Rosetta takes A. Statix follows the first serial post.

---

### U25 Earlier arrivals with trigger timing disabled

- **Classification** `Ambiguous`
- **Construct** state and transition redefinitions of isTriggerDuring

#### Specification

> "The accepted Transfer must end (arrive) during a StatePerformance when its isTriggerDuring is true." — KerML §9.2.11.1, p. 372

#### Situation

The state and its transition have separate tests for arrival
time. A false source flag permits either value on the transition. Disabling
both removes the two during-source tests. The transition still fires during
its source. The timing provisions supply no retention rule for an earlier
transfer.

#### Alternatives

With a true transition flag an older arrival fails the
timing test, even when the source flag is false. With both false an earlier,
still eligible transfer can trigger during the source. It may instead be
unavailable or excluded by dispatch.

#### Example

Let one Ping arrive at `p` before `M.s` begins. With the two
false settings, a retained eligible Ping can produce a link to `M.t`. Changing
the transition flag to true precludes that link from this Ping. Without
retention, the two false settings alone produce no delivery.

```sysml
item def Ping;
state def M {
    port p;
    entry; then s;
    state s { attribute redefines isTriggerDuring = false; }
    transition first s accept Ping via p then t {
        attribute redefines isTriggerDuring = false;
    }
    state t;
}
```

#### Audit observation

Quake and Rosetta retain the state flag as data and take only a fresh Ping. Statix rejects the state-scoped flag. All five omit the transition flag when tested alone.

---

### U27 Two waiting accepts for one transfer

- **Classification** `Left open` (consumer), `Ambiguous` (scope)
- **Construct** concurrent standalone accepts sharing a receiver

#### Specification

> "isDispatch being true prevents the same Transfer from being accepted more than once by StatePerformances composed under dispatchScope" — KerML §9.2.11.1, p. 373

#### Situation

Two distinct accepts are waiting at one port. Assume the
whole-wait reading of U05. With common effective dispatch there is freedom
over which waiter accepts the single transfer. The scope question concerns
which states are included. The prose covers composed states, while the archive
searches immediately nested states and recurses on those. An ordinary action
can hide a nested state from that search. See [P06](parallel-regions.md#p06-one-event-several-regions) for competing transitions in regions.

#### Alternatives

If both states fall under the same enabled constraint, at
most one accept completes from the transfer. Either eligible waiter can win.
If the enumeration misses a waiter, that constraint alone fails to exclude two
completions. Other acceptance constraints still apply.

#### Example

Let one transfer carrying 7 arrive at `p`. Observe which success
continuation sends. A win by `a` gives 1. A win by `b` gives 2. Observing both
from this one transfer would violate a common effective single-dispatch
constraint.

```sysml
part def P {
    port p;
    state waiting {
        do action {
            action a accept x : Integer via p; then send 1 to this;
            action b accept y : Integer via p; then send 2 to this;
        }
    }
}
```

#### Audit observation

All five reject the two independent accept sequences because the do body requires one linear sequence.

## Action flows

### U06 Which decision successor is selected

- **Classification** `Left open`
- **Construct** decisions with overlapping guards or no eligible link

#### Specification

> "The semantics of a DecisionNode do not determine which of the outgoing Successions will have a value for any specific performance of the DecisionNode." — SysML §8.4.13.4, p. 460

#### Situation

Several outgoing guards can hold in one decision performance.
The required single outgoing link can be chosen only from the eligible links.

#### Alternatives

Any one eligible link can supply the outgoing link. An empty
eligible set admits no complete decision performance.

#### Example

Assume the no-trigger reading of U01. At `x = 0`, the destination
of the selected link can be `L` or `R`.

```sysml
action def D {
    attribute x : Integer;
    first start;
    then decide;
        if x >= 0 then L;
        if x <= 0 then R;
    action L; action R;
}
```

#### Audit observation

All five reject the conditional action successions before choosing between the two true guards.

---

### U07 Which incoming branch supplies a merge

- **Classification** `Left open`
- **Construct** merge nodes with several completed branches

#### Specification

> "MergePerformances are Performances used by ("merge") Steps to ensure that each MergePerformance (value) of the Step is the laterOccurrence of exactly one HappensBefore link of the Successions coming into the step." — KerML §9.2.9.1, p. 366

#### Situation

One incoming link supplies each merge. The multiplicities
constrain the links from each source occurrence without ranking distinct
completed branches.

#### Alternatives

The first merge in time can use the link from either ready
branch. Each source completion required to lead to a merge still needs its own
qualifying link.

#### Example

Take distinct completed performances of `L` and `R`. Inspect the
earlierOccurrence of the first `m.incomingHBLink`. It can identify `L` in one
execution and `R` in another.

```sysml
action def A {
    action L[1]; action R[1];
    first L then m;
    first R then m;
    merge m[2];
}
```

#### Audit observation

All five reject the merge multiplicity of two. With unit multiplicity they reject the merging successions.

---

### U08 Pairing of repeated occurrences at fork and join

- **Classification** `Left open`
- **Construct** forks and joins with repeated branch occurrences

#### Specification

> "for each performance of a ForkNode, every outgoing Succession must have a value, temporally ordering the ForkNode as happening before all the target Occurrences" — SysML §8.4.13.4, p. 457

#### Situation

Each join needs one occurrence on every incoming branch. Each
fork supplies one on every outgoing branch. Repeated performances admit
different pairings that satisfy those multiplicities and temporal precedence.

#### Alternatives

Match the first completion on each branch to the same join,
or cross the pairings when the join times permit it.

#### Example

Let L1 end at 1, R1 at 2, R2 at 5 and L2 at 6. These names
identify trace occurrences. Pairing L1 with R1 allows a join at 3. Pairing L1
with R2 and L2 with R1 excludes a join before 5.

```sysml
action def A {
    action L[2]; action R[2];
    join j[2];
    first L then j;
    first R then j;
}
```

#### Audit observation

All five reject the repeated branch multiplicity. With unit multiplicities they reject the two incoming successions to the join.

---

### U26 Interleaving after a single fork

- **Classification** `Left open`
- **Construct** a fork with sibling action successions

#### Specification

> "for each performance of a ForkNode, every outgoing Succession must have a value, temporally ordering the ForkNode as happening before all the target Occurrences (typically Actions) of the outcoming Successions." — SysML §8.4.13.4, p. 457

#### Situation

One fork precedes both branch actions. Neither outgoing edge
orders one branch against the other. [P05](parallel-regions.md#p05-interleaving-of-region-bodies) concerns state regions. [P30](actions-data.md#p30-statements-without-then) concerns
actions without explicit successions.

#### Alternatives

Subject to other temporal constraints, L can finish before
R, R can finish before L, or the two performances can overlap.

#### Example

Take one fork performance and one send on each branch. Observe
the send performances. The send of 1 can finish before the send of 2 starts,
the reverse can happen, or both can be in progress together.

```sysml
action def A {
    first start; then fork f;
    first f then l;
    first f then r;
    action l send 1 to this;
    action r send 2 to this;
}
```

#### Audit observation

All five reject the outgoing fork branches before either branch order can be observed.

## Loops and data

### U09 Iteration order of an unordered source

- **Classification** `Left open`
- **Construct** for loops over unordered values

#### Specification

> "The default is that the feature is unordered." — SysML §7.6.3, p. 73

#### Situation

An unordered source supplies two distinct values to the loop.
The document specifies an ordered, nonunique loop parameter and one visit per
position. The archive omits both modifiers, losing the ordering guarantee even
for distinct values.

#### Alternatives

The source values can supply the sequence in either order.
Once supplied, the sequence fixes the visit order. An ordered input (4, 4)
requires two visits. Collapsing those positions would change the specified
result.

#### Example

Let `xs` contain 4 and 7. The successive send actions can carry 4
then 7 or 7 then 4. Replacing the loop input `xs` with `(4, 4)` gives two
sends carrying 4. These observations assume the intended cardinality operation
in U12 and, for the replacement, concatenation in U11.

```sysml
action def Poll {
    in xs : Integer[2];
    for i in xs { send i to this; }
}
```

#### Audit observation

All five reject the for loop over the unordered pair before reading either member.

---

### U10 Loop sequence captured before the body mutates it

- **Classification** `Ambiguous`
- **Construct** a for loop that changes its sequence source

#### Specification

> "The behavior of the for loop action usage is to first evaluate the sequence expression, which should result in a sequence of values." — SysML §7.17.12, p. 144

#### Situation

The notation first evaluates the argument. Its result supplies
the loop parameter. The question concerns the evaluation of its FeatureValue
when the source changes. Repeated reads of seq can all read the same
evaluation result.

#### Alternatives

A captured result supplies every initial position. A live
valuation could shorten the loop only if the binding reevaluates or tracks its
source in this context.

#### Example

Assume ordered concatenation in U11 and the intended cardinality
in U12. Starting at (1, 2), capture gives two send performances with payloads
1 and 2. A live valuation sees only the singleton after the first write and
gives one send with payload 1.

```sysml
part p {
    attribute vals : Integer[*] ordered := (1, 2);
    action run {
        for i in vals { send i to this; then assign p.vals := 1; }
    }
}
```

#### Audit observation

All five reject the for loop before its body can replace the ordered source with a singleton.

---

### U11 The comma sequence expression

- **Classification** `Ambiguous`
- **Construct** nested comma expressions

#### Specification

> "The default behavior for this Function is given by the specialization SequenceFunctions::',', which concatenates the sequence of values resulting from evaluating its two arguments. With this behavior, a sequence expression concatenates, in order, the results of evaluating all the listed expressions." — KerML §7.4.9.3, p. 86, informative

#### Situation

The informative account describes flat concatenation in operand
order. The normative signature gives ordered, nonunique parameters and a
result without a body. The archive marks the base function abstract. Its union
helper uses comma, including in state-scope enumeration.

#### Alternatives

An implementation of the described concatenation supplies
all operand positions in order. With only the signature one must establish a
realization and its result constraints. Where an abstract invocation has no
applicable realization there need be no executable evaluation.

#### Example

Inspect the positions of `v`. Concatenation gives 1, 2, 3. The
signature alone establishes no such observation. If a realization is required
and missing, there is no completed evaluation to inspect.

```sysml
attribute v : Integer[0..*] ordered nonunique = ((1, 2), 3);
```

#### Audit observation

All five reject the comma operator when a live assignment evaluates the nested sequence.

---

### U12 Result of an explicit sequence exclusion test

- **Classification** `Ambiguous`
- **Construct** explicit excludes calls and the shared emptiness helper

#### Specification

> "function excludes{ in seq1: Anything[0..\*] nonunique; in seq2: Anything[0..\*] nonunique; return : Boolean[1]; }" — KerML §9.4.14.2, p. 418

> "function isEmpty{ in seq: Anything[0..\*] nonunique; return : Boolean[1]; }" — KerML §9.4.14.2, p. 418

#### Situation

The printed excludes signature requires one Boolean but
supplies no result equation. The archive calls excludes again on each member
of its second input. For a singleton that recursive call has identical
arguments.

#### Alternatives

A disjointness test yields true for distinct singleton
values. The recursive equation alone permits either Boolean for that case.
Strict recursion makes no progress and can fail to return. Separately, the
archived isEmpty passes a sequence to singleton equality. This affects size,
state dispatch with several acceptable transfers, and sequencing of exclusive
substates.

#### Example

These are independent probes. For the first, disjointness gives
`g = true`. The equation also admits false. In the second, cardinality-based
emptiness gives `e = false` for exactly two values. The archived equality
cannot take that argument.

```sysml
attribute g : Boolean = SequenceFunctions::excludes(1, 3);
```

```sysml
attribute values : Integer[2];
attribute e : Boolean = SequenceFunctions::isEmpty(values);
```

#### Audit observation

All five reject the explicit calls to excludes and isEmpty when a live assignment evaluates them.

---

### U13 Equally specific library operator specializations

- **Classification** `Ambiguous`
- **Construct** incomparable specializations of a BaseFunctions operator

#### Specification

> "Functions in the library models BaseFunctions and ScalarFunctions are extensively specialized in other library models to constrain their parameter types" — KerML §8.4.4.9.6, p. 295

#### Situation

Two incomparable specializations of a BaseFunctions operator
accept the same dynamic argument types. Neither is uniquely most specialized.
The example invokes the bracket function by its qualified name.

#### Alternatives

Selecting either specialization gives its own result.
Applying both bodies would make a singleton result with incompatible bindings
inconsistent. Matching the two signatures does not require that. Reporting
ambiguity is a tool response. The dispatch rule supplies no declaration-order
tie-breaker.

#### Example

Let both arguments be W values with no more specific applicable
specialization. Inspect the single value of `answer`. Selecting PickU gives
true. Selecting PickV gives false. An ambiguity diagnostic gives neither
evaluation.

```sysml
attribute def U; attribute def V; attribute def W :> U, V;
calc def PickU :> BaseFunctions::'[' {
    in a : U; in b : U; return : Boolean[1] = true;
}
calc def PickV :> BaseFunctions::'[' {
    in a : V; in b : V; return : Boolean[1] = false;
}
part p { attribute a : W; attribute b : W; }
attribute answer : Base::Anything[1] = BaseFunctions::'['(p.a, p.b);
```

#### Audit observation

All five reject the explicit bracket function call in the guard before selecting a specialization.

---

### U14 Indexing a non-array collection

- **Classification** `Ambiguous`
- **Construct** indexing an OrderedCollection other than Array

#### Specification

> "the behavior of the '#' operator is specialized for the OrderedCollection (see 9.3.3.2.7 ) and Array (see 9.3.3.2.1 ) data types from the Collections library model. In this case, the first operand must be a single value of one of these data types." — KerML §7.4.9.3, p. 86, informative

#### Situation

The informative account describes collection indexing. The
normative signature takes an OrderedCollection and permits zero or one result.
The result-specialization rule exempts only Array.

#### Alternatives

Intended indexing can select the element at the given
position. The printed restriction prevents returning that element when the
argument is a different object, the collection itself. The signature gives
neither an element-selection rule nor a mandatory result.

#### Example

Let `jobs` be one List object whose first element is 7. Returning
that element enables the send. The printed specialization rule excludes that
element result. Whether the evaluation can yield an empty result or the
surrounding action can complete is a separate question.

```sysml
item def Found;
part log;
action a {
    in jobs : Collections::List;
    if jobs#(1) == 7 { send new Found() to log; }
}
```

#### Audit observation

All five reject the index operator in a transition guard over the declared list.

---

### U15 When a streaming input is read

- **Classification** `Left open`
- **Construct** concurrent actions with directly bound parameters

#### Specification

> "Such a binding indicates that the values of the target input parameter will always be the same as the values of the source output parameter. If the two actions are performed concurrently, then this equivalence will be maintained over time throughout their performances." — SysML §7.17.1, p. 118, informative

#### Situation

A producer's output and a consumer's input are bound while
their actions overlap. A feature reference binds its result. For a
FeatureReadEvaluation the observation is at evaluation end. The read can be
scheduled on either side of a change unless another constraint orders it.

#### Alternatives

A read before the change observes the old value. A later
read observes the new one. An implementation can copy values only while
preserving those observations. A bound intermediate output must be visible to
a concurrent observer wherever equality requires it. Reevaluation of a
feature-value expression is a separate question in U10.

#### Example

Let the producer's output change once from 1 to 2 during the
consumer. If both payload reads finish before the change, the sends carry 1
then 1. If they straddle it, they carry 1 then 2. A change before both gives 2
then 2.

```sysml
action def Stream {
    action producer { out n : Integer; }
    action consumer {
        in k : Integer;
        send k to this; then send k to this;
    }
    bind producer.n = consumer.k;
}
```

#### Audit observation

All five omit the binding from the generated machine. A live read of the bound input fails during execution in Quake and during generation on the other four targets.

---

### U16 Who performs a referential check

- **Classification** `Ambiguous`
- **Construct** a referential constraint bound to an owned check

#### Specification

> "A ConstraintUsage whose owningType is an ItemDefinition or ItemUsage must directly or indirectly specialize the ConstraintUsage Items::Item::checkedConstraints." — SysML §8.3.20.4, p. 382

#### Situation

The abstract-syntax check covers all constraint usages owned by
an item or part. The semantic description limits the same check to composite
usages. This matters when an actual check has a distinct owner.

#### Alternatives

On the composite-only reading a referential usage can
reference another object's check. Requiring all such usages to subset the
composite owned performances can force one check to have two owners.

#### Example

Assume distinct, coexisting `p` and `q`. The singleton `q.v` is
owned by `q`. On the first reading `p.c` can denote that very performance.
Under the all-owned reading this binding has no satisfying execution.

```sysml
constraint def Verify;
part q[1] { constraint v[1] : Verify; }
part p[1] { ref constraint c[1] : Verify = q.v; }
```

#### Audit observation

All five run both parts and emit identical code when one part references the other’s owned check. No check performance is observable.

## Composition

### U17 Which flow occurrences carry available values

- **Classification** `Left open`
- **Construct** streaming flows with multivalued part features

#### Specification

> "if the FlowUsage has ownedEndFeatures, then it must specialize the FlowUsage Flows::flows" — SysML §8.4.12.2, p. 450

#### Situation

The model can vary the number of flow occurrences and their
payloads within the declared multiplicities. With default push and move, each
selected payload's source link starts and ends at transfer start. Its target
input link starts at delivery.

#### Alternatives

Allowable histories include separate deliveries, a batch or
no occurrence. A copy requires a suitable move override. Endpoint equality
throughout would require an additional constraint. Ending one source link
leaves other values subject to their own multiplicities.

#### Example

Let 1 and 2 become available together, with an initially empty
target and no unrelated updates. A batch can deliver both together. Two
transfers ending at different times can leave first one value and then two.
With zero flow occurrences, the target stays empty. Moving both can leave the
source empty.

```sysml
part a { out attribute v : Integer[0..*]; }
part b { in attribute v : Integer[0..*]; }
flow f[0..*] from a.v to b.v;
```

#### Audit observation

All five run both parts and emit identical code with and without the flow. No transfer or delivery is generated.

---

### U18 Which snapshot supplies a variable connector participant

- **Classification** `Left open`
- **Construct** a whole-owner succession to a variable participant

#### Specification

> "However, which snapshot this is for each value of cfv is not determined in this specification, unless additional temporal constraints are explicitly included in the model." — KerML §8.4.4.6.1, p. 288

#### Situation

A whole-owner connector relates one nonvariable feature and one
variable feature. Each link has a snapshot from which its variable participant
is drawn. A constant restriction on a snapshot-featured usage would require
equal values across snapshots.

#### Alternatives

Different links may select different admissible snapshots.
Repeating navigation over one existing link returns the same participant.

#### Example

Let `v` denote b1 at one snapshot and b2 at another. Both
performances follow `fixed`. In one execution the link's laterOccurrence is
b1. In another it is b2. Reading that same link again gives its original
value.

```sysml
action def Work {
    action fixed[1];
    ref action v[1];
    succession link first fixed then v;
}
```

#### Audit observation

All five execute the two assignments in their fixed sequence. Making the second action referential leaves the generated files byte-identical.

---

### U20 Dynamic cross-end bounds

- **Classification** `Ambiguous`
- **Construct** qualified feature references as bounds on connection ends

#### Specification

> "The multiplicity of the owned cross feature of ei applies to each set of instances of the ConnectionDefinition that have the same (singleton) values for each of the N-1 associationEnds other than ei." — SysML §8.4.9.1, p. 445

#### Situation

A binary end bound can name Hub::capacity. Dotted navigation is
a different expression production. The cross-feature OCL excludes self, the
cross feature, from the end features. Both ends can remain, producing a
product featuring type. Independently, the multiplicity is attached by
OwningMembership. The validator tests owningType through FeatureMembership.
The semantic prose tests owningNamespace.

#### Alternatives

An opposite-end context can supply the hub's capacity. The
product context in the printed OCL, or implicit Anything under the validator,
would have to support the same reference. If it cannot be evaluated there,
that reading establishes no conforming instance. Neither rule provides a
second numeric capacity.

#### Example

Assume distinct hubs with capacities 1 and 3. In the opposite-end
context two links to distinct nodes can share the second hub, but cannot share
the first. A context in which Hub::capacity is inaccessible cannot supply
either bound.

```sysml
part def Hub { attribute capacity : Natural; }
part def Node;
connection def Link {
    end [0..Hub::capacity] part node : Node;
    end part hub : Hub;
}
```

#### Audit observation

All five run the hub and node. Replacing the literal end maximum with Hub::capacity leaves every generated file unchanged.

---

### U21 How long a detached part remains a receiver

- **Classification** `Left open`
- **Construct** replacement of a composite part with a waiting receiver

#### Specification

> "if a composite suboccurrence is removed from its containing occurrence before the end of the lifetime of the containing occurrence, then the former suboccurrence can continue to exist." — SysML §7.9.1, p. 82, informative

#### Situation

The former module leaves its owner before the owner ends.
Detachment sets no deadline for the former module's end. Delivery also
requires an eligible receiver and a waiting accept.

#### Alternatives

The module may end on detachment, between detachment and the
former owner's end, at that end or later. Subject to other lifetime
constraints it may continue without a finite end.

#### Example

Let the observer retain the original module at time 0, swap at 1
and end the bay at 9. At 6, offer the only Ping to that saved identity with an
eligible waiter if it is alive. An old module ending at 4 cannot accept
the ping. One alive at 6 can. The identity of the receiver distinguishes it
from the replacement.

```sysml
item def Ping;
part def Module {
    exhibit state listening { do accept Ping; }
}
part bay {
    part module : Module;
    action swap { assign bay.module := new Module(); }
}
part observer {
    ref part old : Module := bay.module;
    action probe { send new Ping() to old; }
}
```

#### Audit observation

All five omit the declared swap. When a state entry executes the replacement, Quake and Statix reject the constructor and Rosetta rejects the part reference. Receiver lifetime remains untested.

---

### U22 Explicitly infinite lower bound of a multiplicity

- **Classification** `Ambiguous`
- **Construct** two-bound multiplicities with an infinite lower value

#### Specification

> "If two bounds are given, and the value of the first bound is \*, then the meaning of the multiplicity range is not defined." — SysML §7.6.3, p. 73

#### Situation

SysML leaves a two-bound range undefined when its lower value
is *. KerML supplies an inclusive interval and orders each finite natural
below *. The single-bound [*] denotes [0..*].

#### Alternatives

The SysML wording leaves a tool's diagnostic or extension
unspecified. Under the interval construction, [*..5] is empty even for an
infinite-valued feature. [*..*] contains just * and admits no finite
cardinality.

#### Example

Consider separate instances of FiniteUpper and InfiniteUpper with
n equal to *. The interval reading permits no cardinality for the first action
and only infinite cardinality for the second. A tool rejecting undefined
ranges would diagnose both.

```sysml
action def FiniteUpper { attribute n : Natural; action task[n..5]; }
action def InfiniteUpper { attribute n : Natural; action task[n..*]; }
```

#### Audit observation

All five reject both infinite-lower variants at the requirement for unit action-sequence multiplicity.

## Specification notes

### U02 Classification of a guarded entry succession

- **Classification** `Specification note`
- **Construct** guarded successions from a named entry action

#### Specification

> "Note. An entry action can have outgoing transitions, but they will have the same semantics as conditional successions." — SysML §7.18.3, p. 152

#### Situation

The two named checks distinguish a state source from an
ordinary action source. The description of the same checks in the semantics
omits the source tests.

#### Alternatives

The applicability rule points to the source-sensitive
checks. An owner-only interpretation would additionally require a StateAction
source value. A declaration typed by Initialize alone supplies no
disjointness. A source value with a type disjoint from StateAction cannot
satisfy that extra requirement. The decision guard follows source completion.
The state-transition guard precedes source exit.

#### Example

Assume that the dynamic type of `init`'s source performance is
disjoint from StateAction, a true guard and the no-trigger reading of U01. The
decision transition can link `init` to `M.A`. Requiring the extra source type
would exclude that trace.

```sysml
action def Initialize;
state def M {
    attribute ready : Boolean;
    entry action init : Initialize;
    if ready then A;
    state A;
}
```

#### Audit observation

All five enter M.A through the unguarded named entry and reject the guarded entry with “No initial state for M”.

---

### U03 Default successor in an action body

- **Classification** `Specification note`
- **Construct** default successions following guards in an action body

#### Specification

> "the keyword else may be used in place of a guard expression to indicate a succession to be taken" — SysML §7.17.5, p. 135

#### Situation

The action notation specifies the default condition. Its
grammar builds a transition without an explicit guard member for that
condition. This leaves a question about representing the condition in abstract
syntax.

#### Alternatives

The default is eligible when all preceding guards in the set
are false. Treating it as unconditionally eligible would violate the notation.
State entry has its own production. Complementary guards there can be written
as `if p then a; if not p then b;`.

#### Example

Assume the no-trigger reading of U01. At `x = 1` the decision
selects the link to `a`. At `x = 0` it selects the default link to `b`.

```sysml
action def D {
    attribute x : Integer;
    first start;
    then decide;
        if x > 0 then a;
        else b;
    action a; action b;
}
```

#### Audit observation

All five reject the decision’s conditional succession. A separate default-only decision receives the same diagnostic.

---

### U19 Ownership of a nested port

- **Classification** `Specification note`
- **Construct** composite and referential nested port declarations

#### Specification

> "A PortUsage is a usage of a PortDefinition. A PortUsage itself as well as all its nestedUsages must be referential (non-composite)." — SysML §8.3.12.6, p. 327

#### Situation

The universal descriptive sentence conflicts with the explicit
exception, the validators and the worked example. The declaration
distinguishes composition from reference.

#### Alternatives

A composite contact belongs to its outer port. A referential
contact can be shared. Applying the broad sentence as a validation requirement
would reject the composite declaration. It would not convert it to a
reference. A composite subport is time-enclosed and can end earlier. A value
still present at owner end must end then.

#### Example

Take two distinct outer port occurrences holding a contact at the
same time. Two Plug occurrences must have distinct contacts. Two Socket
occurrences may share one. The declarations differ in a single modifier.

```sysml
port def Contact;
port def Plug { port contact : Contact; }
port def Socket { ref port contact : Contact; }
```

#### Audit observation

All five run both parts. Changing a nested contact from composite to referential leaves every generated file unchanged.
