# Hierarchy and completion

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### P23 Exit order across levels

- **Classification** `Ambiguous` exit set, open effect placement
- **Theme** Hierarchy and completion
- **SysMLC treatment** Execution rule
- **Source** SysML §7.18.3

**When a transition leaves a nested state, which exits precede its effect?**

#### Specification

> "Then, if the source state has an exit action, that is performed. Once that completes, if the transition usage has an effect action, that is performed. Once that completes, if the target state has an entry action, that is performed." — SysML §7.18.3, p. 153

#### Example

```sysml
item def Go;
state def M {
    attribute x : Integer := 0;
    entry; then c;
    state c { exit assign x := 1; entry; then a; state a; }
    state t;
    transition first c.a accept Go do assign x := 2 then t;
}
```

On `Go`, the effect writes 2 before the exit of `c` writes 1. The value on entry to `t` is 1.

#### SysMLC decision

The source must finish before the effect, and the effect must precede target entry. The latitude concerns where to place the effect relative to additional exits. Identifying which enclosing states to leave can itself be ambiguous.

SysMLC exits the source subtree, children first, runs the effect, finishes the other required exits, then enters the target. In this example, `M` owns the transition. If `c` owned it, the effect would have to precede the exit of `c` even without this ordering choice.

Moving between siblings of an active sequential parent retains that parent. Targeting the parent itself starts a fresh activation. See [P24](#p24-direct-entry-into-a-nested-state) and [P02](parallel-regions.md#p02-region-exit-order).

#### Rationale

The source exit and target entry bound the effect. Placing it immediately after source cleanup fixes its order relative to enclosing exits.

---

### P24 Direct entry into a nested state

- **Classification** `Ambiguous`
- **Theme** Hierarchy and completion
- **SysMLC treatment** Admission check
- **Source** SysML §7.18.2, 7.18.3

**Can a transition enter a composite directly at a different child?**

#### Specification

> "The initial state usage to be performed is indicated by a succession (see 7.13.5 ) from the entry action to that state usage, representing that this is the state that is entered on completion of the entry action." — SysML §7.18.2, p. 150

#### Example

```sysml
state def M {
    entry; then a;
    state a;
    state q { entry; then c; state c; state d; }
    transition first a then q.d;
}
```

The transition to `q.d` bypasses the initial child `q.c`, so admission fails.

#### SysMLC decision

A nested target can conflict with the initial route of a composite that must start afresh. SysMLC checks each definitely fresh sequential ancestor on the target path. If the target bypasses its unconditional initial child, the compiler rejects the transition.

A move from `q.c` to `q.d` retains `q` and does not run its initial route again. Rosetta also rejects explicit deep entry from outside when the target is the initial child.

#### Rationale

Starting both routes could activate two mutually exclusive children.

---

### P25 Parent interruption

- **Classification** `Ambiguous`
- **Theme** Hierarchy and completion
- **SysMLC treatment** Execution rule
- **Sources** KerML §9.2.11.1 · SysML §7.18.3

**Can a parent transition interrupt a child waiting for input?**

#### Specification

> "StateTransitionPerformances require their guards to happen after the nonDoMiddle Step of the transitionLinkSource (all the middle Performances except for do) and before the exit Step (compare to NonStateTransitionPerformances in 9.2.10.1 )." — KerML §9.2.11.1, p. 373

> "If the source state has a do action that is still being performed, that is interrupted." — SysML §7.18.3, p. 153

#### Example

```sysml
item def Stop;
state def M {
    entry; then p;
    state p { entry; then a; state a; }
    state q;
    transition first p accept Stop then q;
}
```

With `a` active, `Stop` can interrupt `p` and enter `q`.

#### SysMLC decision

SysML's composite exit description suggests interruption. KerML orders the parent guard after the work of its substates. SysMLC adopts [D3](deviations.md#d3-interrupting-active-substates) to allow interruption under the profile. P25 concerns how to reconcile those two texts. D3 identifies the specific KerML ordering requirement that the profile relaxes.

After selection, exit active descendants innermost first, exit unfinished regions in declaration order, exit the source parent, run the effect and enter the target. Skip regions that already finalized. A parent guard that loses or evaluates to false causes no cleanup. See [P13](transition-selection.md#p13-parent-versus-child) for priority.

#### Rationale

Waiting for a child with no normal completion would prevent the parent from handling a stop request.

---

### P26 Composite without an initial substate

- **Classification** `Ambiguous`
- **Theme** Hierarchy and completion
- **SysMLC treatment** Admission check
- **Source** SysML §8.4.14.2, 9.2.11.2.1

**What if a sequential composite has no identifiable initial child?**

#### Specification

> "perform only one substate at a time" — SysML §8.4.14.2, p. 471

#### Example

```sysml
state def M {
    entry; then p;
    state p { state a; state b; }
}
```

The compiler cannot choose between `a` and `b` on entry to `p`.

#### SysMLC decision

The requirement to execute one child at a time does not identify which child starts when the model gives no resolvable initial route. The current profile rejects an exclusive composite whose initial substate cannot be resolved.

Give the composite an explicit initial succession such as `entry; then idle;`. Do not rely on the first child listed in the source.

#### Rationale

Choosing the first declaration would silently supply an initial route that the model omitted.

---

### P27 Terminal leaf without a transition

- **Classification** `Ambiguous`
- **Theme** Hierarchy and completion
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.9.2.1, 9.2.11.1

**Does a leaf finish just because it has no outgoing transition?**

#### Specification

> "StatePerformances are DecisionPerformances" — KerML §9.2.11.1, p. 372

#### Example

```sysml
state def M {
    attribute x : Integer := 0;
    entry; then a;
    state a { do assign x := 1; }
}
```

After assigning 1, `a` stays active.

#### SysMLC decision

Omitting transition declarations leaves the treatment of the leaf after its finite work unclear. SysMLC keeps the leaf active after its finite `do`. Its enclosing state can still interrupt it under [D3](deviations.md#d3-interrupting-active-substates).

A leaf called `fault` with no outgoing transition therefore does not complete its parent. Reaching `done` would complete the relevant scope. Explicitly fixing the successor set to empty is a separate case covered by [D9](deviations.md#d9-entering-a-state-with-an-explicitly-empty-successor-set).

#### Rationale

Omitting an outgoing transition does not express an explicit request to finish the enclosing scope.

## Fixed requirements

### F09 Exclusive substates

- **Classification** `Fixed`
- **Theme** Hierarchy and completion
- **Source** SysML §7.18.2, 8.4.14.2

By default the performances of sibling substates are exclusive in time.

#### Specification

> "By default, these substate usages are considered to be exclusive, that is, their performances do not overlap in time." — SysML §7.18.2, p. 150

#### Example

In a sequential parent, `loading` and `loaded` cannot be active together. [F10](parallel-regions.md#f10-parallel-substates) covers a parallel parent.

---

### F11 Final substate

- **Classification** `Fixed`
- **Theme** Hierarchy and completion
- **Source** SysML §7.18.3, 9.2.10.2.4

Taking a transition to `done` makes its source final for that containing performance without requiring immediate termination.

#### Specification

> "In particular, a transition to done indicates that the source state is the final state of the containing state performance, though the containing state does not necessarily terminate immediately." — SysML §7.18.3, p. 154

#### Example

One region reaching `done` can leave a sibling running. See [P04](parallel-regions.md#p04-finished-region-exits-early) for the timing of the finished region's exit.

---

### F12 Transition to termination

- **Classification** `Fixed`
- **Theme** Hierarchy and completion
- **Source** SysML §7.18.3, 8.4.13.8

A transition to a terminate action ends the designated occurrence during termination, which ends the containing state if it is the target.

#### Specification

> "The semantics of destroy then require that the lifetime of the terminateOccurrence end during the performance of destroy and, hence, during the performance of the TerminateAction." — SysML §8.4.13.8, p. 466

#### Example

A terminate action that targets the containing state ends that activation. Without an explicit target, the featuring instance is the default, generally the immediately containing action.

---

### F13 Conditional initial entry

- **Classification** `Fixed`
- **Theme** Hierarchy and completion
- **Source** SysML §7.18.2, 7.18.3, 8.4.13.3

A conditional succession from entry can enter its target child only if its guard holds after entry completes.

#### Specification

> "Conditional successions (see 7.17.5 ) may be used when the initial state to be entered depends on some condition." — SysML §7.18.2, p. 150

> "As specified for a NonStateTransitionPerformance, the guard of a DecisionTransitionAction is evaluated after the completion of the Performance of the transitionLinkSource, which is the source of the nested transitionLink Succession." — SysML §8.4.13.3, p. 456

#### Example

If entry sets `ready` to true, a conditional initial route guarded by `ready` tests the updated value.

---

### F71 Nested performance enclosure

- **Classification** `Fixed`
- **Theme** Hierarchy and completion
- **Sources** SysML §8.4.14.4 · KerML §9.2.6.2.14

An exhibited state inside a chart state or action occurs within that owner’s performance.

#### Specification

> "As a referential StateUsage, an ExhibitStateUsage that is an ownedFeature of an ActionDefinition or ActionUsage (including a StateDefinition or StateUsage) is required by the KerML checkStepEnclosedPerformanceSpecialization constraint (see [KerML, 8.4.4.7.2]) to specialize Performances::Performance::enclosedPerformance (see [KerML, 9.2.6])." — SysML §8.4.14.4, p. 475

> "enclosedPerformances : Performance [0..\*] {subsets timeEnclosedOccurrences}" — KerML §9.2.6.2.14, p. 351

#### Example

An action that exhibits a state bounds that state’s execution. The exhibited performance cannot continue after the action ends.

---

### F72 Else on initial alternatives

- **Classification** `Fixed`
- **Theme** Hierarchy and completion
- **Source** SysML §7.17.5, 7.18.2

An `else` initial succession selects its child when all guards in its immediately preceding group are false.

#### Specification

> "the keyword else may be used in place of a guard expression to indicate a succession to be taken if the guards evaluate to false on all of an immediately preceding set of conditional successions." — SysML §7.17.5, pp. 135–136

#### Example

If both initial guards fail, the following `else` branch selects the fallback child.

---

### P47 A state with nothing left to do

- **Classification** `Fixed`
- **Theme** Hierarchy and completion
- **Source** KerML §9.2.11.1, 9.2.9.2.1

Each state performance needs one outgoing succession link, so fixing the possible successors to empty rules out that performance.

#### Specification

> "StatePerformances are DecisionPerformances" — KerML §9.2.11.1, p. 372

> "For each instance of DecisionPerformance, the outgoingHBLink is an instance of exactly one of the Successions" — KerML §9.2.9.2.1, p. 366

#### Example

An explicitly empty successor set cannot supply the required link. See [D9](deviations.md#d9-entering-a-state-with-an-explicitly-empty-successor-set) for the departure and [P27](#p27-terminal-leaf-without-a-transition) for omitted declarations.

---

### P57 Initial child on first entry

- **Classification** `Fixed`
- **Theme** Hierarchy and completion
- **Sources** SysML §7.18.2, 7.18.3 · KerML §8.4.4.6.3

Every fresh entry to a composite must enter the child designated by its unconditional initial succession on completion of the entry action.

#### Specification

> "The initial state usage to be performed is indicated by a succession (see 7.13.5 ) from the entry action to that state usage, representing that this is the state that is entered on completion of the entry action." — SysML §7.18.2, p. 150

#### Example

With `entry; then idle;`, a new activation starts in `idle` even if the previous one ended in `busy`.
