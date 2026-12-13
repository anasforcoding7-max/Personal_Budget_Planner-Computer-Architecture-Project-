	.file	"budget_planner.c"
	.text
	.p2align 4
	.globl	calcTotal
	.def	calcTotal;	.scl	2;	.type	32;	.endef
	.seh_proc	calcTotal
calcTotal:
	.seh_endprologue
	movl	4(%rcx), %eax
	addl	(%rcx), %eax
	addl	8(%rcx), %eax
	ret
	.seh_endproc
	.section .rdata,"dr"
	.align 8
.LC0:
	.ascii "\12Income: %d | Expenses: %d | Balance: %d\12\0"
	.align 8
.LC1:
	.ascii "WARNING: Expenses exceed income by %d!\12\0"
.LC2:
	.ascii "Status: Within income.\0"
	.align 8
.LC3:
	.ascii "Savings Goal (%d): Met for future family expenses!\12\0"
	.align 8
.LC4:
	.ascii "Savings Goal (%d): Short by %d.\12\0"
	.align 8
.LC5:
	.ascii "Category %d: OVER budget (%d / %d)\12\0"
.LC6:
	.ascii "Category %d: OK (%d / %d)\12\0"
	.text
	.p2align 4
	.globl	showSummary
	.def	showSummary;	.scl	2;	.type	32;	.endef
	.seh_proc	showSummary
showSummary:
	pushq	%r13
	.seh_pushreg	%r13
	pushq	%r12
	.seh_pushreg	%r12
	pushq	%rbp
	.seh_pushreg	%rbp
	pushq	%rdi
	.seh_pushreg	%rdi
	pushq	%rsi
	.seh_pushreg	%rsi
	pushq	%rbx
	.seh_pushreg	%rbx
	subq	$40, %rsp
	.seh_stackalloc	40
	.seh_endprologue
	movl	4(%r8), %ebx
	addl	(%r8), %ebx
	addl	8(%r8), %ebx
	movl	%ecx, %r13d
	movl	%ecx, %ebp
	movl	%edx, %r12d
	movq	%r8, %rsi
	subl	%ebx, %r13d
	movq	%r9, %rdi
	movl	%ecx, %edx
	movl	%ebx, %r8d
	movl	%r13d, %r9d
	leaq	.LC0(%rip), %rcx
	call	__mingw_printf
	cmpl	%ebx, %ebp
	jge	.L4
	movl	%ebx, %edx
	leaq	.LC1(%rip), %rcx
	subl	%ebp, %edx
	call	__mingw_printf
.L5:
	cmpl	%r12d, %r13d
	jl	.L6
	movl	%r12d, %edx
	leaq	.LC3(%rip), %rcx
	call	__mingw_printf
.L8:
	movl	$1, %ebx
.L7:
	movl	-4(%rsi,%rbx,4), %r8d
	movl	-4(%rdi,%rbx,4), %r9d
	movl	%ebx, %edx
	cmpl	%r9d, %r8d
	jle	.L9
	leaq	.LC5(%rip), %rcx
	call	__mingw_printf
.L10:
	addq	$1, %rbx
	cmpq	$4, %rbx
	jne	.L7
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L9:
	leaq	.LC6(%rip), %rcx
	call	__mingw_printf
	jmp	.L10
	.p2align 4,,10
	.p2align 3
.L6:
	movl	%r12d, %r8d
	movl	%r12d, %edx
	leaq	.LC4(%rip), %rcx
	subl	%r13d, %r8d
	call	__mingw_printf
	jmp	.L8
	.p2align 4,,10
	.p2align 3
.L4:
	leaq	.LC2(%rip), %rcx
	call	puts
	jmp	.L5
	.seh_endproc
	.section .rdata,"dr"
.LC7:
	.ascii "Monthly income: \0"
.LC8:
	.ascii "%d\0"
	.align 8
.LC9:
	.ascii "Savings goal (future expenses): \0"
	.align 8
.LC10:
	.ascii "Set limits (1=Rent, 2=Groceries, 3=Entertainment):\0"
.LC11:
	.ascii "  Category %d limit: \0"
	.align 8
