	.file	"budget_planner.c"
	.text
	.globl	calcTotal
	.def	calcTotal;	.scl	2;	.type	32;	.endef
calcTotal:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$16, %rsp
	movq	%rcx, 16(%rbp)
	movl	$0, -4(%rbp)
	movl	$0, -8(%rbp)
	jmp	.L2
.L3:
	movl	-8(%rbp), %eax
	cltq
	leaq	0(,%rax,4), %rdx
	movq	16(%rbp), %rax
	addq	%rdx, %rax
	movl	(%rax), %eax
	addl	%eax, -4(%rbp)
	addl	$1, -8(%rbp)
.L2:
	cmpl	$2, -8(%rbp)
	jle	.L3
	movl	-4(%rbp), %eax
	leave
	ret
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
	.globl	showSummary
	.def	showSummary;	.scl	2;	.type	32;	.endef
showSummary:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$48, %rsp
	movl	%ecx, 16(%rbp)
	movl	%edx, 24(%rbp)
	movq	%r8, 32(%rbp)
	movq	%r9, 40(%rbp)
	movq	32(%rbp), %rax
	movq	%rax, %rcx
	call	calcTotal
	movl	%eax, -8(%rbp)
	movl	16(%rbp), %eax
	subl	-8(%rbp), %eax
	movl	%eax, -12(%rbp)
	movl	-12(%rbp), %r8d
	movl	-8(%rbp), %edx
	movl	16(%rbp), %eax
	leaq	.LC0(%rip), %rcx
	movl	%r8d, %r9d
	movl	%edx, %r8d
	movl	%eax, %edx
	call	__mingw_printf
	movl	-8(%rbp), %eax
	cmpl	16(%rbp), %eax
	jle	.L6
	movl	-8(%rbp), %eax
	subl	16(%rbp), %eax
	leaq	.LC1(%rip), %rcx
	movl	%eax, %edx
	call	__mingw_printf
	jmp	.L7
.L6:
	leaq	.LC2(%rip), %rax
	movq	%rax, %rcx
	call	puts
.L7:
	movl	-12(%rbp), %eax
	cmpl	24(%rbp), %eax
	jl	.L8
	movl	24(%rbp), %eax
	leaq	.LC3(%rip), %rcx
	movl	%eax, %edx
	call	__mingw_printf
	jmp	.L9
.L8:
	movl	24(%rbp), %eax
	subl	-12(%rbp), %eax
	movl	%eax, %edx
	movl	24(%rbp), %eax
	leaq	.LC4(%rip), %rcx
	movl	%edx, %r8d
	movl	%eax, %edx
	call	__mingw_printf
.L9:
	movl	$0, -4(%rbp)
	jmp	.L10
.L13:
	movl	-4(%rbp), %eax
	cltq
	leaq	0(,%rax,4), %rdx
	movq	32(%rbp), %rax
	addq	%rdx, %rax
	movl	(%rax), %edx
	movl	-4(%rbp), %eax
	cltq
	leaq	0(,%rax,4), %rcx
	movq	40(%rbp), %rax
	addq	%rcx, %rax
	movl	(%rax), %eax
	cmpl	%eax, %edx
	jle	.L11
	movl	-4(%rbp), %eax
	cltq
	leaq	0(,%rax,4), %rdx
	movq	40(%rbp), %rax
	addq	%rdx, %rax
	movl	(%rax), %r8d
	movl	-4(%rbp), %eax
	cltq
	leaq	0(,%rax,4), %rdx
	movq	32(%rbp), %rax
	addq	%rdx, %rax
	movl	(%rax), %ecx
	movl	-4(%rbp), %eax
	leal	1(%rax), %edx
	leaq	.LC5(%rip), %rax
	movl	%r8d, %r9d
	movl	%ecx, %r8d
	movq	%rax, %rcx
	call	__mingw_printf
	jmp	.L12
.L11:
	movl	-4(%rbp), %eax
	cltq
	leaq	0(,%rax,4), %rdx
	movq	40(%rbp), %rax
	addq	%rdx, %rax
	movl	(%rax), %r8d
	movl	-4(%rbp), %eax
	cltq
	leaq	0(,%rax,4), %rdx
	movq	32(%rbp), %rax
	addq	%rdx, %rax
	movl	(%rax), %ecx
	movl	-4(%rbp), %eax
	leal	1(%rax), %edx
	leaq	.LC6(%rip), %rax
	movl	%r8d, %r9d
	movl	%ecx, %r8d
	movq	%rax, %rcx
	call	__mingw_printf
.L12:
	addl	$1, -4(%rbp)
