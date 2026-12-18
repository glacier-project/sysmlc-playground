# Model time

[Execution policy index](README.md) · [Policy decisions](#policy-decisions) · [Fixed requirements](#fixed-requirements)

## Policy decisions

### Time 2 Clock origin and advancement

- **Classification** `Left open`
- **Theme** Model time
- **SysMLC treatment** Execution rule
- **Source** SysML §8.4.13.6, 9.8.8.2.1

**Where does model time start and how does it advance?**

#### Specification

> "A Clock provides a currentTime as a TimeInstantValue that advances montonically over its lifetime." — SysML §9.8.8.2.1, p. 649

#### Example

```sysml
state def M {
    entry; then a; state a; state b;
    transition first a accept after 2 [s] then b;
}
```

With no earlier input, the two-second timeout leads to `b` at 2 s.

#### SysMLC decision

The default elapsed-time clock starts at zero. Time advances monotonically to the next scheduled timer deadline or external input, without skipping monitored deadlines. Monotonicity and observing deadlines constrain the clock. The zero origin and event-driven advancement are SysMLC choices.

If an input is due at 3 s and the next timer at 5 s, the input comes first. The machine may cancel the timer before 5 s. This rule does not provide conversions between custom clocks or compensate for differences in host precision.

#### Rationale

A shared elapsed-time origin makes relative deadlines comparable across hosts.

---

### Time 3 Duration of actions and phases

- **Classification** `Left open`
- **Theme** Model time
- **SysMLC treatment** Execution rule
- **Sources** KerML §9.2.12.2.5 · SysML §8.4.13.4

**How much time does an immediate action take?**

#### Specification

> "the TimeOf the end snapshot of the Occurrence minus the TimeOf its start snapshot" — KerML §9.2.12.2.5, p. 377

#### Example

```sysml
state def M {
    entry; then a; state a; state b; state c;
    transition first a do action work {} then b;
    transition first b accept after 1 [s] then c;
}
```

With entry to `a` at 0 s, the immediate effect enters `b` at 0 s and the timer leads to `c` at 1 s.

#### SysMLC decision

SysMLC assigns zero elapsed logical time to admitted untimed inline actions and immediate internal phases. Several ordered microsteps can share a clock reading. The host still needs physical time to execute them.

#### Rationale

Charging host execution time to an untimed action would make model deadlines depend on processor speed.

#### Try it with the traffic light

```bash
./examples/traffic-light/run-quake
./examples/traffic-light/run-rosetta-python
```

At 5 s the [traffic light](../../examples/traffic-light/model/traffic_light.sysml) leaves `showGreen`, passes through `walkRequest` and enters `showYellow`. The times stay equal while the states change in order. A timestamp by itself cannot establish a tie under [P19](event-dispatch.md#p19-simultaneous-arrivals).

## Fixed requirements

### F50 Ordering on a clock

- **Classification** `Fixed`
- **Theme** Model time
- **Source** KerML §9.2.12.2.6

If one occurrence precedes another, its end time is at most the other's start time on the same clock.

#### Specification

> "If one Occurrence happens before another, then the TimeOf the end snapshot of the first Occurrence is no greater than the TimeOf the second Occurrence." — KerML §9.2.12.2.6, p. 378

#### Example

A write can precede a read even when the clock reports 5 s for both. Equal readings alone do not establish their order.

---

### F51 Immediate succession on a clock

- **Classification** `Fixed`
- **Theme** Model time
- **Source** KerML §9.2.12.2.6

For immediate succession, the predecessor's end and successor's start have equal time readings on the same clock.

#### Specification

> "If one Occurrence happens immediately before another, then the TimeOf the end snapshot of the first Occurrence equals the TimeOf the second Occurrence." — KerML §9.2.12.2.6, p. 378

#### Example

If one action ends at 5 s and the next follows immediately, the second starts at 5 s on that clock.

---

### F52 Monotonic clock

- **Classification** `Fixed`
- **Theme** Model time
- **Source** KerML §9.2.12.2.4

A modeled clock advances monotonically over its lifetime.

#### Specification

> "A Clock provides a scalar currentTime that advances montonically over its lifetime." — KerML §9.2.12.2.4, p. 376

#### Example

After a clock reads 5 s, it cannot later read 4 s. Consecutive readings can be equal.

---

### F53 Modeled duration

- **Classification** `Fixed`
- **Theme** Model time
- **Source** KerML §9.2.12.2.5

The duration of a performance on a clock is its end time minus its start time.

#### Specification

> "DurationOf returns the duration of a given Occurrence relative to a given Clock, which is equal to the TimeOf the end snapshot of the Occurrence minus the TimeOf its start snapshot." — KerML §9.2.12.2.5, p. 377

#### Example

An action that starts at 2 s and ends at 5 s lasts 3 s on that clock.

---

### Time 4 Units of durations and instants

- **Classification** `Fixed`
- **Theme** Model time
- **Source** SysML §8.3.17.17, 9.8.8.2.12, 9.8.9.1

Time triggers use the effective quantity of a duration or instant, including its unit or time scale.

#### Specification

> "result that conforms to the type Time::TimeInstantValue" — SysML §8.3.17.17, p. 360

> "unit : DurationUnit" — SysML §9.8.8.2.12, p. 654

> "Return true if scalar quantity operands have equal (effective) value, else false." — SysML §9.8.9.1, p. 659

#### Example

Delays of 1 s and 1000 ms designate the same duration. This equality is independent of the tick size a host can represent.
