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
	movq	%rdx, %rcx
	movq	%rsi, %rax
	leaq	(%rsi,%rsi,2), %r12
	leaq	(%rsi,%r12,4), %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	addq	(%rcx), %r12
	movq	%rdi, %rdx
	leaq	(%rsi,%rsi,4), %rsi
	movq	8(%rcx), %rbp
	addq	%rsi, %rbp
	leaq	(,%rax,8), %rbx
	addq	16(%rcx), %rbx
	subq	%rax, %rbx
	leaq	(%rax,%rax,8), %r14
	addq	24(%rcx), %r14
	leaq	(%rax,%rsi,2), %r13
	addq	32(%rcx), %r13
	movq	16(%rsp), %rdi                  # 8-byte Reload
	addq	40(%rcx), %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rsi                   # 8-byte Reload
	addq	48(%rcx), %rsi
	movq	%rsi, 8(%rsp)                   # 8-byte Spill
	movq	%rax, %r15
	shlq	$4, %r15
	addq	%rax, %r15
	addq	56(%rcx), %r15
	addq	%rax, %rdx
	movq	%rdx, %rdi
	callq	helper@PLT
	leaq	(%r12,%r12,4), %rcx
	leaq	(,%rbp,8), %rdx
	subq	%rbp, %rdx
	xorq	%rcx, %rdx
	leaq	(%rbx,%rbx,8), %rcx
	leaq	(%r14,%r14,4), %rsi
	leaq	(%r14,%rsi,2), %rsi
	xorq	%rcx, %rsi
	xorq	%rdx, %rsi
	leaq	(,%r13,2), %rcx
	addq	%r13, %rcx
	leaq	(%r13,%rcx,4), %rcx
	movq	16(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rsi, %rdx
	movq	8(%rsp), %rsi                   # 8-byte Reload
	movq	%rsi, %rcx
	shlq	$4, %rcx
	movq	8(%rsp), %rsi                   # 8-byte Reload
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
