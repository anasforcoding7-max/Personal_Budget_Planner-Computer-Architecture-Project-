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
	.globl	ask
	.def	ask;	.scl	2;	.type	32;	.endef
	.seh_proc	ask
ask:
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
	movq	%rcx, %rbp
	movl	%edx, %edi
	movq	%r8, %rsi
	jmp	.L4
.L6:
	leaq	.LC1(%rip), %rcx
	call	puts
	movl	$0, %ecx
	call	exit
.L3:
	cmpl	$1, %ebx
	je	.L5
.L4:
	movl	%edi, %edx
	movq	%rbp, %rcx
	call	__mingw_printf
	movq	%rsi, %rdx
	leaq	.LC0(%rip), %rcx
	call	__mingw_scanf
	movl	%eax, %ebx
	cmpl	$-1, %eax
	je	.L6
	cmpl	$1, %eax
	je	.L3
	leaq	.LC2(%rip), %rcx
	call	puts
	leaq	.LC3(%rip), %rcx
	call	__mingw_scanf
	jmp	.L3
.L5:
	addq	$40, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	ret
	.seh_endproc
	.section .rdata,"dr"
.LC4:
	.ascii "OVER budget\0"
.LC5:
	.ascii "OK\0"
.LC6:
	.ascii "Category %d: %s (%d / %d)\12\0"
	.text
	.globl	print_category
	.def	print_category;	.scl	2;	.type	32;	.endef
	.seh_proc	print_category
print_category:
	subq	$56, %rsp
	.seh_stackalloc	56
	.seh_endprologue
	movslq	%ecx, %rdx
	leaq	limits(%rip), %rax
	movl	(%rax,%rdx,4), %eax
	leaq	expenses(%rip), %r8
	movl	(%r8,%rdx,4), %r9d
	cmpl	%r9d, %eax
	jge	.L9
	leaq	.LC4(%rip), %r8
.L8:
	leal	1(%rcx), %edx
	movl	%eax, 32(%rsp)
	leaq	.LC6(%rip), %rcx
	call	__mingw_printf
	nop
	addq	$56, %rsp
	ret
.L9:
	leaq	.LC5(%rip), %r8
	jmp	.L8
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
	.globl	summary
	.def	summary;	.scl	2;	.type	32;	.endef
	.seh_proc	summary
summary:
	pushq	%rdi
	.seh_pushreg	%rdi
	pushq	%rsi
	.seh_pushreg	%rsi
	pushq	%rbx
	.seh_pushreg	%rbx
	subq	$32, %rsp
	.seh_stackalloc	32
	.seh_endprologue
	movl	4+expenses(%rip), %ebx
	addl	expenses(%rip), %ebx
	addl	8+expenses(%rip), %ebx
	movl	income(%rip), %edi
	movl	%edi, %esi
	subl	%ebx, %esi
	movl	%esi, %r9d
	movl	%ebx, %r8d
	movl	%edi, %edx
	leaq	.LC11(%rip), %rcx
	call	__mingw_printf
	movl	%ebx, %edx
	subl	%edi, %edx
	testl	%esi, %esi
	js	.L17
	leaq	.LC8(%rip), %rcx
.L11:
	call	__mingw_printf
	movl	goal(%rip), %edx
	movl	%edx, %r8d
	subl	%esi, %r8d
	cmpl	%esi, %edx
	jle	.L16
	leaq	.LC9(%rip), %rcx
.L12:
	call	__mingw_printf
	movl	$0, %ebx
	jmp	.L13
.L17:
	leaq	.LC7(%rip), %rcx
	jmp	.L11
.L16:
	leaq	.LC10(%rip), %rcx
	jmp	.L12
.L14:
	movl	%ebx, %ecx
	call	print_category
	addl	$1, %ebx
.L13:
	cmpl	$2, %ebx
	jle	.L14
	addq	$32, %rsp
	popq	%rbx
	popq	%rsi
	popq	%rdi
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
	.text
	.globl	main
	.def	main;	.scl	2;	.type	32;	.endef
	.seh_proc	main
main:
	pushq	%rbx
	.seh_pushreg	%rbx
	subq	$32, %rsp
	.seh_stackalloc	32
	.seh_endprologue
	call	__main
	leaq	income(%rip), %r8
	movl	$0, %edx
	leaq	.LC12(%rip), %rcx
	call	ask
	leaq	goal(%rip), %r8
	movl	$0, %edx
	leaq	.LC13(%rip), %rcx
	call	ask
	leaq	.LC14(%rip), %rcx
	call	puts
	movl	$0, %ebx
	jmp	.L19
.L20:
	movslq	%ebx, %rdx
	addl	$1, %ebx
	leaq	limits(%rip), %rax
	leaq	(%rax,%rdx,4), %r8
	movl	%ebx, %edx
	leaq	.LC15(%rip), %rcx
	call	ask
.L19:
	cmpl	$2, %ebx
	jle	.L20
	jmp	.L26
.L24:
	leaq	.LC2(%rip), %rcx
	call	puts
	jmp	.L25
.L21:
	call	summary
.L25:
	cmpl	$3, choice(%rip)
	je	.L27
.L26:
	leaq	choice(%rip), %r8
	movl	$0, %edx
	leaq	.LC16(%rip), %rcx
	call	ask
	movl	choice(%rip), %eax
	cmpl	$2, %eax
	je	.L21
	cmpl	$3, %eax
	je	.L22
	cmpl	$1, %eax
	jne	.L23
	movl	$0, amt(%rip)
	movl	$0, cat(%rip)
	leaq	cat(%rip), %r8
	movl	$0, %edx
	leaq	.LC17(%rip), %rcx
	call	ask
	leaq	amt(%rip), %r8
	movl	$0, %edx
	leaq	.LC18(%rip), %rcx
	call	ask
	movl	cat(%rip), %eax
	leal	-1(%rax), %edx
	cmpl	$2, %edx
	ja	.L24
	movl	amt(%rip), %edx
	testl	%edx, %edx
	jle	.L24
	subl	$1, %eax
	leaq	expenses(%rip), %rcx
	cltq
	addl	%edx, (%rcx,%rax,4)
	jmp	.L25
.L22:
	leaq	.LC1(%rip), %rcx
	call	puts
	jmp	.L25
.L23:
	leaq	.LC19(%rip), %rcx
	call	puts
	jmp	.L25
.L27:
	movl	$0, %eax
	addq	$32, %rsp
	popq	%rbx
	ret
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
