	.file	"memory.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	(%rdx), %rax
	movq	%rax, (%rdx)
	movq	8(%rdx), %rax
	movq	16(%rdx), %rcx
	leaq	(%rax,%rcx,4), %rax
	xorq	%rsi, %rdi
	xorq	24(%rdx), %rdi
	xorq	%rdi, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
