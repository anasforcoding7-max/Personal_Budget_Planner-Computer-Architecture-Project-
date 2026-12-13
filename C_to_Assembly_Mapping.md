# C-to-Assembly Mapping (AT&T syntax)

The paired listing in [C_to_Assembly_Mapping_ATT.pdf](C_to_Assembly_Mapping_ATT.pdf) uses the project's complete C functions and their x86-64 assembly from `budget_planner.s`. The assembly is AT&T syntax throughout.

## Reading the assembly

AT&T writes operands as **source, destination**. Registers have `%`, constants have `$`, and memory operands use parentheses for address registers:

```asm
movl    -8(%rbp), %eax       # read a 32-bit local into EAX
addl    %eax, -4(%rbp)       # add EAX to the 32-bit local
cmpl    $2, -8(%rbp)         # compare the local with 2
jle     .L3                  # jump to label .L3 when the comparison allows it
```

The suffix (`b`, `w`, `l`, or `q`) indicates operand width. A C statement can correspond to several assembly instructions; the matching colored outlines in the PDF connect the related blocks.

## Examples from this project

| C construct | Assembly pattern in AT&T syntax |
| --- | --- |
| `total += expenses[i]` | Calculate the indexed address, load the value, then `addl %eax, -4(%rbp)` |
| `balance = income - total` | Load `income`, then `subl -8(%rbp), %eax` and store the result |
| `if (total > income)` | `cmpl` sets condition flags; a conditional jump selects the `if` or `else` block |
| `for (int i = 0; i < 3; i++)` | Initialize the counter, compare it with 2, and use a conditional jump to repeat |
| `expenses[category - 1] += amount` | Adjust the category index, load the array element, add the amount, and store it back |
| `showSummary(...)` | Set up arguments in registers and call the function with `call showSummary` |

`budget_planner.s` is generated with:

```sh
gcc -S -O0 -fno-asynchronous-unwind-tables budget_planner.c -o budget_planner.s
```
