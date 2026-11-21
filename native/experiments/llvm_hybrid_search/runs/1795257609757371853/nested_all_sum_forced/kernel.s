	.file	"nested.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	pushq	%r15
	.cfi_def_cfa_offset 16
	pushq	%r14
	.cfi_def_cfa_offset 24
	pushq	%r12
	.cfi_def_cfa_offset 32
	pushq	%rbx
	.cfi_def_cfa_offset 40
	.cfi_offset %rbx, -40
	.cfi_offset %r12, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	(%rdx), %r9
	addq	%rsi, %r9
	movq	8(%rdx), %r14
	movq	16(%rdx), %r11
	testq	%rdi, %rdi
	je	.LBB0_3
# %bb.1:                                # %for.body.preheader
	leaq	1(%r11), %rbx
	leaq	2(%r11), %r12
	leaq	3(%r11), %r8
	xorl	%r15d, %r15d
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movl	%r15d, %ecx
	andl	$31, %ecx
	movq	(%rdx,%rcx,8), %r10
	addq	%r9, %r10
	leaq	(%r10,%r10,2), %rcx
	addq	%rsi, %rcx
	movq	%r11, %rax
	xorq	%r14, %rax
	xorq	%rcx, %rax
	movq	%rax, %rcx
	movq	%rax, %rsi
	shrq	$7, %rcx
	addq	%r10, %rcx
	leaq	(%rcx,%rcx,2), %rax
	addq	%rsi, %rax
	movq	%rbx, %rsi
	xorq	%r14, %rsi
	xorq	%rax, %rsi
	movq	%rsi, %r10
	shrq	$7, %r10
	addq	%rcx, %r10
	leaq	(%r10,%r10,2), %rcx
	addq	%rsi, %rcx
	movq	%r12, %rax
	xorq	%r14, %rax
	xorq	%rcx, %rax
	movq	%rax, %rsi
	shrq	$7, %rsi
	addq	%r10, %rsi
	leaq	(%rsi,%rsi,2), %rcx
	addq	%rax, %rcx
	movq	%r8, %rsi
	xorq	%r14, %rsi
	xorq	%rcx, %rsi
	addq	%r15, %r14
	incq	%r15
	cmpq	%r15, %rdi
	jne	.LBB0_2
.LBB0_3:                                # %for.cond.cleanup
	addq	%rsi, %r14
	addq	%r9, %r11
	addq	%r14, %r11
	movq	%r11, %rax
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%r12
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
