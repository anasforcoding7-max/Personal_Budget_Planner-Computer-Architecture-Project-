	.file	"budget_planner.c"
	.text
	.globl	calcTotal
	.def	calcTotal;	.scl	2;	.type	32;	.endef
	.seh_proc	calcTotal
calcTotal:
	.seh_endprologue
	movl	$0, %eax
	movl	$0, %edx
	jmp	.L2
	.p2align 4
.L3:
	movslq	%eax, %r8
	addl	(%rcx,%r8,4), %edx
	addl	$1, %eax
.L2:
	cmpl	$2, %eax
	jle	.L3
	movl	%edx, %eax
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
	movl	%ecx, %ebp
	movl	%edx, %r12d
	movq	%r8, %rsi
	movq	%r9, %rdi
	movq	%r8, %rcx
	call	calcTotal
	movl	%eax, %ebx
	movl	%ebp, %r13d
	subl	%eax, %r13d
	movl	%r13d, %r9d
	movl	%eax, %r8d
	movl	%ebp, %edx
	leaq	.LC0(%rip), %rcx
	call	__mingw_printf
	cmpl	%ebp, %ebx
	jle	.L5
	movl	%ebx, %edx
	subl	%ebp, %edx
	leaq	.LC1(%rip), %rcx
	call	__mingw_printf
.L6:
	cmpl	%r12d, %r13d
	jl	.L7
	movl	%r12d, %edx
	leaq	.LC3(%rip), %rcx
	call	__mingw_printf
.L8:
	movl	$0, %ebx
	jmp	.L11
.L5:
	leaq	.LC2(%rip), %rcx
	call	puts
	jmp	.L6
.L7:
	movl	%r12d, %r8d
	subl	%r13d, %r8d
	movl	%r12d, %edx
	leaq	.LC4(%rip), %rcx
	call	__mingw_printf
	jmp	.L8
.L9:
	leal	1(%rbx), %edx
	leaq	.LC6(%rip), %rcx
	call	__mingw_printf
.L10:
	addl	$1, %ebx
.L11:
	cmpl	$2, %ebx
	jg	.L13
	movslq	%ebx, %rax
	movl	(%rsi,%rax,4), %r8d
	movl	(%rdi,%rax,4), %r9d
	cmpl	%r9d, %r8d
	jle	.L9
	leal	1(%rbx), %edx
	leaq	.LC5(%rip), %rcx
	call	__mingw_printf
	jmp	.L10
.L13:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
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
	.text
	.globl	main
	.def	main;	.scl	2;	.type	32;	.endef
	.seh_proc	main
main:
	pushq	%rsi
	.seh_pushreg	%rsi
	pushq	%rbx
	.seh_pushreg	%rbx
	subq	$88, %rsp
	.seh_stackalloc	88
	.seh_endprologue
	call	__main
	movl	$0, 76(%rsp)
	movl	$0, 72(%rsp)
	movl	$0, 68(%rsp)
	movl	$0, 56(%rsp)
	movl	$0, 60(%rsp)
	movl	$0, 64(%rsp)
	movl	$0, 44(%rsp)
	movl	$0, 48(%rsp)
	movl	$0, 52(%rsp)
	leaq	.LC7(%rip), %rcx
	call	__mingw_printf
	leaq	76(%rsp), %rdx
	leaq	.LC8(%rip), %rbx
	movq	%rbx, %rcx
	call	__mingw_scanf
	leaq	.LC9(%rip), %rcx
	call	__mingw_printf
	leaq	72(%rsp), %rdx
	movq	%rbx, %rcx
	call	__mingw_scanf
	leaq	.LC10(%rip), %rcx
	call	puts
	movl	$0, %ebx
	jmp	.L15
.L16:
	leal	1(%rbx), %esi
	movl	%esi, %edx
	leaq	.LC11(%rip), %rcx
	call	__mingw_printf
	movslq	%ebx, %rbx
	leaq	56(%rsp,%rbx,4), %rdx
	leaq	.LC8(%rip), %rcx
	call	__mingw_scanf
	movl	%esi, %ebx
.L15:
	cmpl	$2, %ebx
	jle	.L16
	jmp	.L23
.L20:
	leaq	.LC15(%rip), %rcx
	call	puts
	jmp	.L22
.L17:
	leaq	56(%rsp), %r9
	leaq	44(%rsp), %r8
	movl	72(%rsp), %edx
	movl	76(%rsp), %ecx
	call	showSummary
.L22:
	cmpl	$3, 68(%rsp)
	je	.L24
.L23:
	leaq	.LC12(%rip), %rcx
	call	__mingw_printf
	leaq	68(%rsp), %rdx
	leaq	.LC8(%rip), %rcx
	call	__mingw_scanf
	movl	68(%rsp), %eax
	cmpl	$2, %eax
	je	.L17
	cmpl	$3, %eax
	je	.L18
	cmpl	$1, %eax
	jne	.L19
	movl	$0, 36(%rsp)
	movl	$0, 40(%rsp)
	leaq	.LC13(%rip), %rcx
	call	__mingw_printf
	leaq	36(%rsp), %rdx
	leaq	40(%rsp), %r8
	leaq	.LC14(%rip), %rcx
	call	__mingw_scanf
	movl	36(%rsp), %eax
	leal	-1(%rax), %edx
	cmpl	$2, %edx
	ja	.L20
	movl	40(%rsp), %edx
	testl	%edx, %edx
	jle	.L20
	subl	$1, %eax
	cltq
	addl	%edx, 44(%rsp,%rax,4)
	jmp	.L22
.L18:
	leaq	.LC16(%rip), %rcx
	call	puts
	jmp	.L22
.L19:
	leaq	.LC17(%rip), %rcx
	call	puts
	jmp	.L22
.L24:
	movl	$0, %eax
	addq	$88, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.seh_endproc
	.def	__main;	.scl	2;	.type	32;	.endef
	.ident	"GCC: (Rev13, Built by MSYS2 project) 15.2.0"
	.def	puts;	.scl	2;	.type	32;	.endef
