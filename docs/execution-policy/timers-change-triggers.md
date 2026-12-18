# Timers and change triggers

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### P28 Timer lifetime

- **Classification** `Ambiguous`
- **Theme** Timers and change triggers
- **SysMLC treatment** Execution rule
- **Sources** SysML §7.17.8 · KerML §9.2.14.2.1

**When does a timer start, and what happens on re-entry?**

#### Specification

> "added to the time at which the time trigger is evaluated." — SysML §7.17.8, p. 140

#### Example

```sysml
item def Out; item def Back;
state def M {
    entry; then a;
    state a; state b; state c;
    transition first a accept after 5 [s] then c;
    transition first a accept Out then b;
    transition first b accept Back then a;
}
```

Leave at 2 s and return at 3 s. The new deadline is 8 s, assuming initial entry at 0 s.

#### SysMLC decision

For the default clock, SysMLC arms each `after` or `at` trigger once per source activation, after entry and finite `do`. A relative delay starts at evaluation. An absolute trigger uses its specified deadline. The sampled deadline stays fixed even if the input used to compute it changes.

Each timer fires at most once per activation. If its guard is false at the deadline, a later change to true cannot cause a late transition. See [P20](event-dispatch.md#p20-event-nobody-accepts) for unaccepted occurrences.

Leaving cancels pending timers for that activation. Re-entry arms fresh ones. A stale timeout cannot fire into the new activation. Leaving does not recall an event already sent.

#### Rationale

Tying the deadline to an activation prevents a timeout from an earlier visit from firing on a later one.

#### Try it with the stopwatch

```bash
./examples/stopwatch/run-quake
./examples/stopwatch/run-rosetta-python
```

The [stopwatch](../../examples/stopwatch/model/stopwatch.sysml) enters `running` at 0.1 s. Each one-second timeout increments `elapsed` and re-enters `running`. Look for entries at 1.1, 2.1 and 3.1 s before the stop at 3.5 s. These ticks come from successive activations of a one-shot timer.

---

### P29 Change notification

- **Classification** `Ambiguous`
- **Theme** Timers and change triggers
- **SysMLC treatment** Scope condition
- **Sources** SysML §8.4.13.6 · KerML §9.2.13.2.6

**When can a change in a `when` condition enable a transition?**

#### Specification

> "Each Performance of ObserveChange waits for the result of the Boolean changeCondition of a given ChangeSignal to change from false to true, and, when it does, sends the ChangeSignal to a given observer Occurrence." — KerML §9.2.13.2.6, p. 381

#### Example

```sysml
item def Leave;
state def M {
    in attribute ready : Boolean;
    entry; then a; state a; state b; state c;
    transition first a accept when ready then b;
    transition first a accept Leave then c;
}
```

Separate a rise of `ready` from an input `Leave` that would move the machine to `c`.

#### SysMLC decision

An initially true condition or an observed rise from false to true can enable a transition. Rosetta requires a source state in the root reactor and a condition over root attributes. A race with another input can change what the observer sees. The comparison excludes ties where dispatching a competing signal first would change the outcome.

A pulse entirely inside one effect raises a different question about observation points. See [D7](deviations.md#d7-polling-after-a-group-of-writes).

#### Rationale

If the machine leaves first, the observer for `a` may no longer be active when the change occurs.

## Fixed requirements

### F44 Absolute timer

- **Classification** `Fixed`
- **Theme** Timers and change triggers
- **Sources** KerML §9.2.14.2.3, 9.2.14.2.1, 9.2.12.2.4 · SysML §8.4.13.6

An absolute timer signals when its effective clock reads the specified instant.

#### Specification

> "TriggerAt returns a monitored TimeSignal to be sent to a receiver when the currentTime of a given Clock reaches a specific time." — KerML §9.2.14.2.3, p. 384

> "The Boolean condition of the currentTime of the signalClock being equal to the signalTime." — KerML §9.2.14.2.1, p. 383

#### Example

On a clock that starts at 0 s, a trigger for the instant 5 s set up at 2 s signals at 5 s. A monotonic clock already past 5 s cannot return to that instant.

---

### F45 Initially true change condition

- **Classification** `Fixed`
- **Theme** Timers and change triggers
- **Source** SysML §7.17.8

An observer sends immediately if its change condition is true at its first evaluation.

#### Specification

> "sent immediately if the expression is true when first evaluated" — SysML §7.17.8, p. 139

#### Example

If `ready` is already true when observation starts, the observer signals without waiting for another change.

---

### F46 Observer destination

- **Classification** `Fixed`
- **Theme** Timers and change triggers
- **Source** SysML §8.4.13.6

A time or change trigger signals the receiver of its containing accept action.

#### Specification

> "the second parameter of a TriggerInvocationExpression be bound to the receiver parameter of the containing AcceptActionUsage, indicating that it is the AcceptActionUsage receiver that is to be signaled by the trigger." — SysML §8.4.13.6, p. 464

#### Example

A timeout for an accept on receiver `r` sends its signal to `r`.

---

### F49 Explicit cancellation

- **Classification** `Fixed`
- **Theme** Timers and change triggers
- **Source** KerML §9.2.13.2.1

Cancelling observations for an observer and a change signal cancels all observations for that pair.

#### Specification

> "Cancel all observations of a given ChangeSignal for a given Occurrence." — KerML §9.2.13.2.1, p. 379

#### Example

Cancelling the observations of signal `s` for observer `a` leaves observer `b`'s registrations for `s` intact.

---

### P49 Short `when` pulses

- **Classification** `Fixed`
- **Theme** Timers and change triggers
- **Sources** SysML §7.17.8, 8.3.17.17, 8.4.13.6 · KerML §9.2.13.2.6

An active change observation sends a signal on a modeled false-to-true edge even if the condition falls again before a running effect ends.

#### Specification

> "sent when the result of the given expression changes from false to true" — SysML §7.17.8, p. 139

#### Example

If `ready` rises and falls during one effect, the rise still matters to an active observation. [D7](deviations.md#d7-polling-after-a-group-of-writes) explains why SysMLC can miss that pulse.

---

### P50 Start of an `after` delay

- **Classification** `Fixed`
- **Theme** Timers and change triggers
- **Sources** SysML §7.17.8 · KerML §9.2.14.2.2, 9.2.12.2.6, 9.2.12.2.4, 9.2.14.2.1

A relative timer signals when its clock reaches the reading at trigger evaluation plus the specified delay.

#### Specification

> "reaches the TimeInstantValue that is computed as the result of the given expression added to the time at which the time trigger is evaluated." — SysML §7.17.8, p. 140

#### Example

Evaluating `after 3 [s]` at 2 s gives a deadline of 5 s. [P28](#p28-timer-lifetime) specifies when the profile evaluates the trigger.

---

### P54 A started timer keeps its deadline

- **Classification** `Fixed`
- **Theme** Timers and change triggers
- **Sources** KerML §9.2.14.2.3, 9.2.14.2.1, 8.3.3.3.1 · SysML §7.17.8

Each evaluated absolute or relative trigger monitors its own signal time, which a later change to the original operand leaves unchanged.

#### Specification

> "signalTime : NumericalValue" — KerML §9.2.14.2.1, p. 383

> "isVariable : Boolean = false" — KerML §8.3.3.3.1, p. 180

#### Example

The signal stores its own `signalTime`, which is nonvariable by default. If the sampled delay is 3 s at 2 s, changing the delay variable to 8 s leaves that timer due at 5 s. A fresh evaluation can set a different deadline.
