# Entry, do and exit

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### P31 `do` versus substate entry

- **Classification** `Left open`
- **Theme** Entry, do and exit
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.11.1

**Can a child start while its parent's `do` action is still running?**

#### Specification

> "do [1]: a middle Performance that starts before the others." — KerML §9.2.11.1, p. 372

#### Example

```sysml
state def M {
    attribute x : Integer := 0;
    attribute y : Integer := 0;
    entry; then a;
    state a { do assign x := 1; entry; then a1;
              state a1 { entry assign y := x; } }
}
```

The child copies 1 into `y` after the parent writes `x`.

#### SysMLC decision

KerML requires the parent's `entry` to finish before `do` starts, and `do` to start before any child enters. It leaves open whether `do` must also finish before child entry.

SysMLC finishes the parent's finite `do` before entering any initial child. In a sequential hierarchy, child guards and actions can read enclosing attributes, and actions can update them. For access across parallel regions, see [P01](parallel-regions.md#p01-region-entry-order).

#### Rationale

Waiting for the finite body to finish makes its results available when the child starts.

---

### P32 Interrupting a finite `do`

- **Classification** `Ambiguous`
- **Theme** Entry, do and exit
- **SysMLC treatment** Execution rule
- **Source** SysML §7.18.3

**Can a transition interrupt a finite `do` between statements?**

#### Specification

> "If the source state has a do action that is still being performed, that is interrupted." — SysML §7.18.3, p. 153

#### Example

```sysml
item def Stop;
state def M {
    attribute x : Integer := 0;
    attribute y : Integer := 0;
    entry; then a;
    state a { do action { assign x := 1; then assign y := 1; } }
    state b;
    transition first a accept Stop then b;
}
```

A `Stop` cannot leave `a` with only `x` updated.

#### SysMLC decision

SysML says that a `do` still running when its state is left is interrupted. The question is whether a transition can be dispatched between two statements of a finite inline body. SysMLC finishes the admitted finite body before dispatching an outgoing transition.

The decision says nothing about suspending an ongoing activity or about the retention of a particular signal. See [P17](transition-selection.md#p17-values-seen-by-a-guard) for guards and [P21](event-dispatch.md#p21-settling-before-the-next-event) for pending events.

#### Rationale

A dispatch boundary after the body avoids exposing partial results to an outgoing transition.

## Fixed requirements

### F01 Phase occurrences

- **Classification** `Fixed`
- **Theme** Entry, do and exit
- **Sources** KerML §9.2.11.1 · SysML §7.18.2

Each state activation performs one entry, one `do` and one exit, including phases with no explicit action body.

#### Specification

> "entry [1]" — KerML §9.2.11.1, p. 372

> "do [1]" — KerML §9.2.11.1, p. 372

> "exit [1]" — KerML §9.2.11.1, p. 372

> "If the keyword is immediately followed by a semicolon ;, then they are empty actions." — SysML §7.18.2, p. 150

#### Example

An activation of `idle` still has an entry phase when its declaration contains no entry statements.

---

### F02 Entry before middle work

- **Classification** `Fixed`
- **Theme** Entry, do and exit
- **Sources** KerML §9.2.11.1 · SysML §9.2.11.2.1

Entry finishes before any middle performance starts, including `do`, nested substates and other modeled state subactions.

#### Specification

> "entry [1]: happens before all Performances of middle." — KerML §9.2.11.1, p. 372

#### Example

If a parent initializes a counter on entry, that assignment finishes before its child enters.

---

### F03 Start of do

- **Classification** `Fixed`
- **Theme** Entry, do and exit
- **Source** KerML §9.2.11.1

The state's `do` performance starts before its other middle performances start.

#### Specification

> "do [1]: a middle Performance that starts before the others." — KerML §9.2.11.1, p. 372

#### Example

A parent's `do` starts before a child enters. [P31](#p31-do-versus-substate-entry) decides whether it must also finish first.

---

### F04 Middle work before exit

- **Classification** `Fixed`
- **Theme** Entry, do and exit
- **Sources** KerML §9.2.11.1, 9.2.10.2.3 · SysML §8.4.14.3, 9.2.11.2.1

All middle work must finish before the state starts its exit, including a composite transition declared there and any effect it encloses.

#### Specification

> "middle [1..\*]: happen before the exit Performance" — KerML §9.2.11.1, p. 372

#### Example

A transition declared inside `c` must finish its effect before `c` exits. See [P23](hierarchy-completion.md#p23-exit-order-across-levels) for a transition declared outside `c` and [D3](deviations.md#d3-interrupting-active-substates) for parent interruption.

---

### F05 Interruption of do

- **Classification** `Fixed`
- **Theme** Entry, do and exit
- **Source** SysML §7.18.3

Taking a transition interrupts any ongoing `do` performance of the source before the source exit runs.

#### Specification

> "If the source state has a do action that is still being performed, that is interrupted." — SysML §7.18.3, p. 153

#### Example

If a departure interrupts a running activity, the activity cannot continue through source cleanup. [P32](#p32-interrupting-a-finite-do) deals with dispatch during a finite body.

---

### F06 Source exit before effect

- **Classification** `Fixed`
- **Theme** Entry, do and exit
- **Source** SysML §7.18.3

The source state finishes its exit before an effect of the selected transition runs.

#### Specification

> "Then, if the source state has an exit action, that is performed. Once that completes, if the transition usage has an effect action, that is performed." — SysML §7.18.3, p. 153

#### Example

If exit closes a valve and the effect records its position, the recording follows the close.

---

### F07 Effect before target

- **Classification** `Fixed`
- **Theme** Entry, do and exit
- **Source** KerML §9.2.10.1

Each effect of a selected transition finishes before the target performance begins.

#### Specification

> "The effect Performances must happen after the guards and before the laterOccurrence of transitionLink." — KerML §9.2.10.1, p. 370

#### Example

If an effect sets a flag, target entry starts after the write finishes.
