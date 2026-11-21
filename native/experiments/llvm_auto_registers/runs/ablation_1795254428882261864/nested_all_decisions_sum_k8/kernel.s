	.file	"nested.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rdx, %r10
	movq	%rsi, %rcx
	movq	%rdi, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	(%rdx), %rax
	addq	%rsi, %rax
	movq	8(%rdx), %rdx
	movq	16(%r10), %rdi
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	testq	%rsi, %rsi
	je	.LBB0_3
# %bb.1:                                # %for.body.preheader
	leaq	1(%rdi), %rsi
	movq	%rsi, -8(%rsp)                  # 8-byte Spill
	leaq	2(%rdi), %rsi
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	leaq	3(%rdi), %rsi
	movq	%rsi, -24(%rsp)                 # 8-byte Spill
	xorl	%esi, %esi
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movl	%esi, %r8d
	andl	$31, %r8d
	movq	(%r10,%r8,8), %r8
	addq	%rax, %r8
	leaq	(%r8,%r8,2), %r9
	addq	%rcx, %r9
	movq	%rdi, %rcx
	xorq	%rdx, %rcx
	xorq	%r9, %rcx
	movq	%rcx, %r9
	shrq	$7, %r9
	addq	%r8, %r9
	leaq	(%r9,%r9,2), %r8
	addq	%rcx, %r8
	movq	-8(%rsp), %r11                  # 8-byte Reload
	movq	%r11, %rcx
	xorq	%rdx, %rcx
	xorq	%r8, %rcx
	movq	%rcx, %r8
	shrq	$7, %r8
	addq	%r9, %r8
	leaq	(%r8,%r8,2), %r9
	addq	%rcx, %r9
	movq	-16(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rcx
	xorq	%rdx, %rcx
	xorq	%r9, %rcx
	movq	%rcx, %r9
	shrq	$7, %r9
	addq	%r8, %r9
	leaq	(%r9,%r9,2), %r8
	addq	%rcx, %r8
	movq	-24(%rsp), %r9                  # 8-byte Reload
	movq	%r9, %rcx
	xorq	%rdx, %rcx
	xorq	%r8, %rcx
	addq	%rsi, %rdx
	incq	%rsi
	movq	-32(%rsp), %r8                  # 8-byte Reload
	cmpq	%rsi, %r8
	jne	.LBB0_2
.LBB0_3:                                # %for.cond.cleanup
	addq	%rcx, %rdx
	addq	%rax, %rdi
	addq	%rdx, %rdi
	movq	%rdi, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
