# Step 2 — From C to x86-64 Assembly

## The big idea

Assembly is the CPU's short instruction list. The compiler translates each C task into one or more small steps. These examples come from this project's `budget_planner.s` file.

| In the C program | Assembly you will see | In plain English |
|---|---|---|
| `total = 0;` | `mov ... , 0` | Put zero into the total's storage. |
| `total += expenses[i];` | `mov`, `lea`, `add` | Find `expenses[i]`, read it, and add it to total. |
| `income - total` | `sub` | Subtract expenses from income. |
| `i++` | `add ..., 1` | Increase the loop counter by one. |
| `if (a > b)` | `cmp a, b` then a jump | Compare the values and jump to the matching path. |
| `for (i = 0; i < 3; i++)` | `cmp`, `jle`, `add`, backward `jmp` | Test the counter, run the loop body, then repeat. |
| `switch (choice)` | `cmp` and `je` / `jg` | Check the choice and jump to its case. |
| `printf(...)` | `call __mingw_printf` | Run the print function. |
| `return total;` | `mov eax, ...` then `ret` | Put the answer in `EAX` and return. |

These are patterns, not a strict one-to-one translation. One C line may need several assembly instructions.

## Example: adding the three expenses

C:

```c
for (int i = 0; i < 3; i++) {
    total += expenses[i];
}
```

Assembly, simplified from `calcTotal`:

```asm
mov total, 0       ; start at zero
mov i, 0           ; start at the first item
cmp i, 2           ; are we at the last index?
jle loop_body     ; if i <= 2, process an expense
...                ; loop body adds expenses[i] to total
add i, 1           ; move to the next item
jmp condition      ; check again
```

The real assembly uses memory addresses and extra instructions to locate `expenses[i]`. Each `int` takes 4 bytes, so the index is multiplied by 4 to find the right item. `lea` helps calculate that address; `mov` reads the value from it.

## How the program makes decisions

`cmp a, b` sets CPU flags as if it calculated `a - b`. A following jump uses those flags to choose what happens next.

| Assembly jump | Meaning here |
|---|---|
| `je` | Jump if equal |
| `jne` | Jump if not equal |
| `jg` / `jle` | Jump if greater / less than or equal |
| `jl` / `jge` | Jump if less / greater than or equal |

For example, the category check compares an expense with its limit. If the expense is greater, the program prints **OVER budget**; otherwise it prints **OK**.

## A few register names

Registers are tiny, fast storage locations inside the processor. In this Windows x64 assembly, `RCX`, `RDX`, `R8`, and `R9` carry the first four function arguments. `RAX` is commonly used for calculations; integer results are returned in `EAX`. The assembly also stores longer-lived values, such as the running total, in the function's stack frame.

`DWORD` means 32-bit data, like a C `int`. `QWORD` means 64-bit data, like a pointer. The exact instructions can vary with compiler settings, but these patterns show how the C ideas appear in this assembly.

