	.file	"pressure_6.c"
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
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rdx, %r9
	leaq	(%rsi,%rsi,2), %rdx
	addq	(%r9), %rdx
	leaq	(%rsi,%rsi,4), %r10
	movq	8(%r9), %r11
	movq	%rsi, %r12
	shlq	$4, %r12
	addq	%rsi, %r12
	addq	16(%r9), %r12
	addq	%r10, %r11
	leaq	(%rsi,%rsi,8), %rsi
	movq	24(%r9), %r13
	addq	%rsi, %r13
	addq	32(%r9), %rsi
	addq	40(%r9), %r10
	lock		orl	$0, -64(%rsp)
	testq	%rdi, %rdi
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	%rdi
	movq	$-1, %r8
	movl	$2, %r14d
	xorl	%r15d, %r15d
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%rdx,%rdx), %rax
	shrq	$3, %rdx
	xorq	%rax, %rdx
	movq	%rdx, %r9
	addq	%r11, %r9
	leaq	(%r8,%r9), %rdx
	incq	%rdx
	leaq	(,%r11,4), %rax
	shrq	$4, %r11
	xorq	%rax, %r11
	movq	%r11, %rbx
	addq	%r12, %rbx
	leaq	(%r8,%rbx), %r11
	incq	%r11
	leaq	(,%r12,8), %rax
	shrq	$5, %r12
	xorq	%rax, %r12
	addq	%r13, %r12
	movq	%r12, -8(%rsp)                  # 8-byte Spill
	addq	%r8, %r12
	incq	%r12
	movq	%r13, %rax
	shlq	$4, %rax
	shrq	$6, %r13
	xorq	%rax, %r13
	movq	%r13, %rax
	addq	%rsi, %rax
	leaq	(%r8,%rax), %r13
	incq	%r13
	movq	%rsi, %rcx
	shlq	$5, %rcx
	shrq	$7, %rsi
	xorq	%rcx, %rsi
	movq	%rsi, %rcx
	addq	%r10, %rcx
	leaq	(%r8,%rcx), %rsi
	incq	%rsi
	leaq	(%r10,%r10), %rbp
	shrq	$8, %r10
	xorq	%rbp, %r10
	movq	%r10, -16(%rsp)                 # 8-byte Spill
	addq	%r15, %r10
	addq	%r9, %r10
	leaq	(%rdi,%r8), %rbp
	incq	%rbp
	incq	%r8
	addq	$-2, %r14
	addq	$2, %r15
	cmpq	$-1, %rbp
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	addq	%r8, %rcx
	addq	%r8, %rax
	movq	-8(%rsp), %r12                  # 8-byte Reload
	addq	%r8, %r12
	addq	%r8, %rbx
	addq	%r9, %r8
	movq	-16(%rsp), %r10                 # 8-byte Reload
	addq	%r9, %r10
	subq	%r14, %r10
	movq	%r8, %rdx
	movq	%rbx, %r11
	movq	%rax, %r13
	movq	%rcx, %rsi
.LBB0_4:                                # %for.cond.cleanup
	leaq	(%rdx,%rdx,2), %rax
	leaq	(%r11,%r11,4), %rcx
	xorq	%rax, %rcx
	leaq	(,%r12,8), %rax
	subq	%r12, %rax
	leaq	(,%r13,8), %rdx
	addq	%r13, %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	leaq	(%rsi,%rsi,4), %rax
	leaq	(%rsi,%rax,2), %rcx
	leaq	(%r10,%r10,2), %rax
	leaq	(%r10,%rax,4), %rax
	xorq	%rcx, %rax
	xorq	%rdx, %rax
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
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
