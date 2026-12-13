# Step 3: IDA-Style Control Flow & Register/Flag Trace

This document overlays the x86-64 assembly control-flow graph (CFG) of [`budget_planner.s`](budget_planner.s) with live **register values** and **CPU status flags** (`ZF`, `SF`, `CF`, `OF`) using an **IDA Pro Graph View** layout:

- **One box = One Basic Block** (exact assembly labels and instructions).
- **Edge colors (IDA Pro convention):**
  - **Green:** Conditional jump **Taken**
  - **Red:** Conditional jump **Not Taken / Fallthrough**
  - **Blue:** **Unconditional** jump (`jmp`) or sequential loop fallthrough
- **Overlay footer inside each box:** Snapshot of active registers and `RFLAGS` (`ZF`, `SF`, `CF`, `OF`) during the sample trace.

---

## 1. Sample Execution Scenario Used for Trace

| Input / Action | Values | Resulting Memory State |
| :--- | :--- | :--- |
| **Setup (`main`)** | `income = 3000`, `goal = 500`, `limits = {1200, 600, 300}` | `-8[rbp]=3000`, `-12[rbp]=500`, `-28[rbp]={1200,600,300}` |
| **Menu Pass 1** | `choice = 1`, `category = 2`, `amount = 450` | `expenses = {0, 450, 0}` (`-40[rbp]={0,450,0}`) |
| **Menu Pass 2** | `choice = 2` → `showSummary(3000, 500, expenses, limits)` | `calcTotal` returns `EAX = 450`; `balance = 2550` |
| **Menu Pass 3** | `choice = 3` → Exit | Prints `Goodbye!`; `main` returns `EAX = 0` |

### x86-64 Flag Reference (`cmp A, B` computes `A - B`; `test A, A` computes `A & A`)
| Flag | Meaning | Set to `1` when... |
| :--- | :--- | :--- |
| **`ZF`** (Zero Flag) | Result is zero | `A == B` (for `cmp`) or `A == 0` (for `test`) |
| **`SF`** (Sign Flag) | MSB (sign bit) of result | Result is negative (bit 31 = `1`) |
| **`CF`** (Carry Flag) | Unsigned borrow / carry | Unsigned `A < B` in `cmp A, B` (`0` after `test`) |
| **`OF`** (Overflow Flag) | Signed arithmetic overflow | Signed result out of 32-bit range (`0` here; `0` after `test`) |

> **Branch conditions used:** `jle` (`ZF=1 or SF≠OF`), `jl` (`SF≠OF`), `jg` (`ZF=0 and SF=OF`), `je` (`ZF=1`), `jne` (`ZF=0`).

---

## 2. Program Call Graph Overview

```mermaid
flowchart LR
    classDef fn fill:#1e293b,stroke:#38bdf8,color:#f8fafc,stroke-width:2px;

    MAIN["<b>main</b><br/>Setup + do-while Menu<br/>RBP-frame: 80 bytes"]:::fn
    SHOW["<b>showSummary</b><br/>ECX=3000, EDX=500<br/>R8=&amp;expenses, R9=&amp;limits"]:::fn
    CALC["<b>calcTotal</b><br/>RCX=&amp;expenses<br/>Returns EAX=450"]:::fn

    MAIN -->|"choice == 2 (call)"| SHOW
    SHOW -->|"total = calcTotal(expenses)"| CALC
    CALC -->|"ret (EAX = 450)"| SHOW
    SHOW -->|"ret (void)"| MAIN

    linkStyle 0 stroke:#3b82f6,stroke-width:2px;
    linkStyle 1 stroke:#3b82f6,stroke-width:2px;
    linkStyle 2 stroke:#22c55e,stroke-width:2px;
    linkStyle 3 stroke:#22c55e,stroke-width:2px;
```

---

## 3. `calcTotal(int expenses[])` — IDA CFG & Register/Flag Overlay

Trace during **Menu Pass 2** (`expenses = {0, 450, 0}`):

