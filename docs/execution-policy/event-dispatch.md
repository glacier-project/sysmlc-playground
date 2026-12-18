# Event dispatch

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### P22 Event at a state change

- **Classification** `Left open`
- **Theme** Event dispatch
- **SysMLC treatment** Execution rule
- **Sources** KerML §9.2.11.1 · SysML §7.18.3

**Can a new state accept an event that arrived during the previous state?**

#### Specification

> "The accepted Transfer must end (arrive) during a StatePerformance when its isTriggerDuring is true." — KerML §9.2.11.1, p. 372

#### Example

```sysml
item def Go;
state def M {
    entry; then a;
    state a; state b; state c;
    transition first a accept after 1 [s] then b;
    transition first b accept Go then c;
}
```

At the one-second timeout, distinguish a `Go` that arrives before entry into `b` from one that arrives during `b`.

#### SysMLC decision

With the default `isTriggerDuring`, SysMLC keeps the original arrival position and identifies the activation that was eligible then. Delayed processing does not make an old occurrence eligible for a newly active state.

If `a` exits at `(t, 0)` and `b` enters at `(t, 1)`, `b` cannot consume a `Go` from `(t, 0)`. A fresh `Go` at its entry position can qualify. Re-entering `a` also creates a new activation.

#### Rationale

Using processing time would let queue delays change which state can consume an event.

---

### P19 Simultaneous arrivals

- **Classification** `Ambiguous`
- **Theme** Event dispatch
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.7.1, 9.2.11.1

**Which of two simultaneous arrivals wins?**

#### Specification

> "incomingTransferSort determines which Transfer should be accepted when multiple are acceptable ones, by comparing two Transfer at a time." — KerML §9.2.11.1, p. 373

#### Example

```sysml
item def Left; item def Right;
state def M {
    entry; then w; state w; state a; state b;
    transition first w accept Left then a;
    transition first w accept Right then b;
}
```

If `Left` and `Right` reach `w` at the same logical position, the machine enters `a`.

#### SysMLC decision

Equal numbers on a clock need not mean equal arrival positions. Earlier arrivals keep precedence. For a true tie between distinct enabled alternatives at one source, SysMLC takes the first declared alternative. A false guard allows the next candidate to try.

The rule does not select between tied payloads for the same declaration, rank different sources or prescribe the trace order of declined events. Separate those arrivals when their order matters.

#### Rationale

Declaration order resolves this tie without depending on the host's queue order.

---

### P20 Event nobody accepts

- **Classification** `Ambiguous`
- **Theme** Event dispatch
- **SysMLC treatment** Execution rule
- **Sources** SysML §7.18.3 · KerML §9.2.11.1

**What happens to an event no transition accepts?**

#### Specification

> "acceptable [\*]: candidates for being identified as accepted." — KerML §9.2.11.1, p. 372

#### Example

```sysml
item def Go;
state def M {
    in attribute ok : Boolean;
    entry; then a; state a; state b;
    transition first a accept Go if ok then b;
}
```

Deliver `Go` with `ok` false. Changing `ok` later leaves the machine in `a` until another `Go` arrives.

#### SysMLC decision

