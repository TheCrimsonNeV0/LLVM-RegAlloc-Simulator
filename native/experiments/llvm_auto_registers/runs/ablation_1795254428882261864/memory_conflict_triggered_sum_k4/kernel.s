	.file	"memory.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rdx, %r8
	movq	%rsi, %rdx
	movq	%rdi, %rcx
	movq	(%r8), %rsi
	movq	%rsi, (%r8)
	movq	8(%r8), %rsi
	movq	16(%r8), %rax
	leaq	(%rsi,%rax,4), %rax
	xorq	%rdx, %rcx
	xorq	24(%r8), %rcx
	xorq	%rcx, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