```mermaid
flowchart TD
    classDef blk fill:#1e293b,stroke:#64748b,color:#f8fafc,stroke-width:1.5px;
    classDef retblk fill:#1e293b,stroke:#a855f7,color:#f8fafc,stroke-width:2px;

    CT0["<b>calcTotal: (lines 6-13)</b> — Prologue &amp; Init<br/><code>push rbp; mov rbp, rsp; sub rsp, 16</code><br/><code>mov QWORD PTR 16[rbp], rcx</code><br/><code>mov DWORD PTR -4[rbp], 0</code> (total=0)<br/><code>mov DWORD PTR -8[rbp], 0</code> (i=0)<br/><code>jmp .L2</code><br/>───────────────<br/><b>Regs:</b> RCX=&amp;expenses | total=0, i=0<br/><b>Flags:</b> unchanged by mov/jmp"]:::blk

    CT2["<b>.L2: (lines 23-25)</b> — Loop Condition (i &lt;= 2)<br/><code>cmp DWORD PTR -8[rbp], 2</code><br/><code>jle .L3</code><br/>───────────────<br/><b>i=0:</b> cmp 0,2 → ZF=0, SF=1, CF=1, OF=0 (Taken)<br/><b>i=2:</b> cmp 2,2 → ZF=1, SF=0, CF=0, OF=0 (Taken)<br/><b>i=3:</b> cmp 3,2 → ZF=0, SF=0, CF=0, OF=0 (Exit)"]:::blk

    CT3["<b>.L3: (lines 14-22)</b> — Accumulate &amp; i++<br/><code>mov eax, DWORD PTR -8[rbp]; cdqe</code><br/><code>lea rdx, 0[0+rax*4]</code><br/><code>mov rax, QWORD PTR 16[rbp]; add rax, rdx</code><br/><code>mov eax, DWORD PTR [rax]</code><br/><code>add DWORD PTR -4[rbp], eax</code><br/><code>add DWORD PTR -8[rbp], 1</code><br/>───────────────<br/><b>i=1:</b> RAX=&amp;exp[1], RDX=4, EAX=450 → total=450, i=2<br/><b>Flags (add i):</b> ZF=0, SF=0, CF=0, OF=0"]:::blk

    CT_RET["<b>.L2_ret: (lines 26-28)</b> — Epilogue<br/><code>mov eax, DWORD PTR -4[rbp]</code><br/><code>leave; ret</code><br/>───────────────<br/><b>Regs:</b> EAX = 450 (return total)<br/><b>Flags:</b> ZF=0, SF=0, CF=0, OF=0"]:::retblk

    CT0 -->|jmp .L2| CT2
    CT2 -->|"jle Taken (ZF=1 or SF!=OF)"| CT3
    CT3 -->|fallthrough| CT2
    CT2 -->|"Not Taken (ZF=0 and SF=OF)"| CT_RET

    linkStyle 0 stroke:#3b82f6,stroke-width:2px;
    linkStyle 1 stroke:#22c55e,stroke-width:2px;
    linkStyle 2 stroke:#3b82f6,stroke-width:2px;
    linkStyle 3 stroke:#ef4444,stroke-width:2px;
```

### `calcTotal` Step-by-Step Iteration Trace (`expenses = {0, 450, 0}`)

| Step | Label / Line | Key Instruction | `EAX` / `RAX` | `RDX` | `total` (`-4[rbp]`) | `i` (`-8[rbp]`) | `ZF` | `SF` | `CF` | `OF` | Branch Outcome |
| :---: | :--- | :--- | :---: | :---: | :---: | :---: | :-: | :-: | :-: | :-: | :--- |
| 1 | `calcTotal` (10–13) | Init `total=0`, `i=0`, `jmp .L2` | — | — | `0` | `0` | — | — | — | — | Jump `.L2` |
| 2 | `.L2` (24–25) | `cmp 0, 2` / `jle .L3` | — | — | `0` | `0` | `0` | `1` | `1` | `0` | **Taken** (`SF≠OF`) |
| 3 | `.L3` (15–22) | `total += exp[0] (0)`, `i++` | `0` | `0` | `0` | `1` | `0` | `0` | `0` | `0` | Fallthrough `.L2` |
| 4 | `.L2` (24–25) | `cmp 1, 2` / `jle .L3` | `0` | `0` | `0` | `1` | `0` | `1` | `1` | `0` | **Taken** (`SF≠OF`) |
| 5 | `.L3` (15–22) | `total += exp[1] (450)`, `i++` | `450` | `4` | `450` | `2` | `0` | `0` | `0` | `0` | Fallthrough `.L2` |
| 6 | `.L2` (24–25) | `cmp 2, 2` / `jle .L3` | `450` | `4` | `450` | `2` | `1` | `0` | `0` | `0` | **Taken** (`ZF=1`) |
| 7 | `.L3` (15–22) | `total += exp[2] (0)`, `i++` | `0` | `8` | `450` | `3` | `0` | `0` | `0` | `0` | Fallthrough `.L2` |
| 8 | `.L2` (24–25) | `cmp 3, 2` / `jle .L3` | `0` | `8` | `450` | `3` | `0` | `0` | `0` | `0` | **Not Taken** |
| 9 | Exit (26–28) | `mov eax, -4[rbp]; leave; ret` | `450` | `8` | `450` | `3` | `0` | `0` | `0` | `0` | Return `450` |

