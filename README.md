# Personal Budget Planner

Computer Architecture project: a C budget planner with x86-64 assembly mapping and optimization builds.

## Submission files

- [C and assembly mapping](C_to_Assembly_Mapping_Rectangles.pdf) — three pages, one for each function; matching, unfilled colored rectangles connect C statements to assembly instructions.
- [Optimization build at -Og](main_Og.s) — whole program compiled with `gcc -Og -S budget_planner.c -o main_Og.s`.
- [Optimization build at -O2](main_O2.s) — whole program compiled with `gcc -O2 -S budget_planner.c -o main_O2.s`.
- [Base assembly](budget_planner.s) — generated with `gcc -S -masm=intel -O0 -fno-asynchronous-unwind-tables budget_planner.c -o budget_planner.s`.
- [Register and flag trace](Register_Flag_Trace_Flowchart.md).
- [Project ZIP](Personal_Budget_Planner_Bonus.zip).

## Source and notes

- [C source](budget_planner.c) — uses `calcTotal`, `showSummary`, and `main`.
- [General mapping notes](C_to_Assembly_Mapping.md).
- [PDF generator](make_annotated_mapping.py).

## Compile and run

```powershell
gcc -Wall -Wextra -std=c11 -O0 budget_planner.c -o budget_planner.exe
.\budget_planner.exe
```
