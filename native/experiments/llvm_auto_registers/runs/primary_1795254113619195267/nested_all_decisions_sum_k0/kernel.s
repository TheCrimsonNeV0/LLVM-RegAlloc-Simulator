	.file	"nested.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rdx, %r9
	movq	%rsi, %rcx
	movq	(%rdx), %r10
	addq	%rsi, %r10
	movq	8(%rdx), %rdx
	movq	16(%r9), %r11
	testq	%rdi, %rdi
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	pushq	%r15
	.cfi_def_cfa_offset 16
	pushq	%r14
	.cfi_def_cfa_offset 24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset %rbx, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	%rdi, %rax
	leaq	1(%r11), %rbx
	leaq	2(%r11), %r8
	leaq	3(%r11), %rdi
	xorl	%esi, %esi
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movl	%esi, %r14d
	andl	$31, %r14d
	movq	(%r9,%r14,8), %r14
	addq	%r10, %r14
	leaq	(%r14,%r14,2), %r15
	addq	%rcx, %r15
	movq	%r11, %rcx
	xorq	%rdx, %rcx
	xorq	%r15, %rcx
	movq	%rcx, %r15
	shrq	$7, %r15
	addq	%r14, %r15
	leaq	(%r15,%r15,2), %r14
	addq	%rcx, %r14
	movq	%rbx, %rcx
	xorq	%rdx, %rcx
	xorq	%r14, %rcx
	movq	%rcx, %r14
	shrq	$7, %r14
	addq	%r15, %r14
	leaq	(%r14,%r14,2), %r15
	addq	%rcx, %r15
	movq	%r8, %rcx
	xorq	%rdx, %rcx
	xorq	%r15, %rcx
	movq	%rcx, %r15
	shrq	$7, %r15
	addq	%r14, %r15
	leaq	(%r15,%r15,2), %r14
	addq	%rcx, %r14
	movq	%rdi, %rcx
	xorq	%rdx, %rcx
	xorq	%r14, %rcx
	addq	%rsi, %rdx
	incq	%rsi
	cmpq	%rsi, %rax
	jne	.LBB0_2
# %bb.3:
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	.cfi_restore %rbx
	.cfi_restore %r14
	.cfi_restore %r15
.LBB0_4:                                # %for.cond.cleanup
	addq	%rcx, %rdx
	addq	%r10, %r11
	addq	%rdx, %r11
	movq	%r11, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
