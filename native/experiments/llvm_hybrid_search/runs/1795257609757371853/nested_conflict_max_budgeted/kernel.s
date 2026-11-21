	.file	"nested.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	(%rdx), %rcx
	addq	%rsi, %rcx
	movq	8(%rdx), %r8
	movq	16(%rdx), %rax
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
	leaq	1(%rax), %r9
	leaq	2(%rax), %r10
	leaq	3(%rax), %r11
	xorl	%ebx, %ebx
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movl	%ebx, %r14d
	andl	$31, %r14d
	movq	(%rdx,%r14,8), %r14
	addq	%rcx, %r14
	leaq	(%r14,%r14,2), %r15
	addq	%rsi, %r15
	movq	%rax, %rsi
	xorq	%r8, %rsi
	xorq	%r15, %rsi
	movq	%rsi, %r15
	shrq	$7, %r15
	addq	%r14, %r15
	leaq	(%r15,%r15,2), %r14
	addq	%rsi, %r14
	movq	%r9, %rsi
	xorq	%r8, %rsi
	xorq	%r14, %rsi
	movq	%rsi, %r14
	shrq	$7, %r14
	addq	%r15, %r14
	leaq	(%r14,%r14,2), %r15
	addq	%rsi, %r15
	movq	%r10, %rsi
	xorq	%r8, %rsi
	xorq	%r15, %rsi
	movq	%rsi, %r15
	shrq	$7, %r15
	addq	%r14, %r15
	leaq	(%r15,%r15,2), %r14
	addq	%rsi, %r14
	movq	%r11, %rsi
	xorq	%r8, %rsi
	xorq	%r14, %rsi
	addq	%rbx, %r8
	incq	%rbx
	cmpq	%rbx, %rdi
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
	addq	%rsi, %r8
	addq	%rcx, %rax
	addq	%r8, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