.L10:
	cmpl	$2, -4(%rbp)
	jle	.L13
	nop
	nop
	leave
	ret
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
	.text
	.globl	main
	.def	main;	.scl	2;	.type	32;	.endef
main:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$80, %rsp
	call	__main
	movl	$0, -8(%rbp)
	movl	$0, -12(%rbp)
	movl	$0, -16(%rbp)
	movl	$0, -28(%rbp)
	movl	$0, -24(%rbp)
	movl	$0, -20(%rbp)
	movl	$0, -40(%rbp)
	movl	$0, -36(%rbp)
	movl	$0, -32(%rbp)
	leaq	.LC7(%rip), %rax
	movq	%rax, %rcx
	call	__mingw_printf
	leaq	-8(%rbp), %rax
	leaq	.LC8(%rip), %rcx
	movq	%rax, %rdx
	call	__mingw_scanf
	leaq	.LC9(%rip), %rax
	movq	%rax, %rcx
	call	__mingw_printf
	leaq	-12(%rbp), %rax
	leaq	.LC8(%rip), %rcx
	movq	%rax, %rdx
	call	__mingw_scanf
	leaq	.LC10(%rip), %rax
	movq	%rax, %rcx
	call	puts
	movl	$0, -4(%rbp)
	jmp	.L15
.L16:
	movl	-4(%rbp), %eax
	leal	1(%rax), %edx
	leaq	.LC11(%rip), %rax
	movq	%rax, %rcx
	call	__mingw_printf
	leaq	-28(%rbp), %rax
	movl	-4(%rbp), %edx
	movslq	%edx, %rdx
	salq	$2, %rdx
	addq	%rax, %rdx
	leaq	.LC8(%rip), %rax
	movq	%rax, %rcx
	call	__mingw_scanf
	addl	$1, -4(%rbp)
.L15:
	cmpl	$2, -4(%rbp)
	jle	.L16
.L24:
	leaq	.LC12(%rip), %rax
	movq	%rax, %rcx
	call	__mingw_printf
	leaq	-16(%rbp), %rax
	leaq	.LC8(%rip), %rcx
	movq	%rax, %rdx
	call	__mingw_scanf
	movl	-16(%rbp), %eax
	cmpl	$3, %eax
	je	.L17
	cmpl	$3, %eax
	jg	.L18
	cmpl	$1, %eax
	je	.L19
	cmpl	$2, %eax
	je	.L20
	jmp	.L18
.L19:
	movl	$0, -44(%rbp)
	movl	$0, -48(%rbp)
	leaq	.LC13(%rip), %rax
	movq	%rax, %rcx
	call	__mingw_printf
	leaq	-48(%rbp), %rdx
	leaq	-44(%rbp), %rax
	leaq	.LC14(%rip), %rcx
	movq	%rdx, %r8
	movq	%rax, %rdx
	call	__mingw_scanf
	movl	-44(%rbp), %eax
	testl	%eax, %eax
	jle	.L21
	movl	-44(%rbp), %eax
	cmpl	$3, %eax
	jg	.L21
	movl	-48(%rbp), %eax
	testl	%eax, %eax
	jle	.L21
	movl	-44(%rbp), %eax
	subl	$1, %eax
	cltq
	movl	-40(%rbp,%rax,4), %edx
	movl	-48(%rbp), %eax
	movl	-44(%rbp), %ecx
	subl	$1, %ecx
	addl	%eax, %edx
	movslq	%ecx, %rax
	movl	%edx, -40(%rbp,%rax,4)
	jmp	.L23
.L21:
	leaq	.LC15(%rip), %rax
	movq	%rax, %rcx
	call	puts
	jmp	.L23
.L20:
	movl	-12(%rbp), %edx
	movl	-8(%rbp), %eax
	leaq	-28(%rbp), %r8
	leaq	-40(%rbp), %rcx
	movq	%r8, %r9
	movq	%rcx, %r8
	movl	%eax, %ecx
	call	showSummary
	jmp	.L23
.L17:
	leaq	.LC16(%rip), %rax
	movq	%rax, %rcx
	call	puts
	jmp	.L23
.L18:
	leaq	.LC17(%rip), %rax
	movq	%rax, %rcx
	call	puts
.L23:
	movl	-16(%rbp), %eax
	cmpl	$3, %eax
	jne	.L24
	movl	$0, %eax
	leave
	ret
	.def	__main;	.scl	2;	.type	32;	.endef
	.ident	"GCC: (Rev13, Built by MSYS2 project) 15.2.0"
	.def	puts;	.scl	2;	.type	32;	.endef