---

## 4. `showSummary(...)` — IDA CFG & Register/Flag Overlay

Trace during **Menu Pass 2** (`income=3000`, `goal=500`, `expenses={0,450,0}`, `limits={1200,600,300}`):

```mermaid
flowchart TD
    classDef blk fill:#1e293b,stroke:#64748b,color:#f8fafc,stroke-width:1.5px;
    classDef active fill:#0f172a,stroke:#22c55e,color:#f8fafc,stroke-width:2px;
    classDef retblk fill:#1e293b,stroke:#a855f7,color:#f8fafc,stroke-width:2px;

    S0["<b>showSummary: (lines 52-77)</b> — Calc &amp; Income Check<br/><code>call calcTotal</code> → <code>-8[rbp]=450</code> (total)<br/><code>sub eax, -8[rbp]</code> → <code>-12[rbp]=2550</code> (balance)<br/><code>call __mingw_printf(.LC0, 3000, 450, 2550)</code><br/><code>cmp eax, DWORD PTR 16[rbp]</code> (450 vs 3000)<br/><code>jle .L6</code><br/>───────────────<br/><b>Regs:</b> EAX=450, EDX=3000, R8D=450, R9D=2550<br/><b>Flags (cmp 450,3000):</b> ZF=0, SF=1, CF=1, OF=0"]:::active

    S_WARN["<b>if_over_inc: (lines 78-83)</b> — Not Executed<br/><code>sub eax, 16[rbp]</code> (total - income)<br/><code>call __mingw_printf(.LC1); jmp .L7</code>"]:::blk

    S6["<b>.L6: (lines 84-88)</b> — Within Income<br/><code>lea rax, .LC2[rip]; mov rcx, rax; call puts</code><br/>───────────────<br/><b>Regs:</b> RCX=&amp;.LC2 (Status: Within income.)"]:::active

    S7["<b>.L7: (lines 89-91)</b> — Goal Check<br/><code>mov eax, DWORD PTR -12[rbp]</code> (2550)<br/><code>cmp eax, DWORD PTR 24[rbp]</code> (2550 vs 500)<br/><code>jl .L8</code><br/>───────────────<br/><b>Regs:</b> EAX=2550, 24[rbp]=500<br/><b>Flags (cmp 2550,500):</b> ZF=0, SF=0, CF=0, OF=0"]:::active

    S_MET["<b>goal_met: (lines 92-96)</b> — Goal Met<br/><code>mov edx, 500; lea rcx, .LC3[rip]</code><br/><code>call __mingw_printf; jmp .L9</code><br/>───────────────<br/><b>Regs:</b> EDX=500, RCX=&amp;.LC3"]:::active

    S8["<b>.L8: (lines 97-105)</b> — Not Executed<br/><code>sub eax, -12[rbp]</code> (goal - balance)<br/><code>call __mingw_printf(.LC4)</code>"]:::blk

    S9["<b>.L9: (lines 106-108)</b> — Category Loop Init<br/><code>mov DWORD PTR -4[rbp], 0</code> (i=0)<br/><code>jmp .L10</code>"]:::active

    S10["<b>.L10: (lines 166-168)</b> — Loop Test (i &lt;= 2)<br/><code>cmp DWORD PTR -4[rbp], 2</code><br/><code>jle .L13</code><br/>───────────────<br/><b>i=0,1:</b> ZF=0, SF=1, CF=1, OF=0 (Taken)<br/><b>i=2:</b> ZF=1, SF=0, CF=0, OF=0 (Taken)<br/><b>i=3:</b> ZF=0, SF=0, CF=0, OF=0 (Exit)"]:::active

    S13["<b>.L13: (lines 109-123)</b> — Compare exp[i] vs lim[i]<br/><code>edx = expenses[i]; eax = limits[i]</code><br/><code>cmp edx, eax; jle .L11</code><br/>───────────────<br/><b>i=0:</b> cmp 0,1200 → ZF=0, SF=1, CF=1, OF=0<br/><b>i=1:</b> cmp 450,600 → ZF=0, SF=1, CF=1, OF=0<br/><b>i=2:</b> cmp 0,300 → ZF=0, SF=1, CF=1, OF=0"]:::active

    S_OV["<b>cat_over: (lines 124-143)</b> — Not Executed<br/><code>call __mingw_printf(.LC5); jmp .L12</code>"]:::blk

    S11["<b>.L11: (lines 144-163)</b> — Category OK<br/><code>call __mingw_printf(.LC6, i+1, exp[i], lim[i])</code><br/>───────────────<br/><b>i=1:</b> EDX=2, R8D=450, R9D=600, RCX=&amp;.LC6"]:::active

    S12["<b>.L12: (lines 164-165)</b> — i++<br/><code>add DWORD PTR -4[rbp], 1</code><br/>───────────────<br/><b>Flags:</b> ZF=0, SF=0, CF=0, OF=0"]:::active

    S_RET["<b>showSummary_ret: (lines 169-172)</b><br/><code>nop; nop; leave; ret</code>"]:::retblk

    S0 -->|"jle Taken (SF!=OF)"| S6
    S0 -->|"Not Taken"| S_WARN
    S_WARN -->|jmp .L7| S7
    S6 -->|fallthrough| S7
    S7 -->|"jl Not Taken (SF=OF)"| S_MET
    S7 -->|"jl Taken"| S8
    S_MET -->|jmp .L9| S9
    S8 -->|fallthrough| S9
    S9 -->|jmp .L10| S10
    S10 -->|"jle Taken (i=0,1,2)"| S13
    S10 -->|"Not Taken (i=3)"| S_RET
    S13 -->|"jle Taken (exp&lt;=lim)"| S11
    S13 -->|"Not Taken"| S_OV
    S_OV -->|jmp .L12| S12
    S11 -->|fallthrough| S12
    S12 -->|fallthrough| S10

    linkStyle 0 stroke:#22c55e,stroke-width:2px;
    linkStyle 1 stroke:#ef4444,stroke-width:2px;
    linkStyle 2 stroke:#3b82f6,stroke-width:2px;
    linkStyle 3 stroke:#3b82f6,stroke-width:2px;
    linkStyle 4 stroke:#ef4444,stroke-width:2px;
    linkStyle 5 stroke:#22c55e,stroke-width:2px;
    linkStyle 6 stroke:#3b82f6,stroke-width:2px;
    linkStyle 7 stroke:#3b82f6,stroke-width:2px;
    linkStyle 8 stroke:#3b82f6,stroke-width:2px;
    linkStyle 9 stroke:#22c55e,stroke-width:2px;
    linkStyle 10 stroke:#ef4444,stroke-width:2px;
    linkStyle 11 stroke:#22c55e,stroke-width:2px;
    linkStyle 12 stroke:#ef4444,stroke-width:2px;
    linkStyle 13 stroke:#3b82f6,stroke-width:2px;
    linkStyle 14 stroke:#3b82f6,stroke-width:2px;
    linkStyle 15 stroke:#3b82f6,stroke-width:2px;
```

