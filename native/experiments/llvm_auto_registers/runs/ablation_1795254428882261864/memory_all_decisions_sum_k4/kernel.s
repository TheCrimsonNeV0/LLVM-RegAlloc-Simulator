	.file	"memory.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rsi, %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	%rdi, %rcx
	movq	(%rdx), %rax
	movq	%rax, (%rdx)
	movq	8(%rdx), %rsi
	movq	16(%rdx), %rax
	leaq	(%rsi,%rax,4), %rax
	movq	-8(%rsp), %rsi                  # 8-byte Reload
	xorq	%rsi, %rcx
	xorq	24(%rdx), %rcx
	xorq	%rcx, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
