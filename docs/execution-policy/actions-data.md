# Actions and data

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### P30 Statements without `then`

- **Classification** `Left open`
- **Theme** Actions and data
- **SysMLC treatment** Execution rule
- **Source** SysML §7.17.4

**How are inline statements ordered without `then`?**

#### Specification

> "may be used to specify the sequencing of action usages within the body of an action definition or usage" — SysML §7.17.4, p. 134

#### Example

```sysml
state def M {
    attribute x : Integer := 0;
    attribute y : Integer := 0;
    entry; then a;
    state a { entry action { assign x := 1; assign y := x; } }
}
```

The first assignment sets `x` to 1, so the copy sets `y` to 1.

#### SysMLC decision

An explicit succession fixes an order. Without explicit sequencing, SysMLC executes admitted inline statements in declaration order.

When the model uses explicit successions, the compiler requires a single acyclic linear chain covering every inline action. It follows that chain even when the declarations appear in another order.

#### Rationale

Source order supplies a repeatable fallback while leaving explicit sequencing authoritative.

---

### P33 Conflicting writes

- **Classification** `Left open`
- **Theme** Actions and data
- **SysMLC treatment** Scope condition
- **Source** SysML §7.18.2, 8.4.13.7

**What if two independent regions write different values to one variable?**

#### Specification

> "The semantics of FeatureWritePerformance is that, at the time it ends, the accessedFeature of the target Occurrence will have the given replacementValues." — SysML §8.4.13.7, p. 465

#### Example

```sysml
state def M parallel {
    attribute x : Integer := 0;
    state r1 { entry; then a; state a; state a2;
               transition first a accept after 1 [s]
                   do assign x := 1 then a2; }
    state r2 { entry; then b; state b; state b2;
               transition first b accept after 1 [s]
                   do assign x := 2 then b2; }
}
```

At 1 s the two effects compete to set `x`. Neither 1 nor 2 is a portable final value.

#### SysMLC decision

If independent writes can assign different values to the same variable at one logical instant, the model must order them for agreement across targets. There is no portable last writer.