### `showSummary` Key Execution Trace

| Step | Label / Line | Operation | Key Registers | `ZF` | `SF` | `CF` | `OF` | Path Taken |
| :---: | :--- | :--- | :--- | :-: | :-: | :-: | :-: | :--- |
| 1 | `showSummary` (62–66) | `balance = 3000 - 450` | `EAX=2550`, `total=450` | `0` | `0` | `0` | `0` | Sequential |
| 2 | `showSummary` (76–77) | `cmp 450, 3000` / `jle .L6` | `EAX=450`, `16[rbp]=3000` | `0` | `1` | `1` | `0` | **Taken → `.L6`** |
| 3 | `.L7` (90–91) | `cmp 2550, 500` / `jl .L8` | `EAX=2550`, `24[rbp]=500` | `0` | `0` | `0` | `0` | **Not Taken** (Goal Met) |
| 4 | `.L10 → .L13 → .L11` (`i=0`) | `cmp 0, 1200` / `jle .L11` | `EDX=0`, `EAX=1200` | `0` | `1` | `1` | `0` | **Taken → `.L11`** (Cat 1 OK) |
| 5 | `.L10 → .L13 → .L11` (`i=1`) | `cmp 450, 600` / `jle .L11` | `EDX=450`, `EAX=600` | `0` | `1` | `1` | `0` | **Taken → `.L11`** (Cat 2 OK) |
| 6 | `.L10 → .L13 → .L11` (`i=2`) | `cmp 0, 300` / `jle .L11` | `EDX=0`, `EAX=300` | `0` | `1` | `1` | `0` | **Taken → `.L11`** (Cat 3 OK) |
| 7 | `.L10` (`i=3`, line 167) | `cmp 3, 2` / `jle .L13` | `i=3` | `0` | `0` | `0` | `0` | **Not Taken** → `ret` |

