# Personal Budget Planner

Computer Architecture project: a C budget planner with x86-64 assembly in AT&T syntax.

## Files

- [C-to-assembly mapping PDF](C_to_Assembly_Mapping_ATT.pdf) — three pages with matching, unfilled colored rectangles around related C and AT&T assembly blocks.
- [C source](budget_planner.c) — `calcTotal`, `showSummary`, and `main`.
- [Base assembly](budget_planner.s) — generated with `gcc -S -O0 -fno-asynchronous-unwind-tables budget_planner.c -o budget_planner.s`.
- [Optimization build at -Og](main_Og.s) — whole program compiled with `gcc -Og -S budget_planner.c -o main_Og.s`.
- [Optimization build at -O2](main_O2.s) — whole program compiled with `gcc -O2 -S budget_planner.c -o main_O2.s`.
- [Register and flag trace](Register_Flag_Trace_Flowchart.md).
- [Project ZIP](Personal_Budget_Planner_Bonus.zip).
- [AT&T mapping notes](C_to_Assembly_Mapping.md).

## Compile and run

```sh
gcc -Wall -Wextra -std=c11 -O0 budget_planner.c -o budget_planner.exe
```
