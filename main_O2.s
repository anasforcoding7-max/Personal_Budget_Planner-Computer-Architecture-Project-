	.file	"budget.c"
	.text
	.section .rdata,"dr"
.LC0:
	.ascii "%d\0"
.LC1:
	.ascii "Goodbye!\0"
.LC2:
	.ascii "Invalid input.\0"
.LC3:
	.ascii "%*s\0"
	.text
	.p2align 4
	.globl	ask
	.def	ask;	.scl	2;	.type	32;	.endef
	.seh_proc	ask
ask:
	pushq	%rdi
	.seh_pushreg	%rdi
	pushq	%rsi
	.seh_pushreg	%rsi
	pushq	%rbx
	.seh_pushreg	%rbx
	subq	$32, %rsp
	.seh_stackalloc	32
	.seh_endprologue
	movq	%rcx, %rdi
	movl	%edx, %esi
	movq	%r8, %rbx
	.p2align 4
	.p2align 3
.L4:
	movl	%esi, %edx
	movq	%rdi, %rcx
	call	__mingw_printf
	movq	%rbx, %rdx
	leaq	.LC0(%rip), %rcx
	call	__mingw_scanf
	cmpl	$-1, %eax
	je	.L7
	cmpl	$1, %eax
	jne	.L8
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	ret
	.p2align 4,,10
	.p2align 3
.L8:
	leaq	.LC2(%rip), %rcx
	call	puts
	leaq	.LC3(%rip), %rcx
	call	__mingw_scanf
	jmp	.L4
	.p2align 4,,10
	.p2align 3
.L7:
	leaq	.LC1(%rip), %rcx
	call	puts
	xorl	%ecx, %ecx
	call	exit
	nop
	.seh_endproc
	.section .rdata,"dr"
.LC4:
	.ascii "OVER budget\0"
.LC5:
	.ascii "OK\0"
.LC6:
	.ascii "Category %d: %s (%d / %d)\12\0"
	.text
	.p2align 4
	.globl	print_category
	.def	print_category;	.scl	2;	.type	32;	.endef
	.seh_proc	print_category
print_category:
	subq	$56, %rsp
	.seh_stackalloc	56
	.seh_endprologue
	leaq	expenses(%rip), %r8
	leaq	limits(%rip), %rax
	movslq	%ecx, %rdx
	movl	(%r8,%rdx,4), %r9d
	movl	(%rax,%rdx,4), %eax
	leaq	.LC5(%rip), %r8
	leaq	.LC4(%rip), %rdx
	cmpl	%r9d, %eax
	movl	%eax, 32(%rsp)
	cmovl	%rdx, %r8
	leal	1(%rcx), %edx
	leaq	.LC6(%rip), %rcx
	call	__mingw_printf
	nop
	addq	$56, %rsp
	ret
	.seh_endproc
	.section .rdata,"dr"
	.align 8
.LC7:
	.ascii "WARNING: Expenses exceed income by %d!\12\0"
.LC8:
	.ascii "Status: Within income.\12\0"
	.align 8
.LC9:
	.ascii "Savings Goal (%d): Short by %d.\12\0"
	.align 8
.LC10:
	.ascii "Savings Goal (%d): Met for future family expenses!\12\0"
	.align 8
.LC11:
	.ascii "\12Income: %d | Expenses: %d | Balance: %d\12\0"
	.text
	.p2align 4
	.globl	summary
	.def	summary;	.scl	2;	.type	32;	.endef
	.seh_proc	summary
summary:
	pushq	%rbp
	.seh_pushreg	%rbp
	pushq	%rdi
	.seh_pushreg	%rdi
	pushq	%rsi
	.seh_pushreg	%rsi
	pushq	%rbx
	.seh_pushreg	%rbx
	subq	$56, %rsp
	.seh_stackalloc	56
	.seh_endprologue
	movl	income(%rip), %edi
	movl	4+expenses(%rip), %ebx
	leaq	.LC11(%rip), %rcx
	addl	expenses(%rip), %ebx
	addl	8+expenses(%rip), %ebx
	leaq	-4+limits(%rip), %rbp
	movl	%edi, %esi
	movl	%ebx, %r8d
	movl	%edi, %edx
	subl	%ebx, %esi
	movl	%esi, %r9d
	call	__mingw_printf
	movl	%ebx, %edx
	leaq	.LC7(%rip), %rax
	leaq	.LC8(%rip), %rcx
	subl	%edi, %edx
	testl	%esi, %esi
	leaq	-4+expenses(%rip), %rdi
	movl	$1, %ebx
	cmovs	%rax, %rcx
	call	__mingw_printf
	movl	goal(%rip), %edx
	leaq	.LC9(%rip), %rax
	leaq	.LC10(%rip), %rcx
	cmpl	%esi, %edx
	movl	%edx, %r8d
	cmovg	%rax, %rcx
	subl	%esi, %r8d
	leaq	.LC4(%rip), %rsi
	call	__mingw_printf
