# x86-64, AT&T syntax.   Build: gcc -no-pie budget.s -o budget
        .section .rodata
pInc:   .string "Monthly income: "
pGoal:  .string "Savings goal (future expenses): "
pSet:   .string "Set limits (1=Rent, 2=Groceries, 3=Entertainment):"
pLim:   .string "  Category %d limit: "
pMenu:  .string "\n1. Add Expense  2. Summary  3. Exit\nChoice: "
pCat:   .string "Category (1-3): "
pAmt:   .string "Amount: "
fNum:   .string "%d"
fSkip:  .string "%*s"
fHead:  .string "\nIncome: %d | Expenses: %d | Balance: %d\n"
fWarn:  .string "WARNING: Expenses exceed income by %d!\n"
fIn:    .string "Status: Within income.\n"
fShort: .string "Savings Goal (%d): Short by %d.\n"
fMet:   .string "Savings Goal (%d): Met for future family expenses!\n"
fRow:   .string "Category %d: %s (%d / %d)\n"
sOver:  .string "OVER budget"
sOk:    .string "OK"
eIn:    .string "Invalid input."
eCh:    .string "Invalid choice."
sBye:   .string "Goodbye!"

        .bss
        .align 8
cat:      .zero 4               # cat and amt are adjacent (8 bytes)
amt:      .zero 4
limits:   .zero 12              # int limits[3]
expenses: .zero 12              # int expenses[3]
income:   .zero 4
goal:     .zero 4
choice:   .zero 4

        .text
        .globl  main

# say(fmt, ...) : printf with %al = 0
say:    xorl    %eax, %eax
        jmp     printf

# ask(fmt, n, ptr): print and retry until an integer is read
ask:    pushq   %rbx
        pushq   %r12
        pushq   %r13            # preserve prompt, value, and destination
        movq    %rdi, %rbx
        movl    %esi, %r12d
        movq    %rdx, %r13
.Lask_prompt:
        movq    %rbx, %rdi
        movl    %r12d, %esi
        call    say
        movl    $fNum, %edi
        movq    %r13, %rsi
        xorl    %eax, %eax
        call    scanf
        cmpl    $1, %eax
        je      .Lask_done
        testl   %eax, %eax
        js      .Lask_eof       # scanf returned EOF
        movl    $eIn, %edi
        call    puts
        movl    $fSkip, %edi    # discard the nonnumeric token
        xorl    %eax, %eax
        call    scanf
        jmp     .Lask_prompt
.Lask_eof:
        movl    $sBye, %edi
        call    puts
        xorl    %edi, %edi
        call    exit
.Lask_done:
        popq    %r13
        popq    %r12
        popq    %rbx
        ret

# print_category(i): print one category's expense and limit
print_category:
        movl    %edi, %eax              # index
        movl    expenses(,%rax,4), %ecx
        movl    limits(,%rax,4), %r8d
        movl    $sOk, %edx
        movl    $sOver, %eax
        cmpl    %r8d, %ecx
        cmovg   %eax, %edx              # if expenses[i] > limits[i]
        leal    1(%rdi), %esi
        movl    $fRow, %edi
        subq    $8, %rsp                # align stack before calling say
        call    say
        addq    $8, %rsp
        ret

summary:
        pushq   %rbx
        movl    expenses, %edx          # total
        addl    expenses+4, %edx
        addl    expenses+8, %edx
        movl    income, %esi
        movl    %esi, %ebx
        subl    %edx, %ebx              # ebx = balance
        movl    %ebx, %ecx
        movl    $fHead, %edi
        call    say

        movl    %ebx, %esi
        negl    %esi                    # esi = -balance
        movl    $fIn, %edi
        movl    $fWarn, %eax
        cmovg   %eax, %edi              # if balance < 0
        call    say

        movl    goal, %esi
        movl    %esi, %edx
        subl    %ebx, %edx              # edx = goal - balance
        movl    $fMet, %edi
        movl    $fShort, %eax
        cmovg   %eax, %edi              # if goal > balance
        call    say

        xorl    %ebx, %ebx              # i = 0
.Lrow:  movl    %ebx, %edi              # print_category(i)
        call    print_category
        incl    %ebx
        cmpl    $3, %ebx
        jl      .Lrow
        popq    %rbx
        ret

main:
        pushq   %rbx                    # holds i, aligns stack
        movl    $pInc, %edi
        movl    $income, %edx
        call    ask
        movl    $pGoal, %edi
        movl    $goal, %edx
        call    ask
        movl    $pSet, %edi
        call    puts

        xorl    %ebx, %ebx              # i = 0
.Llim:  movl    $pLim, %edi
        leal    1(%rbx), %esi
        leal    limits(,%rbx,4), %edx   # &limits[i]
        call    ask
        incl    %ebx
        cmpl    $3, %ebx
        jl      .Llim

.Lmenu: movl    $pMenu, %edi
        movl    $choice, %edx
        call    ask
        cmpl    $1, choice              # switch (choice)
        je      .Ladd
        cmpl    $2, choice
        je      .Lsum
        cmpl    $3, choice
        je      .Lbye
        movl    $eCh, %edi              # default
        jmp     .Lputs

.Lsum:  call    summary                 # case 2
        jmp     .Lmenu

.Ladd:  movq    $0, cat                 # case 1: cat = amt = 0
        movl    $pCat, %edi
        movl    $cat, %edx
        call    ask
        movl    $pAmt, %edi
        movl    $amt, %edx
        call    ask
        movl    cat, %eax
        decl    %eax
        cmpl    $2, %eax
        ja      .Lbad                   # unsigned: cat < 1 or cat > 3
        movl    amt, %edx
        testl   %edx, %edx
        jle     .Lbad
        addl    %edx, expenses(,%rax,4)
        jmp     .Lmenu

.Lbad:  movl    $eIn, %edi
.Lputs: call    puts
        jmp     .Lmenu

.Lbye:  movl    $sBye, %edi             # case 3
        call    puts
        xorl    %eax, %eax
        popq    %rbx
        ret

        .section .note.GNU-stack,"",@progbits
