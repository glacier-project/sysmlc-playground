# Sending events

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### P08 When a sent event arrives

- **Classification** `Left open`
- **Theme** Sending events
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.7.1, 9.2.11.1

**At what point does a machine receive its own send?**

#### Specification

> "Transfers are required to take zero time when their isInstant Feature is true (startShot and endShot are the same, see Portions and Time Slices in 9.2.4.1 ), otherwise they might take time to carry out." — KerML §9.2.7.1, p. 354

#### Example

```sysml
item def Ext; item def Go; item def Stop;
state def M {
    entry; then a;
    state a; state b; state c; state d;
    transition first a accept Ext do send new Go() to this then b;
    transition first b accept Go then c;
    transition first b accept Stop then d;
}
```

Assume the self-send reaches this machine. If `Go` arrives during `b` before `Stop`, the next state is `c`.

#### SysMLC decision

Transfer precedence constrains the order but leaves the logical distance open. For a state behavior sending to its own port, SysMLC samples the payload when the send executes and delivers it one logical microstep after the sending phase.

If the effect sends `x` while it is 3 and then assigns 4, the payload is 3. A send in the effect can arrive with target entry. A send from that entry arrives later. This rule does not define the scheduling of different machines.

#### Rationale

Separating send and delivery lets the sending phase finish before the receiver reacts. Sampling at send preserves the value at that point.

---

### P41 Repeated sends on one channel

- **Classification** `Ambiguous`
- **Theme** Sending events
- **SysMLC treatment** Execution rule with a target limit
- **Source** SysML §8.4.13.5

**Can a receiver distinguish consecutive sends on one channel?**

#### Specification

> "The semantics of SendPerformance is to initiate a sentMessage, which is a MessageTransfer" — SysML §8.4.13.5, p. 461

#### Example

```sysml
item def Notice;
state def M {
    entry action {
        send new Notice() to this;
        then send new Notice() to this;
    }
}
```

Both `Notice` sends occur in the same entry action and share a delivery position on the same channel. This example falls outside the reactor-uc guarantee. The receiver may observe only one notification.

#### SysMLC decision

For successive sends by one state behavior to its own port, preserve execution order and deliver each payload. If the machine sends 3 and then 4, the receiver should observe 3 before 4.

**Target limit.** On reactor-uc (micro-LF), the guarantee requires at most one send per channel at each delivery position. Multiple sends at the same position can coalesce. Use separate delivery positions when both values must be observed. This limit qualifies the rule and is counted with it.

#### Rationale

Collapsing two sends can lose an observable notification even if the payloads are identical.

## Fixed requirements

### F39 Message sent

- **Classification** `Fixed`
- **Theme** Sending events
- **Sources** SysML §8.4.13.5, 9.2.10.2.4 · KerML §9.2.7.2.9

Each chart send initiates a message transfer from its effective sender, carrying the supplied payload to the target determined for that send.

#### Specification

> "The SendAction::payload parameter (which redefines SendPerformance::sentItems) provides the values that are transferred." — SysML §8.4.13.5, p. 461

> "If given, the receiver parameter specifies the target of the sentMessage." — SysML §8.4.13.5, p. 461

#### Example

Sending a reading of 21 transfers that reading to the specified receiver. The default sender is the send action's `this`, which a subaction shares with its owner.

---

### F43 Instant transfer

- **Classification** `Fixed`
- **Theme** Sending events
- **Source** KerML §9.2.7.1

A chart transfer marked instantaneous ends at its start snapshot.

#### Specification

> "Transfers are required to take zero time when their isInstant Feature is true (startShot and endShot are the same, see Portions and Time Slices in 9.2.4.1 ), otherwise they might take time to carry out." — KerML §9.2.7.1, p. 354

#### Example

An instantaneous transfer starting at 5 s also ends at 5 s. [P08](#p08-when-a-sent-event-arrives) addresses the logical delivery step.
