# Personal_Budget_Planner

Computer Architecture project (**Project 10: Personal Budget Planner**) in C and x86-64 assembly.

## Files
- [C_to_Assembly_With_Optimization_Bonus.pdf](C_to_Assembly_With_Optimization_Bonus.pdf) - Steps 2 and Bonus: complete C source, assembly explanation, and optimization comparison.
- [main_Og.s](main_Og.s) - Whole-program assembly generated with `gcc -Og -S budget_planner.c -o main_Og.s`.
- [main_O2.s](main_O2.s) - Whole-program assembly generated with `gcc -O2 -S budget_planner.c -o main_O2.s`.
- [Personal_Budget_Planner_Bonus.zip](Personal_Budget_Planner_Bonus.zip) - Submission archive with source, both optimization builds, and presentation.
- [budget_planner.c](file:///c:/Users/hammde21/Desktop/Personal_Budget_Planner/budget_planner.c) — Step 1: C budget planner using `calcTotal`, `showSummary`, and `main`, `for` / `do-while` loops, and `if-else` / `switch-case`.
- [budget_planner.s](file:///c:/Users/hammde21/Desktop/Personal_Budget_Planner/budget_planner.s) — Generated x86-64 assembly (`gcc -S -masm=intel -O0 -fno-asynchronous-unwind-tables`).
- [C_to_Assembly_Mapping.md](file:///c:/Users/hammde21/Desktop/Personal_Budget_Planner/C_to_Assembly_Mapping.md) — Step 2: General C-to-assembly mapping.

## Compile & Run
```powershell
gcc -Wall -Wextra -std=c11 -O0 budget_planner.c -o budget_planner.exe
.\budget_planner.exe
```