.LC12:
	.ascii "\12"
	.ascii "1. Add Expense  2. Summary  3. Exit\12Choice: \0"
.LC13:
	.ascii "Category (1-3) and amount: \0"
.LC14:
	.ascii "%d %d\0"
.LC15:
	.ascii "Invalid input.\0"
.LC16:
	.ascii "Goodbye!\0"
.LC17:
	.ascii "Invalid choice.\0"
	.section	.text.startup,"x"
	.p2align 4
	.globl	main
	.def	main;	.scl	2;	.type	32;	.endef
	.seh_proc	main
main:
	pushq	%rdi
	.seh_pushreg	%rdi
	pushq	%rsi
	.seh_pushreg	%rsi
	pushq	%rbx
	.seh_pushreg	%rbx
	subq	$96, %rsp
	.seh_stackalloc	96
	.seh_endprologue
	xorl	%ebx, %ebx
	call	__main
	leaq	.LC7(%rip), %rcx
	movl	$0, 44(%rsp)
	leaq	64(%rsp), %rsi
	movl	$0, 48(%rsp)
	movl	$0, 52(%rsp)
	movq	$0, 64(%rsp)
	movl	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	$0, 88(%rsp)
	call	__mingw_printf
	leaq	44(%rsp), %rdx
	leaq	.LC8(%rip), %rcx
	call	__mingw_scanf
	leaq	.LC9(%rip), %rcx
	call	__mingw_printf
	leaq	48(%rsp), %rdx
	leaq	.LC8(%rip), %rcx
	call	__mingw_scanf
	leaq	.LC10(%rip), %rcx
	call	puts
.L13:
	addl	$1, %ebx
	leaq	.LC11(%rip), %rcx
	movl	%ebx, %edx
	call	__mingw_printf
	movq	%rsi, %rdx
	leaq	.LC8(%rip), %rcx
	addq	$4, %rsi
	call	__mingw_scanf
	cmpl	$3, %ebx
	jne	.L13
	jmp	.L20
	.p2align 4,,10
	.p2align 3
.L24:
	cmpl	$1, %eax
	jne	.L16
	leaq	.LC13(%rip), %rcx
	movl	$0, 56(%rsp)
	movl	$0, 60(%rsp)
	call	__mingw_printf
	leaq	56(%rsp), %rdx
	leaq	60(%rsp), %r8
	leaq	.LC14(%rip), %rcx
	call	__mingw_scanf
	movl	56(%rsp), %eax
	subl	$1, %eax
	cmpl	$2, %eax
	ja	.L17
	movl	60(%rsp), %edx
	testl	%edx, %edx
	jle	.L17
	cltq
	addl	%edx, 80(%rsp,%rax,4)
	.p2align 4
	.p2align 3
.L19:
	cmpl	$3, 52(%rsp)
	je	.L23
.L20:
	leaq	.LC12(%rip), %rcx
	call	__mingw_printf
	leaq	52(%rsp), %rdx
	leaq	.LC8(%rip), %rcx
	call	__mingw_scanf
	movl	52(%rsp), %eax
	cmpl	$2, %eax
	je	.L14
	cmpl	$3, %eax
	jne	.L24
	leaq	.LC16(%rip), %rcx
	call	puts
	cmpl	$3, 52(%rsp)
	jne	.L20
.L23:
	xorl	%eax, %eax
	addq	$96, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.L14:
	movl	48(%rsp), %edx
	movl	44(%rsp), %ecx
	leaq	64(%rsp), %r9
	leaq	80(%rsp), %r8
	call	showSummary
	jmp	.L19
	.p2align 4,,10
	.p2align 3
.L16:
	leaq	.LC17(%rip), %rcx
	call	puts
	jmp	.L19
	.p2align 4,,10
	.p2align 3
.L17:
	leaq	.LC15(%rip), %rcx
	call	puts
	jmp	.L19
	.seh_endproc
	.def	__main;	.scl	2;	.type	32;	.endef
	.ident	"GCC: (Rev13, Built by MSYS2 project) 15.2.0"
	.def	puts;	.scl	2;	.type	32;	.endef
