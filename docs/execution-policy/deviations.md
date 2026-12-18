# Departures from fixed rules

[Execution policy index](README.md)

These four departures document where the statechart profile deliberately changes a fixed requirement. Each entry gives the published requirement first.

---

## D1 Assignment to an enclosing attribute

- **Classification** `Departure`
- **Source** SysML §7.17.9

### Fixed rule

Without an explicit target, an assignment implicitly targets its owning occurrence. For a nested assignment the owner may be a state, action or transition.

### SysMLC behavior

An unqualified assignment can update the enclosing statechart instance's attribute when no local declaration shadows that name. See the [rules for enclosing attributes](entry-do-exit.md#p31-do-versus-substate-entry). In the [stopwatch](../../examples/stopwatch/model/stopwatch.sysml), the transition effect updates `elapsed`. See [P34](actions-data.md#p34-value-between-writes) for the lifetime of that value.

---

## D3 Interrupting active substates

- **Classification** `Departure`
- **Sources** KerML §9.2.11.1 · SysML §7.18.3

### Fixed rule

KerML orders a parent's outgoing transition guard and its `exit` after its substates finish. A child still waiting for a signal prevents the parent from reaching either point.

### SysMLC behavior

After pending finite work settles, an enabled parent transition can interrupt such a child. This lets a controller respond to a fault while a child waits. Selection precedes forced cleanup. See [P25](hierarchy-completion.md#p25-parent-interruption) and [P13](transition-selection.md#p13-parent-versus-child).

The [KERML11-52 discussion](https://issues.omg.org/issues/KERML11-52) concerns this ordering. The comparison here uses the KerML 1.0 text (`formal/2026-03-01`).

---

## D7 Polling after a group of writes

- **Classification** `Departure`
- **Sources** SysML §7.17.8 · KerML §9.2.13.2.6

### Fixed rule

A change trigger signals an initially true condition and subsequent changes from false to true.

### SysMLC behavior

For change detection the profile treats the writes in one effect as a single update. If an effect sets `ready` from false to true and back to false, the boundary check sees false and misses the pulse. Rosetta supports root observers only. This differs from a sustained change racing with an input under [P29](timers-change-triggers.md#p29-change-notification).

---

## D9 Entering a state with an explicitly empty successor set

- **Classification** `Departure`
- **Source** KerML §§9.2.9.2.1, 9.2.11.1

### Fixed rule

A state performance specializes a decision performance. The required outgoing link cannot exist when the model explicitly fixes the successors to the empty sequence.

### SysMLC behavior

The profile permits entry into such a state, allowing an explicit terminal state. Merely omitting outgoing transitions does not establish that the successor set is fixed empty. See [P27](hierarchy-completion.md#p27-terminal-leaf-without-a-transition) for that case.