.L16:
	movl	0(%rbp,%rbx,4), %eax
	movl	(%rdi,%rbx,4), %r9d
	leaq	.LC5(%rip), %r8
	movl	%ebx, %edx
	leaq	.LC6(%rip), %rcx
	cmpl	%r9d, %eax
	movl	%eax, 32(%rsp)
	cmovl	%rsi, %r8
	addq	$1, %rbx
	call	__mingw_printf
	cmpq	$4, %rbx
	jne	.L16
	addq	$56, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.seh_endproc
	.section .rdata,"dr"
.LC12:
	.ascii "Monthly income: \0"
	.align 8
.LC13:
	.ascii "Savings goal (future expenses): \0"
	.align 8
.LC14:
	.ascii "Set limits (1=Rent, 2=Groceries, 3=Entertainment):\0"
.LC15:
	.ascii "  Category %d limit: \0"
	.align 8
.LC16:
	.ascii "\12"
	.ascii "1. Add Expense  2. Summary  3. Exit\12Choice: \0"
.LC17:
	.ascii "Category (1-3): \0"
.LC18:
	.ascii "Amount: \0"
.LC19:
	.ascii "Invalid choice.\0"
	.section	.text.startup,"x"
	.p2align 4
	.globl	main
	.def	main;	.scl	2;	.type	32;	.endef
	.seh_proc	main
main:
	pushq	%rsi
	.seh_pushreg	%rsi
	pushq	%rbx
	.seh_pushreg	%rbx
	subq	$40, %rsp
	.seh_stackalloc	40
	.seh_endprologue
	leaq	limits(%rip), %rsi
	xorl	%ebx, %ebx
	call	__main
	leaq	income(%rip), %r8
	xorl	%edx, %edx
	leaq	.LC12(%rip), %rcx
	call	ask
	leaq	goal(%rip), %r8
	xorl	%edx, %edx
	leaq	.LC13(%rip), %rcx
	call	ask
	leaq	.LC14(%rip), %rcx
	call	puts
.L22:
	addl	$1, %ebx
	movq	%rsi, %r8
	leaq	.LC15(%rip), %rcx
	addq	$4, %rsi
	movl	%ebx, %edx
	call	ask
	cmpl	$3, %ebx
	jne	.L22
	jmp	.L28
	.p2align 4,,10
	.p2align 3
.L32:
	cmpl	$1, %eax
	jne	.L25
	leaq	cat(%rip), %r8
	xorl	%edx, %edx
	leaq	.LC17(%rip), %rcx
	movl	$0, amt(%rip)
	movl	$0, cat(%rip)
	call	ask
	leaq	amt(%rip), %r8
	xorl	%edx, %edx
	leaq	.LC18(%rip), %rcx
	call	ask
	movl	cat(%rip), %eax
	subl	$1, %eax
	cmpl	$2, %eax
	ja	.L26
	movl	amt(%rip), %edx
	testl	%edx, %edx
	jle	.L26
	leaq	expenses(%rip), %rcx
	cltq
	addl	%edx, (%rcx,%rax,4)
	.p2align 4
	.p2align 3
.L27:
	cmpl	$3, choice(%rip)
	je	.L31
.L28:
	leaq	choice(%rip), %r8
	xorl	%edx, %edx
	leaq	.LC16(%rip), %rcx
	call	ask
	movl	choice(%rip), %eax
	cmpl	$2, %eax
	je	.L23
	cmpl	$3, %eax
	jne	.L32
	leaq	.LC1(%rip), %rcx
	call	puts
	cmpl	$3, choice(%rip)
	jne	.L28
.L31:
	xorl	%eax, %eax
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	ret
	.p2align 4,,10
	.p2align 3
.L23:
	call	summary
	jmp	.L27
	.p2align 4,,10
	.p2align 3
.L25:
	leaq	.LC19(%rip), %rcx
	call	puts
	jmp	.L27
	.p2align 4,,10
	.p2align 3
.L26:
	leaq	.LC2(%rip), %rcx
	call	puts
	jmp	.L27
	.seh_endproc
	.globl	amt
	.bss
	.align 4
amt:
	.space 4
	.globl	cat
	.align 4
cat:
	.space 4
	.globl	choice
	.align 4
choice:
	.space 4
	.globl	goal
	.align 4
goal:
	.space 4
	.globl	income
	.align 4
income:
	.space 4
	.globl	expenses
	.align 8
expenses:
	.space 12
	.globl	limits
	.align 8
limits:
	.space 12
	.def	__main;	.scl	2;	.type	32;	.endef
	.ident	"GCC: (Rev13, Built by MSYS2 project) 15.2.0"
	.def	puts;	.scl	2;	.type	32;	.endef
	.def	exit;	.scl	2;	.type	32;	.endef
