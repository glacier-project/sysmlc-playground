# Transition selection

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### P12 Competing transitions

- **Classification** `Left open`
- **Theme** Transition selection
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.9.1, 9.2.10.1

**If two transitions from the same state can handle the same event, which one fires?**

#### Specification

> "Each transition step determines the values of exactly one Succession that is not constrained by any other transition step." — KerML §9.2.10.1, p. 370

#### Example

```sysml
item def Go;
state def M {
    entry; then a;
    state a; state b; state c;
    transition first a accept Go then b;
    transition first a accept Go then c;
}
```

One `Go` in `a` enters `b`. Swapping the two declarations makes the same input enter `c`.

#### SysMLC decision

SysMLC fires the first enabled transition in declaration order. A false guard lets the next candidate try. An enabled base-type accept can beat a later, more specific accept. See [P18](#p18-guards-of-non-firing-transitions) for when guard evaluation stops.

This applies at one active source for one event or automatic completion, within one `state def` including nested scopes. Specializing one user-defined `state def` with another is outside the profile. The compiler can accept such a model while silently omitting inherited transitions. See [P06](parallel-regions.md#p06-one-event-several-regions) for regions and [P13](#p13-parent-versus-child) for parent and child.

#### Rationale

Declaration order gives the modeler a visible way to resolve the tie. KerML requires a single choice without prescribing this ranking.

#### Try it with the Furuta pendulum

In the [original controller](../../examples/furuta-pendulum/model/nondeterministic/furuta_pendulum.sysml),
three transitions from `catching` accept the same `AngleReading`.

| Order | Guard | What the controller does |
| --- | --- | --- |
| 1 | `abs(r.d_phi) < 0.05` | Send `Balanced` and start stabilizing. |
| 2 | `abs(r.theta) > 0.2` | Resume swinging up. |
| 3 | None | Apply the catch torque and return to `catching`. |

The [reordered controller](../../examples/furuta-pendulum-reorder/model/furuta_pendulum.sysml)
moves the unguarded transition to the top. It now wins for every reading,
even when the first guard in the table is true.

Run these commands from the repository root. The second test is expected to fail.

```bash
./examples/furuta-pendulum/run-quake nondeterministic
./examples/furuta-pendulum-reorder/run-quake
```

| Transition order | What to look for |
| --- | --- |
| Unguarded last | The monitor receives `Balanced` at 2.52 s. The test passes. |
| Unguarded first | Quake reports `InvariantError`. Look for `Step@15.0` and the transition from `waiting` to `fail`. The script exits with status 1. |

Replace `run-quake` with `run-rosetta-python` in both commands to compare
the same two models. Look for `Controller.stabilizing` in the first run
and a failed `testPassed` assertion in the second.

---

### P13 Parent versus child

- **Classification** `Left open`
- **Theme** Transition selection
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.11.1

**What if both a child and its parent can handle a signal?**

#### Specification

> "isDispatch being true prevents the same Transfer from being accepted more than once" — KerML §9.2.11.1, p. 373

#### Example

```sysml
item def Go;
state def M {
    entry; then p;
    state p { entry; then a; state a; state a2;
              transition first a accept Go then a2; }
    state q;
    transition first p accept Go then q;
}
```

A single `Go` moves `a` to `a2`. The parent remains active.

#### SysMLC decision

The single-acceptance requirement leaves the winner open. Under [D3](deviations.md#d3-interrupting-active-substates), for an uncontested delivery in a settled scope, SysMLC tries the active child first. If it declines, its enclosing state gets a chance before a later sibling region. The common parallel ancestor comes last.

In the curing oven, `DoorOpen` lets `loading` move to `loaded`. The enclosing `interlock` cannot also take that occurrence to `fault`. If the child were ineligible, the parent could respond. For unsettled scopes see [P21](event-dispatch.md#p21-settling-before-the-next-event).

#### Rationale

Trying the child first lets it handle a local event while retaining the parent transition as a fallback.

---

### P17 Values seen by a guard

- **Classification** `Left open`
- **Theme** Transition selection
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.10.1, 9.2.11.1

**Which value does an outgoing guard read after a finite `do`?**

#### Specification

> "StateTransitionPerformances require their guards to happen after the nonDoMiddle Step of the transitionLinkSource (all the middle Performances except for do) and before the exit Step" — KerML §9.2.11.1, p. 373

#### Example

```sysml
item def Go;
state def M {
    attribute x : Integer := 0;
    entry; then a;
    state a { do assign x := 1; }
    state b;
    transition first a accept Go if x > 0 then b;
}
```

After the finite write, `Go` finds `x > 0` true and takes the machine to `b`.

#### SysMLC decision

When a guard could observe different stages of an update, SysMLC finishes the admitted finite `do` first.

This does not define a snapshot of all regional effects. Order conflicting accesses as in [P05](parallel-regions.md#p05-interleaving-of-region-bodies). [P21](event-dispatch.md#p21-settling-before-the-next-event) specifies the parent guard at dispatch for a retained parent-only signal. Other retained-event reads and unordered simultaneous arrivals have no general guarantee.

#### Rationale

Completing the finite body first prevents a guard from observing a partially updated local value.

---

### P14 Transitions without a trigger

- **Classification** `Ambiguous`
- **Theme** Transition selection
- **SysMLC treatment** Execution rule
- **Sources** SysML §7.18.3 · KerML §9.2.10.1

**May a transition fire without receiving a trigger?**

#### Specification

> "employ any method of identifying triggers, including requiring none at all" — KerML §9.2.10.1, p. 370

> "identify at least one Transfer trigger that targets triggerTarget" — KerML §9.2.10.1, p. 370

#### Example

```sysml
state def M {
    entry; then a;
    state a; state b;
    transition first a then b;
}
```

After entering `a`, the machine moves to `b` without an input.

#### SysMLC decision

SysML permits omitting the accepter. KerML's account of trigger transfers allows requiring none but also describes at least one, and the library's taken-link connector specifies `[1..*]` triggers.

SysMLC admits eventless and completion transitions with an empty semantic trigger set. This interpretation can differ from a literal reading of the library connector. In the [microwave](../../examples/microwave/model/microwave.sysml), `transition first heating then done;` needs no extra signal after both regions complete.

#### Rationale

Allowing an empty trigger set gives the source notation an executable interpretation without inventing a transfer.

---

### P15 Eventless selection and completion

- **Classification** `Ambiguous`
- **Theme** Transition selection
- **SysMLC treatment** Execution rule
- **Source** SysML §7.18.3

**When does SysMLC test an eventless guard?**

#### Specification

> "1. A transition usage can only be triggered during a performance of its source. 2. If a transition usage has a guard expression, it can only be triggered if the guard expression evaluates to true." — SysML §7.18.3, p. 153

#### Example

```sysml
state def M {
    attribute x : Integer := 0;
    entry; then a;
    state a { entry assign x := 1; }
    state b; state c;
    transition first a accept after 0 [s] then c;
    transition first a if x > 0 then b;
}
```

The entry assignment enables the move to `b`. It wins over the zero-delay timer to `c`.

#### SysMLC decision

- **Leaf entry.** Test eventless alternatives once after entry and finite `do`, before time or change events, including zero-delay timers.
- **Composite or parallel completion.** Test the alternatives once per completion, in declaration order. A later write alone does not retry failed guards. A fresh completion after re-entry offers them again.
- **Tied deadline.** If a child timer fires and its transition directly targets the watched composite's identifiable final state at the exact logical position of a parent timeout, finish that completion first. The first enabled completion alternative wins. If all decline, the timeout may fire.

This tie rule does not extend to an indirect path to `done`, a nonfinal target or a general race between child inputs and parent timeouts. A strictly earlier timeout can interrupt under [D3](deviations.md#d3-interrupting-active-substates).

#### Rationale

Explicit evaluation points resolve races with timers and make it clear when a failed guard gets another chance.

#### Try it with the thermostat

Run the [thermostat](../../examples/thermostat/model/thermostat.sysml) from the repository root.

```bash
./examples/thermostat/run-quake
./examples/thermostat/run-rosetta-python
```

Starting at 18, the temperature rises by 0.8 each second. At 5 s it reaches 22, above the 21.5 threshold. Look for re-entry into `heating` followed by `idle` at the same time. The self-transition supplies a fresh entry at which the guard can fire.

---

### P16 Eventless cycles

- **Classification** `Ambiguous`
- **Theme** Transition selection
- **SysMLC treatment** Scope condition
- **Sources** SysML §7.18.3 · KerML §9.2.12.2.6

**How should two runs of an endless automatic cycle be compared?**

#### Specification

> "If one Occurrence happens before another, then the TimeOf the end snapshot of the first Occurrence is no greater than the TimeOf the second Occurrence." — KerML §9.2.12.2.6, p. 378

#### Example

```sysml
state def M {
    entry; then a;
    state a; state b;
    transition first a then b;
    transition first b then a;
}
```

The machine repeats `a, b, a, b` without waiting for an input.

#### SysMLC decision

No shared runtime cutoff defines the meaning of an eventless cycle. Compare finite prefixes of equal length using the same observations. A runtime may stop at its own resource limit.

For example, compare the first ten entries of an immediate `a` to `b` to `a` loop. A step limit does not complete the machine or supply a final state.

#### Rationale

Elapsed time alone cannot bound the number of immediate transitions.

---

### P18 Guards of non-firing transitions

- **Classification** `Ambiguous`
- **Theme** Transition selection
- **SysMLC treatment** Execution rule
- **Sources** SysML §8.4.14.3 · KerML §9.2.10.2.3

**Must guards after a winning alternative also be evaluated?**

#### Specification

> "guard : Evaluation [0..\*] {subsets enclosedPerformances}" — KerML §9.2.10.2.3, p. 371

#### Example

```sysml
item def Go;
calc def f { in v : Integer; return : Boolean; }
state def M {
    entry; then a;
    state a; state b; state c;
    transition first a accept Go if f(1) then b;
    transition first a accept Go if f(2) then c;
}
```

Assume a pure implementation of `f(v)` that returns `v == 1`. On `Go`, only `f(1)` is needed to enter `b`.

#### SysMLC decision

The specifications constrain when a transition may fire but leave the evaluation of losing alternatives unclear. For ordered alternatives at one source and one decision, SysMLC stops evaluating guards at the first winner.

If the first guard succeeds, the second is skipped. If the first fails, the second may decide the outcome. Observing the selected target alone cannot tell you whether another guard was evaluated.

#### Rationale

Once the winner is known, later guards cannot change the chosen transition.

## Fixed requirements

### F14 Triggering during the source

- **Classification** `Fixed`
- **Theme** Transition selection
- **Source** SysML §7.18.3

A transition can be triggered only during the performance of its source.

#### Specification

> "A transition usage can only be triggered during a performance of its source." — SysML §7.18.3, p. 153

#### Example

A transition out of `closed` cannot fire while only `open` is active.

---

### F15 Fresh target performance

- **Classification** `Fixed`
- **Theme** Transition selection
- **Sources** SysML §7.18.3, 8.4.14.3 · KerML §9.2.10.1, 9.2.10.2.3

A taken transition links its source performance to a new performance of its target, whether the target is another state, the same state usage or an ordinary action.

#### Specification

> "If a transition usage is triggered, then it establishes a succession relationship between the source performance and a new performance of the target," — SysML §7.18.3, p. 153

#### Example

A self-transition from `running` to `running` starts a fresh activation, so entry runs again.

---

### F17 Guard truth

- **Classification** `Fixed`
- **Theme** Transition selection
- **Sources** KerML §9.2.10.1 · SysML §7.18.3

A guarded transition may be taken only if all its applicable guard evaluations return true.

#### Specification

> "all Evaluations identified by guard must have result value true." — KerML §9.2.10.1, p. 370

#### Example

If a transition requires `credit >= price`, it cannot fire when the credit is below the price.

---

### F18 Guard window

- **Classification** `Fixed`
- **Theme** Transition selection
- **Sources** KerML §9.2.11.1, 9.2.10.1 · SysML §7.18.3

A state transition evaluates its guard during the source, after the source's middle work other than `do` and before exit.

#### Specification

> "StateTransitionPerformances require their guards to happen after the nonDoMiddle Step of the transitionLinkSource (all the middle Performances except for do) and before the exit Step" — KerML §9.2.11.1, p. 373

#### Example

A guard cannot use a value that the source exit has yet to write. For the ordering of a parent guard relative to active children, see [D3](deviations.md#d3-interrupting-active-substates).

---

### F19 Trigger before guards

- **Classification** `Fixed`
- **Theme** Transition selection
- **Source** KerML §9.2.10.1

Each transfer actually identified as a trigger precedes every guard evaluation on the linked transition.

#### Specification

> "all Transfers identified by trigger must happen before all Evaluations identified by guard." — KerML §9.2.10.1, p. 370

#### Example

When a reading triggers a transition, the transfer arrives before the guard tests its value.

---

### F20 Accepter after guard

- **Classification** `Fixed`
- **Theme** Transition selection
- **Source** SysML §8.4.14.3

When the transition accepts a transfer, its semantic accepter runs after any successful guard and before source exit.

#### Specification

> "The guard of a StateTransitionAction is evaluated during the performance of its source StateAction, and, if the guard evaluates to true and the transition accepts a Transfer, then its accepter is also performed during the source StateAction, after which the exitAction of the StateAction is performed (if it has one)," — SysML §8.4.14.3, p. 474

#### Example

For a guarded transition accepting a reading, the successful guard precedes the accepter. The accepter finishes before cleanup starts.

---

### F21 Condition for effects

- **Classification** `Fixed`
- **Theme** Transition selection
- **Sources** SysML §7.18.3 · KerML §9.2.10.1

A transition performs its specified effect when triggered and can have effects only if the applicable trigger and guard conditions hold.

#### Specification

> "Finally, a transition usage can have an effect action, which is an action usage that is performed if the transition usage is triggered." — SysML §7.18.3, p. 152

> "The effect of a TransitionPerformance can have values (Performances) only if the above conditions hold." — KerML §9.2.10.1, p. 370

#### Example

A rejected purchase cannot execute the transition effect that deducts the price.

---

### F23 Transition payload binding

- **Classification** `Fixed`
- **Theme** Transition selection
- **Source** SysML §8.4.14.3

The transition’s named payload gets its values from the accepter payload and makes them available to the guard and effect.

#### Specification

> "checkTransitionUsagePayloadSpecialization requires that the payload parameter of a TransitionUsage also subset the payloadParameter of the triggerAction." — SysML §8.4.14.3, p. 473

#### Example

A transition can test the received `reading.value` in its guard and copy that same value in its effect.

---

### F77 Trigger and accepter together

- **Classification** `Fixed`
- **Theme** Transition selection
- **Source** SysML §7.18.3

During its source performance, a transition with an accepter and a satisfied guard is triggered if its accepter can accept the incoming transfer at its receiver.

#### Specification

> "If a transition has an accepter, and it meets the above conditions, then it is triggered if the accepter can accept in incoming transfer via its receiver parameter" — SysML §7.18.3, p. 153

#### Example

With one outgoing alternative, a true guard and an accepter able to take the incoming `Go`, the transition fires.
