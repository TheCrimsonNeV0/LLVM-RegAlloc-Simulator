	.file	"chain.c"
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
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	addq	(%rax), %rcx
	movq	8(%rax), %rax
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%rax,%rax,4), %rax
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	addq	%rcx, %rax
	addq	$7, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