For reads between writes see [P05](parallel-regions.md#p05-interleaving-of-region-bodies). The region entry actions in [P01](parallel-regions.md#p01-region-entry-order) already have an explicit profile order.

#### Rationale

The timers establish a time for each write without ordering the two effects.

---

### P34 Value between writes

- **Classification** `Left open`
- **Theme** Actions and data
- **SysMLC treatment** Execution rule
- **Source** SysML §8.4.13.7

**What does a stored attribute hold between writes?**

#### Specification

> "The semantics of FeatureWritePerformance is that, at the time it ends, the accessedFeature of the target Occurrence will have the given replacementValues." — SysML §8.4.13.7, p. 465

#### Example

```sysml
state def M {
    attribute x : Integer := 0;
    entry; then a;
    state a { entry assign x := 1; }
    state b;
    transition first a accept after 5 [s] if x == 1 then b;
}
```

The guard still reads 1 at 5 s if nothing else writes `x`.

#### SysMLC decision

For an independently stored machine attribute, SysMLC keeps the most recently written value throughout the same machine activation until the next write. A child state can exit and re-enter without resetting the machine's storage. A binding that constrains a value is a different case.

#### Rationale

A write establishes a value at its end. Persistence between writes is the additional storage convention.

#### Try it with the vending machine

```bash
./examples/vending-machine/run-quake
./examples/vending-machine/run-rosetta-python
```

The [machine](../../examples/vending-machine/model/vending_machine.sysml) charges 3. A coin worth 2 at 0.1 s returns it to `idle`. Its credit of 2 survives. The next coin of 2 at 0.2 s takes it to `paid`. If re-entry reset credit, neither coin would suffice.

---

### P35 Attribute without an initial value

- **Classification** `Left open`
- **Theme** Actions and data
- **SysMLC treatment** Scope condition
- **Source** SysML §7.13.4

**What can a model read before the first assignment?**

#### Specification

> "For a default feature value relationship, no implicit binding is added to the usage declaration, but the default will apply when an instance of the owning definition or usage is constructed, if no other explicit values are given for the defaulted usage." — SysML §7.13.4, p. 105

#### Example

```sysml
enum def Mode { enum on; enum off; }
state def M {
    attribute m : Mode;
    entry; then a;
    state a; state b;
    transition first a if m == Mode::on then b;
}
```

The declaration of `Mode` alone does not establish that `m` starts at `on`.

#### SysMLC decision

The comparison requires an established value before the first read. An initializer, effective default, binding or earlier assignment can supply it. Do not rely on an implicit zero or on a compiler diagnostic when no value has been established.

For instance, the vending machine explicitly initializes `credit` to 0 because even the guard on the first coin reads it.

#### Rationale

A type limits the possible values without selecting an initial one.

## Fixed requirements

### F55 Writing machine data

- **Classification** `Fixed`
- **Theme** Actions and data
- **Sources** KerML §9.2.8.2.8 · SysML §8.4.13.7, 7.17.9

When an assignment finishes, the specified feature of its effective target has exactly the replacement values.

#### Specification

> "A FeatureWritePerformance is a FeatureAccessPerformance that ensures the values of accessedFeature of onOccurrence are exactly the replacementValues at the time the Performance ends." — KerML §9.2.8.2.8, p. 365

> "If the target expression of an assignment action usage is omitted, then the target is implicitly the occurrence owning the assignment action usage." — SysML §7.17.9, p. 141

#### Example

Assigning 3 to `x` establishes 3 when the write ends. With no explicit target the owning occurrence is the implicit target. See [D1](deviations.md#d1-assignment-to-an-enclosing-attribute) for nested writes in SysMLC.

---

### F57 Reading machine data

- **Classification** `Fixed`
- **Theme** Actions and data
- **Source** KerML §9.2.8.2.6

A guard or action that reads a machine feature obtains its values on the selected occurrence when that read ends.

#### Specification

> "A FeatureReadEvaluation is a FeatureAccessPerformance that is a Function providing as its result the values of accessedFeature of onOccurrence at the time the Evaluation ends." — KerML §9.2.8.2.6, p. 364

#### Example

If `x` is 3 when a guard's read finishes, that read yields 3. [P34](#p34-value-between-writes) describes persistence between writes.

---

### F60 Sequenced actions

- **Classification** `Fixed`
- **Theme** Actions and data
- **Sources** KerML §8.4.4.6.3 · SysML §7.17.4

A succession orders the end of its source before its target begins, with `then` shorthand taking the nearest preceding occurrence as source, skipping non-occurrence usages and conditional successions.

#### Specification

> "the Occurrence identified by its first associationEnd (earlierOccurrence) temporally precedes the one identified by its second (laterOccurrence)," — KerML §8.4.4.6.3, p. 289

> "the source of a succession represented using the then shorthand is actually determined as the nearest occurrence lexically previous to the then, skipping over any intervening non-occurrence usages (and conditional successions, see 7.17.5 )." — SysML §7.17.4, p. 135

#### Example

In `assign x := 1; then assign y := x;`, the first write finishes before the copy starts.

---

### F80 Action call

- **Classification** `Fixed`
- **Theme** Actions and data
- **Source** SysML §7.17.6, 7.18.2

A phase that names an action or a `perform` action with a reference calls the identified action. A `perform` action without a reference denotes its own performance.

#### Specification

> "the performed action is related to the perform action usage by a reference subsetting relationship, specified textually using the keyword references or the symbol ::>. Or, if the perform action usage has no such reference subsetting, then the performed action is the perform action usage itself." — SysML §7.17.6, p. 136

> "If they are followed by a qualified name or feature chain for an action usage, then this is a shorthand for relating the entry, do, or exit action to the identified action usage via reference subsetting (see also 7.13.2 )." — SysML §7.18.2, p. 150

#### Example

If a state's entry names an existing action, entry performs that action.
