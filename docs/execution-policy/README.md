# SysMLC Execution Profile

The SysMLC execution profile defines how Quake and Rosetta execute a
SysML v2 statechart. It covers **91 rules** for a single statechart,
including the events it sends and the data its actions and guards access.

## How we derived the policies

We traced each rule to the March 2026 editions of
[SysML 2.0](https://www.omg.org/spec/SysML/2.0/Language/PDF) and
[KerML 1.0](https://www.omg.org/spec/KerML/1.0/PDF). Following §6.2 of
each specification, we used normative syntax, semantics and standard-library
definitions to determine what an execution must satisfy.

We counted equivalent statements across clauses once and excluded
consequences already implied by other rules. We treated timestamp
resolution as a property of the execution environment.

- **Fixed (55)** — Every applicable execution must satisfy the requirement.
- **Left open (18)** — The specifications allow several outcomes.
- **Ambiguous (18)** — Missing or conflicting provisions leave the permitted outcomes unclear.

SysMLC retains the fixed requirements with [four explicit departures](deviations.md).
For the other 36 questions, the profile specifies behavior in 28 cases,
requires the compiler to reject models in two, and sets conditions for
comparing runs in six.

## Execution rules

For example, KerML requires a decision to select one outgoing path.
When several transitions from the same state are enabled for one event,
SysMLC selects the first in declaration order ([P12](transition-selection.md#p12-competing-transitions)).

| Theme | Fixed | Left open | Ambiguous | Decisions |
| --- | ---: | ---: | ---: | --- |
| [Entry, do and exit](entry-do-exit.md) | [7](entry-do-exit.md#fixed-requirements) | 1 | 1 | [P31](entry-do-exit.md#p31-do-versus-substate-entry), [P32](entry-do-exit.md#p32-interrupting-a-finite-do) |
| [Hierarchy and completion](hierarchy-completion.md) | [8](hierarchy-completion.md#fixed-requirements) | 0 | 5 | [P23](hierarchy-completion.md#p23-exit-order-across-levels), [P24](hierarchy-completion.md#p24-direct-entry-into-a-nested-state), [P25](hierarchy-completion.md#p25-parent-interruption), [P26](hierarchy-completion.md#p26-composite-without-an-initial-substate), [P27](hierarchy-completion.md#p27-terminal-leaf-without-a-transition) |
| [Parallel regions](parallel-regions.md) | [2](parallel-regions.md#fixed-requirements) | 6 | 1 | [P01](parallel-regions.md#p01-region-entry-order), [P02](parallel-regions.md#p02-region-exit-order), [P03](parallel-regions.md#p03-regions-finishing-together), [P04](parallel-regions.md#p04-finished-region-exits-early), [P05](parallel-regions.md#p05-interleaving-of-region-bodies), [P06](parallel-regions.md#p06-one-event-several-regions), [P42](parallel-regions.md#p42-competing-parallel-departures) |
| [Transition selection](transition-selection.md) | [9](transition-selection.md#fixed-requirements) | 3 | 4 | [P12](transition-selection.md#p12-competing-transitions), [P13](transition-selection.md#p13-parent-versus-child), [P17](transition-selection.md#p17-values-seen-by-a-guard), [P14](transition-selection.md#p14-transitions-without-a-trigger), [P15](transition-selection.md#p15-eventless-selection-and-completion), [P16](transition-selection.md#p16-eventless-cycles), [P18](transition-selection.md#p18-guards-of-non-firing-transitions) |
| [Event dispatch](event-dispatch.md) | [11](event-dispatch.md#fixed-requirements) | 1 | 4 | [P22](event-dispatch.md#p22-event-at-a-state-change), [P19](event-dispatch.md#p19-simultaneous-arrivals), [P20](event-dispatch.md#p20-event-nobody-accepts), [P21](event-dispatch.md#p21-settling-before-the-next-event), [P40](event-dispatch.md#p40-parent-events-held-during-child-settlement) |
| [Timers and change triggers](timers-change-triggers.md) | [7](timers-change-triggers.md#fixed-requirements) | 0 | 2 | [P28](timers-change-triggers.md#p28-timer-lifetime), [P29](timers-change-triggers.md#p29-change-notification) |
| [Sending events](sending-events.md) | [2](sending-events.md#fixed-requirements) | 1 | 1 | [P08](sending-events.md#p08-when-a-sent-event-arrives), [P41](sending-events.md#p41-repeated-sends-on-one-channel) |
| [Actions and data](actions-data.md) | [4](actions-data.md#fixed-requirements) | 4 | 0 | [P30](actions-data.md#p30-statements-without-then), [P33](actions-data.md#p33-conflicting-writes), [P34](actions-data.md#p34-value-between-writes), [P35](actions-data.md#p35-attribute-without-an-initial-value) |
| [Model time](model-time.md) | [5](model-time.md#fixed-requirements) | 2 | 0 | [Time 2](model-time.md#time-2-clock-origin-and-advancement), [Time 3](model-time.md#time-3-duration-of-actions-and-phases) |
| **Total** | **55** | **18** | **18** | **36 decisions** |