---

## 5. `main()` — IDA CFG & Register/Flag Overlay

Trace across **Setup (`limits={1200,600,300}`) → Pass 1 (`choice=1`) → Pass 2 (`choice=2`) → Pass 3 (`choice=3`)**:

```mermaid
flowchart TD
    classDef blk fill:#1e293b,stroke:#64748b,color:#f8fafc,stroke-width:1.5px;
    classDef active fill:#0f172a,stroke:#22c55e,color:#f8fafc,stroke-width:2px;
    classDef retblk fill:#1e293b,stroke:#a855f7,color:#f8fafc,stroke-width:2px;

    M0["<b>main: (lines 203-235)</b> — Setup &amp; Prompts<br/>Zero locals; scanf income=3000, goal=500<br/><code>mov DWORD PTR -4[rbp], 0</code> (i=0); <code>jmp .L15</code><br/>───────────────<br/><b>Mem:</b> -8[rbp]=3000, -12[rbp]=500, i=0"]:::active

    M15["<b>.L15: (lines 251-253)</b> — Limits Loop Test<br/><code>cmp DWORD PTR -4[rbp], 2; jle .L16</code><br/>───────────────<br/><b>i=0,1:</b> ZF=0, SF=1, CF=1, OF=0 (Taken)<br/><b>i=2:</b> ZF=1, SF=0, CF=0, OF=0 (Taken)<br/><b>i=3:</b> ZF=0, SF=0, CF=0, OF=0 (Exit)"]:::active

    M16["<b>.L16: (lines 236-250)</b> — Read limits[i]<br/><code>scanf(&quot;%d&quot;, &amp;limits[i]); i++</code><br/>───────────────<br/><b>Regs:</b> RDX=-28[rbp]+i*4 | <b>i++ Flags:</b> ZF=0,SF=0,CF=0,OF=0"]:::active

    M24["<b>.L24: (lines 254-271)</b> — Menu &amp; Switch Dispatch<br/><code>scanf(&quot;%d&quot;, &amp;choice)</code>; <code>eax = -16[rbp]</code><br/><code>cmp eax, 3; je .L17; jg .L18</code><br/><code>cmp eax, 1; je .L19; cmp eax, 2; je .L20; jmp .L18</code><br/>───────────────<br/><b>Pass 1 (EAX=1):</b> cmp 1,1 → ZF=1 (→ .L19)<br/><b>Pass 2 (EAX=2):</b> cmp 2,2 → ZF=1 (→ .L20)<br/><b>Pass 3 (EAX=3):</b> cmp 3,3 → ZF=1 (→ .L17)"]:::active

    M19["<b>.L19: (lines 272-292)</b> — Case 1 Validate<br/>Read category=2 (-44[rbp]), amount=450 (-48[rbp])<br/><code>test 2,2; jle .L21</code> (ZF=0,SF=0,CF=0,OF=0)<br/><code>cmp 2,3; jg .L21</code> (ZF=0,SF=1,CF=1,OF=0)<br/><code>test 450,450; jle .L21</code> (ZF=0,SF=0,CF=0,OF=0)"]:::active

    M19_OK["<b>case1_add: (lines 293-303)</b> — Update Expense<br/><code>sub eax, 1</code> (2-1=1) → <code>expenses[1] += 450</code><br/><code>jmp .L23</code><br/>───────────────<br/><b>Regs:</b> EAX=450, EDX=450, RCX=1<br/><b>Flags (add 0,450):</b> ZF=0, SF=0, CF=0, OF=0"]:::active

    M21["<b>.L21: (lines 304-308)</b> — Not Executed<br/><code>puts(.LC15); jmp .L23</code>"]:::blk

    M20["<b>.L20: (lines 309-318)</b> — Case 2 Call<br/><code>ECX=3000, EDX=500, R8=&amp;expenses, R9=&amp;limits</code><br/><code>call showSummary; jmp .L23</code>"]:::active

    M17["<b>.L17: (lines 319-323)</b> — Case 3 Exit Msg<br/><code>puts(.LC16 Goodbye!); jmp .L23</code>"]:::active

    M18["<b>.L18: (lines 324-327)</b> — Not Executed<br/><code>puts(.LC17 Invalid choice.)</code>"]:::blk

    M23["<b>.L23: (lines 328-331)</b> — do-while Check<br/><code>mov eax, DWORD PTR -16[rbp]</code><br/><code>cmp eax, 3; jne .L24</code><br/>───────────────<br/><b>Pass 1 (1 vs 3):</b> ZF=0, SF=1, CF=1, OF=0 (Loop)<br/><b>Pass 2 (2 vs 3):</b> ZF=0, SF=1, CF=1, OF=0 (Loop)<br/><b>Pass 3 (3 vs 3):</b> ZF=1, SF=0, CF=0, OF=0 (Exit)"]:::active

    M_RET["<b>main_ret: (lines 332-334)</b> — Program Exit<br/><code>mov eax, 0; leave; ret</code><br/>───────────────<br/><b>Regs:</b> EAX = 0 (exit code)"]:::retblk

    M0 -->|jmp .L15| M15
    M15 -->|"jle Taken (i=0,1,2)"| M16
    M16 -->|fallthrough| M15
    M15 -->|"Not Taken (i=3)"| M24
    M24 -->|"je .L19 (choice=1)"| M19
    M24 -->|"je .L20 (choice=2)"| M20
    M24 -->|"je .L17 (choice=3)"| M17
    M24 -->|"jg/jmp .L18 (default)"| M18
    M19 -->|"All checks pass"| M19_OK
    M19 -->|"jle/jg Taken"| M21
    M19_OK -->|jmp .L23| M23
    M21 -->|jmp .L23| M23
    M20 -->|jmp .L23| M23
    M17 -->|jmp .L23| M23
    M18 -->|fallthrough| M23
    M23 -->|"jne Taken (choice!=3)"| M24
    M23 -->|"Not Taken (choice==3)"| M_RET

    linkStyle 0 stroke:#3b82f6,stroke-width:2px;
    linkStyle 1 stroke:#22c55e,stroke-width:2px;
    linkStyle 2 stroke:#3b82f6,stroke-width:2px;
    linkStyle 3 stroke:#ef4444,stroke-width:2px;
    linkStyle 4 stroke:#22c55e,stroke-width:2px;
    linkStyle 5 stroke:#22c55e,stroke-width:2px;
    linkStyle 6 stroke:#22c55e,stroke-width:2px;
    linkStyle 7 stroke:#ef4444,stroke-width:2px;
    linkStyle 8 stroke:#ef4444,stroke-width:2px;
    linkStyle 9 stroke:#22c55e,stroke-width:2px;
    linkStyle 10 stroke:#3b82f6,stroke-width:2px;
    linkStyle 11 stroke:#3b82f6,stroke-width:2px;
    linkStyle 12 stroke:#3b82f6,stroke-width:2px;
    linkStyle 13 stroke:#3b82f6,stroke-width:2px;
    linkStyle 14 stroke:#3b82f6,stroke-width:2px;
    linkStyle 15 stroke:#22c55e,stroke-width:2px;
    linkStyle 16 stroke:#ef4444,stroke-width:2px;
```

### `main` Menu & Dispatch Trace Summary

| Pass | `choice` (`-16[rbp]`) | Dispatch Comparison | `ZF` | `SF` | `CF` | `OF` | Action Executed | Bottom Check (`cmp choice, 3`) |
| :---: | :---: | :--- | :-: | :-: | :-: | :-: | :--- | :--- |
| **1** | `1` | `cmp 1, 1` (`je .L19`) | `1` | `0` | `0` | `0` | `.L19`: `expenses[1] += 450` (`450`) | `cmp 1, 3` → `ZF=0, SF=1, CF=1, OF=0` → **Loop** |
| **2** | `2` | `cmp 2, 2` (`je .L20`) | `1` | `0` | `0` | `0` | `.L20`: `showSummary(3000, 500, ...)` | `cmp 2, 3` → `ZF=0, SF=1, CF=1, OF=0` → **Loop** |
| **3** | `3` | `cmp 3, 3` (`je .L17`) | `1` | `0` | `0` | `0` | `.L17`: `puts("Goodbye!")` | `cmp 3, 3` → `ZF=1, SF=0, CF=0, OF=0` → **Exit (`EAX=0`)** |
