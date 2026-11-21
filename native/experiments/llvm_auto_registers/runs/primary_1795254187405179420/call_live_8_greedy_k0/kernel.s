	.file	"call_live_8.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r13
	.cfi_def_cfa_offset 40
	pushq	%r12
	.cfi_def_cfa_offset 48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	subq	$24, %rsp
	.cfi_def_cfa_offset 80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	leaq	(%rsi,%rsi,2), %r12
	leaq	(%rsi,%r12,4), %rcx
	addq	(%rdx), %r12
	leaq	(%rsi,%rsi,4), %rax
	movq	8(%rdx), %r13
	addq	%rax, %r13
	leaq	(,%rsi,8), %rbp
	addq	16(%rdx), %rbp
	subq	%rsi, %rbp
	leaq	(%rsi,%rsi,8), %r14
	addq	24(%rdx), %r14
	leaq	(%rsi,%rax,2), %rbx
	addq	32(%rdx), %rbx
	addq	40(%rdx), %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	leaq	(%rax,%rax,2), %rax
	addq	48(%rdx), %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	%rsi, %r15
	shlq	$4, %r15
	addq	%rsi, %r15
	addq	56(%rdx), %r15
	addq	%rsi, %rdi
	callq	helper@PLT
	leaq	(%r12,%r12,4), %rcx
	leaq	(,%r13,8), %rdx
	subq	%r13, %rdx
	xorq	%rcx, %rdx
	leaq	(,%rbp,8), %rcx
	addq	%rbp, %rcx
	leaq	(%r14,%r14,4), %rsi
	leaq	(%r14,%rsi,2), %rsi
	xorq	%rcx, %rsi
	xorq	%rdx, %rsi
	leaq	(%rbx,%rbx,2), %rcx
	leaq	(%rbx,%rcx,4), %rcx
	movq	8(%rsp), %rdx                   # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rsi, %rdx
	movq	16(%rsp), %rsi                  # 8-byte Reload
	movq	%rsi, %rcx
	shlq	$4, %rcx
	addq	%rsi, %rcx
	leaq	(%r15,%r15,8), %rsi
	leaq	(%r15,%rsi,2), %rsi
	xorq	%rcx, %rax
	xorq	%rsi, %rax
	xorq	%rdx, %rax
	addq	$24, %rsp
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%r12
	.cfi_def_cfa_offset 40
	popq	%r13
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
