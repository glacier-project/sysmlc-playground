# Parallel regions

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### P01 Region entry order

- **Classification** `Left open`
- **Theme** Parallel regions
- **SysMLC treatment** Execution rule
- **Sources** SysML §7.18.2 · KerML §9.2.11.1

**Which region runs its entry actions first?**

#### Specification

> "If the keyword parallel is added to a state definition or usage, just before the body part, then that state definition or usage becomes a parallel state, and its contained state usages can be performed concurrently (that is, "in parallel")." — SysML §7.18.2, p. 151

#### Example

```sysml
state def M parallel {
    state r1 { entry; then a; state a; }
    state r2 { entry; then b; state b; }
}
```

After the direct entries of `r1` and `r2`, the initial children enter in the order `a`, `b`.

#### SysMLC decision

The specifications order a parent's entry before child entry but allow several orders among independent regions. On default entry, SysMLC runs each direct region's `entry` and finite `do` in declaration order. Only then does it descend into the regions' initial subtrees, in declaration order, applying the same rule recursively.

Across a parallel boundary, child reactors can access shared data during ordered initial entry and finite `do` work if no transition inside the boundary can reactivate the accessing state or its ancestors. Ordered parent-driven exits can also access shared data. Independent regional steps use region-local data.

In the curing oven, `mins` starts at 10. The heater doubles it and the fan adds one. Heater first gives 21, fan first would give 22. These are ordered region entry actions. [P33](actions-data.md#p33-conflicting-writes) concerns independent writes during execution.

#### Rationale

Finishing the direct entries first gives every region the same initialization boundary before any child starts.

---

### P02 Region exit order

- **Classification** `Left open`
- **Theme** Parallel regions
- **SysMLC treatment** Execution rule
- **Source** SysML §7.18.2, 9.2.11.2.1

**Which region exits first when a transition leaves a parallel state?**

#### Specification

> "can be performed concurrently" — SysML §7.18.2, p. 151

#### Example

```sysml
item def Stop;
state def M {
    entry; then p;
    state p parallel {
        state r1 { entry; then a; state a; }
        state r2 { entry; then b; state b; }
    }
    state q;
    transition first p accept Stop then q;
}
```

Send `Stop` while both `a` and `b` are active.

#### SysMLC decision

Child-before-parent ordering alone leaves the relative order of sibling cleanup open. SysMLC first exits the source subtree, then the remaining subtrees in region declaration order. Finish each subtree before moving to the next, with each parent exiting after its children.

Suppose `p` declares `r1` containing `a`, then `r2` containing `b`. A departure from `p` exits `a, r1, b, r2, p`. An escape from `b` exits `b, a, r1, r2, p`. Only the source subtree moves to the front. Skip previously finalized regions. For the position of the transition effect see [P23](hierarchy-completion.md#p23-exit-order-across-levels).

#### Rationale

Completing one subtree at a time fixes the order of cleanup without exiting a parent before its children.

---

### P03 Regions finishing together

- **Classification** `Left open`
- **Theme** Parallel regions
- **SysMLC treatment** Execution rule
- **Source** SysML §7.18.2, 7.18.3

**What happens when two regions finish together?**

#### Specification

> "In particular, a transition to done indicates that the source state is the final state of the containing state performance, though the containing state does not necessarily terminate immediately." — SysML §7.18.3, p. 154

#### Example

```sysml
state def M {
    attribute x : Integer := 0;
    entry; then p;
    state p parallel {
        state r1 { exit assign x := 1; entry; then a;
                   state a; transition first a then done; }
        state r2 { exit assign x := 2; entry; then b;
                   state b; transition first b then done; }
    }
}
```

If both regions finish in the same round, `r1` writes 1 and `r2` writes 2. The final value is 2.

#### SysMLC decision

The join condition alone does not order sibling exits. At each completion checkpoint, SysMLC exits each newly finished region once, in declaration order.

A checkpoint follows a round of automatic transitions and their initial descents. If a sibling needs another round to finish, its exit belongs to a later checkpoint even when the clock shows the same time.

#### Rationale

A completion round distinguishes simultaneous finishes from successive ones even when the clock does not advance.

---

### P04 Finished region exits early

- **Classification** `Left open`
- **Theme** Parallel regions
- **SysMLC treatment** Execution rule
- **Sources** SysML §7.18.3 · KerML §9.2.11.1

**Does a completed region wait for the slowest sibling before exiting?**

#### Specification

> "In particular, a transition to done indicates that the source state is the final state of the containing state performance, though the containing state does not necessarily terminate immediately." — SysML §7.18.3, p. 154

#### Example

```sysml
item def Go;
state def M {
    attribute x : Integer := 0;
    entry; then p;
    state p parallel {
        state r1 { exit assign x := 1; entry; then a;
                   state a; transition first a accept Go then done; }
        state r2 { entry; then b; state b; }
    }
}
```

After `Go`, `r1` writes 1 to `x` while `r2` is still in `b`.

#### SysMLC decision

The parent needs all regions for normal completion. This leaves room to choose when each region runs its own exit. SysMLC runs that exit once at the region's completion checkpoint. Other regions continue. The parent's completion guard sees their final writes.

#### Rationale

Waiting for the join would hide the completed region's exit effects from the sibling that is still running.

#### Try it with the microwave

Run the [microwave](../../examples/microwave/model/microwave.sysml) from the repository root.

```bash
./examples/microwave/run-quake
./examples/microwave/run-rosetta-python
```

Heating begins at 0.1 s. The `warming` state exits at 0.5 s, but `rotating` continues until 0.7 s. Only then does the machine return to `idle`. This trace illustrates the join. The model has no region exit actions with which to test their side effects.

---

### P05 Interleaving of region bodies

- **Classification** `Left open`
- **Theme** Parallel regions
- **SysMLC treatment** Scope condition
- **Source** SysML §7.18.2, 8.4.13.7

**Can work in two regions interleave?**

#### Specification

> "its contained state usages can be performed concurrently" — SysML §7.18.2, p. 151

#### Example

```sysml
state def M parallel {
    attribute x : Integer := 0;
    attribute y : Integer := 0;
    state r1 { do action { assign x := 1; then assign y := x; } }
    state r2 { do assign x := 2; }
}
```

If `r2` writes between the two assignments in `r1`, the copy can yield 2. Otherwise it can yield 1.

#### SysMLC decision

The language permits concurrent regional behavior. SysMLC allows different interleavings if they leave the observations being compared unchanged.

If one region reads `x` twice while another can change it, the model must order the accesses whenever that write could affect a read. A sequential simulation alone cannot establish that the ordering is portable. For competing writes see [P33](actions-data.md#p33-conflicting-writes).

#### Rationale

Both orders respect the local succession in `r1`. Comparing `y` requires an additional ordering constraint.

---

### P06 One event, several regions

- **Classification** `Left open`
- **Theme** Parallel regions
- **SysMLC treatment** Execution rule
- **Source** KerML §9.2.4.2.13, 9.2.11.1

**Which region gets an event that several regions can accept?**

#### Specification

> "isDispatch being true prevents the same Transfer from being accepted more than once by StatePerformances composed under dispatchScope" — KerML §9.2.11.1, p. 373

#### Example

```sysml
item def Go;
state def M parallel {
    state r1 { entry; then a; state a; state a2;
               transition first a accept Go then a2; }
    state r2 { entry; then b; state b; state b2;
               transition first b accept Go then b2; }
}
```

Offer one `Go` to the settled machine. Only `r1` advances, leaving `a2` and `b` active.

#### SysMLC decision

With default dispatch, one transfer can be accepted at most once in a shared scope. That restriction leaves the search order open.

For one uncontested delivery in a settled scope, SysMLC visits regions in declaration order. Within each subtree it tests active descendants before enclosing states. It tries the common ancestor last and stops at the first eligible acceptance. This is a search within each region, not a global sort by depth. See [P13](transition-selection.md#p13-parent-versus-child) and [P21](event-dispatch.md#p21-settling-before-the-next-event).

#### Rationale

A single ordered search prevents two regions from consuming the same transfer.

---

### P42 Competing parallel departures

- **Classification** `Ambiguous`
- **Theme** Parallel regions
- **SysMLC treatment** Scope condition
- **Sources** SysML §7.18.2 · KerML §9.2.11.1

**What if two different events would make regions leave for incompatible targets?**

#### Specification

> "its contained state usages can be performed concurrently" — SysML §7.18.2, p. 151

#### Example

```sysml
item def A; item def B;
state def M {
    entry; then p; state p parallel { state left; state right; }
    state q; state r;
    transition first p.left accept A then q;
    transition first p.right accept B then r;
}
```

If `A` takes the left region to `q` while `B` would take the right region to `r`, both departures would leave `p`.

#### SysMLC decision

The profile gives no common winner for independent departures that would exit the same parallel activation toward incompatible targets. Supply the events separately, allowing the first departure to settle before the second arrival.

For example, separate a fault in one region that would enter `shutdown` from a reset in another that would enter `startup`. One shared transfer offered to both regions is governed by [P06](#p06-one-event-several-regions).

#### Rationale

The first departure removes the source of the other. The single-transfer rule cannot resolve two independent transfers.

## Fixed requirements

### F10 Parallel substates

- **Classification** `Fixed`
- **Theme** Parallel regions
- **Source** SysML §8.3.18.6, 7.18.2

A parallel state performs its nested states in parallel subject to their own multiplicities and ordering constraints.

#### Specification

> "Whether the nestedStates of this StateUsage are to all be performed in parallel." — SysML §8.3.18.6, p. 369

#### Example

In the oven, heating and venting can both be active. This allows logical concurrency without requiring separate processor cores.

---

### P56 Accepting one transfer across regions

- **Classification** `Fixed`
- **Theme** Parallel regions
- **Source** KerML §9.2.11.1

With dispatch enabled, a transfer can be accepted at most once by state performances composed under the same dispatch scope.

#### Specification

> "isDispatch being true prevents the same Transfer from being accepted more than once by StatePerformances composed under dispatchScope" — KerML §9.2.11.1, p. 373

#### Example

If the first region accepts `Go`, the second needs a fresh transfer. [P06](#p06-one-event-several-regions) specifies which region gets the first opportunity.