Under default dispatch without explicit deferral, SysMLC discards the occurrence at its first permitted dispatch if no enabled transition accepts it. It cannot be replayed just because a matching state becomes active later. Waiting for the first permitted dispatch is a different case under [P21](#p21-settling-before-the-next-event).

#### Rationale

Replaying a declined event would give the state implicit deferral.

#### Try it with the train door

Run the [door and tester](../../examples/train-door/model/train_door.sysml) from the repository root.

```bash
./examples/train-door/run-quake
./examples/train-door/run-rosetta-python
```

The request at 1.5 s arrives while the door is `blocked`. At 2.5 s the door returns to `closed` and stays closed until a new request at 3 s. Replaying the discarded request would open it at 2.5 s.

The [shorter delay](../../examples/train-door-retime) puts the first request and timer at 1.5 s. Quake opens then and fails the invariant. Rosetta opens at 3 s. The tester and door are separate machines. Their relative scheduling lies outside the 36 statechart questions, so this variant cannot establish a shared ordering for a timer and a request across machines.

---

### P21 Settling before the next event

- **Classification** `Ambiguous`
- **Theme** Event dispatch
- **SysMLC treatment** Execution rule
- **Sources** KerML §9.2.11.1 · SysML §7.18.3

**When may a waiting parent dispatch its signal?**

#### Specification

> "isRunToCompletion being true prevents TransitionPerformances composed under runToCompletionScope from happening during entry." — KerML §9.2.11.1, p. 373

#### Example

```sysml
item def Go; item def Stop;
state def M {
    entry; then p;
    state p { entry; then a; state a; state a2; state a3;
              transition first a accept Go then a2;
              transition first a2 then a3; }
    state q;
    transition first p accept Stop then q;
}
```

Let `Stop` arrive while the child is moving from `a2` to `a3`.

#### SysMLC decision

While a child settles, the parent retains a signal that only the parent can handle, including its payload, arrival position and eligible activation. Eligible child inputs already present at that same logical position get their ordinary chance first.

Finish selected finite work, including recursive entry, automatic transitions and natural exits. A child waiting for new input is settled. A future timer does not prolong the hold. The parent signal then becomes eligible for dispatch, and its guard runs once at dispatch. Leaving the original activation invalidates the hold. Nested holds release inside out.

In this example, `Go` takes `p.a` to `p.a2`. A parent-only `Stop` arrives after entry into `a2` but before its automatic move to `a3`. The retained `Stop` can take `p` to `q` after that move. The trace is `p.a, p.a2, p.a3, q`.

Eligibility does not fix a global schedule. Quake can finish an unrelated automatic chain before dispatching the parent. There is no general shared order for independent scopes, shared-signal fallback during settlement or tied parent timers beyond [P15](transition-selection.md#p15-eventless-selection-and-completion).

#### Rationale

Holding the parent input lets the child finish its immediate work without losing a valid parent request.

---

### P40 Parent events held during child settlement

- **Classification** `Ambiguous`
- **Theme** Event dispatch
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.11.2.1

**How many parent-only signals can wait during settlement?**

#### Specification

> "deferrable : MessageTransfer [0..\*] {subsets acceptable}" — KerML §9.2.11.2.1, p. 374

#### Example

```sysml
item def Go; item def A; item def B;
state def M {
    entry; then p;
    state p {
        entry; then idle;
        state idle; state w; state w2;
        transition first idle accept Go then w;
        transition first w then w2;
    }
    state q; state r;
    transition first p accept A then q;
    transition first p accept B then r;
}
```

Start in `p.idle` and send `Go`. After entry into `w`, let `A` arrive while the automatic move to `w2` is pending. If `B` arrives after `A` but before the child settles, both signals need the same parent slot.

#### SysMLC decision

SysMLC retains one parent-only occurrence per active parent until release. If a second parent-only occurrence needs that occupied slot, execution stops with a diagnostic. The second occurrence cannot silently replace the first.

The limit concerns the hold in [P21](#p21-settling-before-the-next-event). It does not set the size of the host's input queue or establish a common capacity for all event channels.

#### Rationale

A diagnostic exposes the conflict and preserves the identity of the first occurrence.

## Fixed requirements

### F24 Message matching

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Sources** SysML §8.4.13.6 · KerML §9.2.7.2.1

An accept selects an incoming message at its effective receiver whose transferred values conform to the declared payload parameter.

#### Specification

> "The semantics of AcceptPerformance is to select an incomingTransfer of the given receiver Occurrence that is a MessageTransfer and whose transferred values conform to its acceptedItem parameter, as redefined in the AcceptActionUsage" — SysML §8.4.13.6, p. 462

#### Example

An accept for a temperature reading on one receiver cannot consume an unrelated command delivered to another. Without an explicit receiver, the accept uses its `this` context.

---

### F25 Matching a bound payload

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** SysML §8.4.13.6

If the payload parameter has a bound value, a message must match that value to be accepted.

#### Specification

> "then any acceptedMessage must have values that match the result of the value Expression bound to the payload parameter." — SysML §8.4.13.6, p. 463

#### Example

If the payload is bound to the value 3, a transfer of 4 fails the match even though both values are integers.

---

### F26 Completion of an accept action

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** SysML §8.4.13.6

An accept action waits for a conforming message and completes if and when it accepts one.

#### Specification

> "when the AcceptAction is performed, it waits for the acceptance of a conforming MessageTransfer, and then completes if and when such a MessageTransfer is eventually accepted." — SysML §8.4.13.6, p. 462

#### Example

Sending a message elsewhere does not complete the waiting accept.

---

### F27 Values returned by an accept

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** SysML §8.4.13.6

An accept that completes outputs the values transferred by its accepted message.

#### Specification

> "If so, then the transferred values of the acceptedMessage are placed on the payload output parameter." — SysML §8.4.13.6, p. 462

#### Example

If a sender transfers a reading of 21, the completed accept supplies 21 to its consumer.

---

### F29 One accepted candidate

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** KerML §9.2.11.1, 9.2.11.2.2

The state selects one transfer from its acceptable candidates if there are any, and otherwise selects none.

#### Specification

> "accepted [0..1]: one of the acceptable transfers that enables exit to start. This must have a value if acceptable does." — KerML §9.2.11.1, p. 372

#### Example

With two acceptable transfers, one fills the state's `accepted` slot. With no candidate the slot is empty.

---

### F30 Arrival during the activation

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** KerML §9.2.11.1

When the corresponding `isTriggerDuring` flag is true, the accepted transfer or transition trigger must end during its source state performance.

#### Specification

> "The accepted Transfer must end (arrive) during a StatePerformance when its isTriggerDuring is true." — KerML §9.2.11.1, p. 372

> "The trigger Transfer must end (arrive) during the transitionLinkSource when StateTransitionPerformance::isTriggerDuring is true." — KerML §9.2.11.1, p. 373

#### Example

With the flag enabled, a signal that arrived before entry cannot trigger that activation. See [P22](#p22-event-at-a-state-change) for the boundary between activations.

---

### F31 Incoming trigger on the target

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** KerML §9.2.11.1, 9.2.11.2.1

A target state identifies the entering transition's trigger, if any, in its optional incoming trigger feature.

#### Specification

> "StatePerformances identify the Transfer that triggered a transition into it (a StateTransitionPerformance trigger), if any, by the Feature incomingTransitionTrigger." — KerML §9.2.11.1, p. 373

#### Example

After a transition triggered by `Start`, the new state can identify that occurrence through `incomingTransitionTrigger`.

---

### F32 Candidates before exit

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** KerML §9.2.11.1

Every transfer identified as acceptable by a state ends before its exit.

#### Specification

> "exit [1]: happens after the end of Transfers identified by the StatePerformance (see acceptable below)." — KerML §9.2.11.1, p. 372

#### Example

If two transfers are acceptable, both must have arrived before exit starts, even though only one is selected.

---

### F33 Arrival comparison

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** KerML §9.2.11.1

When several transfers are acceptable, the state applies its effective comparison, which by default prefers a transfer whose end precedes the other’s.

#### Specification

> "incomingTransferSort determines which Transfer should be accepted when multiple are acceptable ones, by comparing two Transfer at a time. It defaults to earlierFirstIncomingTransferSort for Occurrences, including StatePerformances, which is true if the first Transfer ends (arrives) before the other." — KerML §9.2.11.1, p. 373

#### Example

If `Left` arrives strictly before `Right`, the default comparator prefers `Left`. See [P19](#p19-simultaneous-arrivals) for a tie.

---

### F35 Passing over an arrival

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** KerML §9.2.11.1, 9.2.11.2.1, 8.3.3.3.10

With dispatch enabled, a higher-ranked transfer passed over in favor of another cannot be accepted later in the same scope if it was not deferrable in the state that passed it over.

#### Specification

> "prevents from being accepted at all any acceptable Transfers that are not accepted and are higher in incomingTransferSort order than the one that is." — KerML §9.2.11.1, p. 373

#### Example

Suppose a state accepts the lower-ranked of two candidates. The higher-ranked, nondeferrable one cannot later trigger a sibling in that dispatch scope.

---

### F36 Run-to-completion exclusion

- **Classification** `Fixed`
- **Theme** Event dispatch
- **Source** KerML §9.2.11.1

With run-to-completion enabled, transition performances composed under its effective scope cannot occur during the state’s entry.

#### Specification

> "isRunToCompletion being true prevents TransitionPerformances composed under runToCompletionScope from happening during entry." — KerML §9.2.11.1, p. 373

#### Example

A signal can arrive while entry is running. A transition in the protected scope must wait until entry finishes. [P21](#p21-settling-before-the-next-event) addresses additional pending work.
