	.file	"memory.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rdx, %rax
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	movq	(%rax), %rsi
	movq	%rsi, (%rax)
	movq	8(%rax), %rsi
	movq	16(%rax), %rdi
	leaq	(%rsi,%rdi,4), %rsi
	xorq	%rcx, %rdx
	xorq	24(%rax), %rdx
	xorq	%rdx, %rsi
	movq	%rsi, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
