# Curing oven walkthrough

[Execution profile](README.md)

Why does the oven compute a cycle length of **21 minutes**? Follow the
three decisions in the paper's execution tree. This walkthrough is a
worked example. The Playground does not bundle an executable oven model.

Start in `operating::loading` with `mins = 0`. Deliver each signal once the
[finite work from the previous signal has settled](event-dispatch.md#p21-settling-before-the-next-event).

## 1. Which state accepts DoorOpen?

Both `loading` and its parent `operating` can accept `DoorOpen`.
[Child priority (P13)](transition-selection.md#p13-parent-versus-child)
selects the transition to `loaded`. The same event cannot also trigger
the parent's `interlock` transition to `fault`.

## 2. Which transition handles Start?

Three transitions are enabled. [Declaration order (P12)](transition-selection.md#p12-competing-transitions)
selects `normal` because it comes first. The parent can interrupt
`loaded` under [D3](deviations.md#d3-interrupting-active-substates).
The transition effect sets `mins` to 10 before entering `cure`.

## 3. Which region updates the cycle length first?

The transition effect and both regions update the same enclosing attribute
under [D1](deviations.md#d1-assignment-to-an-enclosing-attribute).
[Region entry order (P01)](parallel-regions.md#p01-region-entry-order)
runs the heater's entry action before the fan's.

| Entry order | First update | Second update | Final `mins` |
| --- | --- | --- | ---: |
| Heater then fan (profile) | 10 × 2 = 20 | 20 + 1 = 21 | **21** |
| Fan then heater (alternative) | 10 + 1 = 11 | 11 × 2 = 22 | **22** |

The test expectation is `mins = 21`. The alternative illustrates why the
order matters. Neither calculation advances model time by the computed duration.
