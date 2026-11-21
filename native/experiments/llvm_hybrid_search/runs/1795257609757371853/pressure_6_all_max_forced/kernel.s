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
	movq	%rdx, %r10
	movq	%rdi, %r8
	leaq	(%rsi,%rsi,2), %r9
	addq	(%rdx), %r9
	leaq	(%rsi,%rsi,4), %rdx
	movq	8(%r10), %rdi
	movq	%rsi, %r12
	shlq	$4, %r12
	addq	%rsi, %r12
	addq	16(%r10), %r12
	addq	%rdx, %rdi
	leaq	(%rsi,%rsi,8), %r11
	movq	24(%r10), %rsi
	addq	%r11, %rsi
	addq	32(%r10), %r11
	addq	40(%r10), %rdx
	lock		orl	$0, -64(%rsp)
	testq	%r8, %r8
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	%r8
	movq	$-1, %rbx
	movl	$2, %r14d
	xorl	%r15d, %r15d
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r9,%r9), %rax
	shrq	$3, %r9
	xorq	%rax, %r9
	movq	%r9, %r10
	addq	%rdi, %r10
	leaq	(%rbx,%r10), %r9
	incq	%r9
	leaq	(,%rdi,4), %rax
	shrq	$4, %rdi
	xorq	%rax, %rdi
	movq	%rdi, %rbp
	addq	%r12, %rbp
	leaq	(%rbx,%rbp), %rdi
	incq	%rdi
	leaq	(,%r12,8), %rax
	shrq	$5, %r12
	xorq	%rax, %r12
	movq	%r12, %r13
	addq	%rsi, %r13
	leaq	(%rbx,%r13), %r12
	incq	%r12
	movq	%rsi, %rax
	shlq	$4, %rax
	shrq	$6, %rsi
	xorq	%rax, %rsi
	addq	%r11, %rsi
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	addq	%rbx, %rsi
	incq	%rsi
	movq	%r11, %rax
	shlq	$5, %rax
	shrq	$7, %r11
	xorq	%rax, %r11
	movq	%r11, %rcx
	addq	%rdx, %rcx
	leaq	(%rbx,%rcx), %r11
	incq	%r11
	leaq	(%rdx,%rdx), %rax
	shrq	$8, %rdx
	xorq	%rax, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	addq	%r15, %rdx
	addq	%r10, %rdx
	leaq	(%r8,%rbx), %rax
	incq	%rax
	incq	%rbx
	addq	$-2, %r14
	addq	$2, %r15
	cmpq	$-1, %rax
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	addq	%rbx, %rcx
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	addq	%rbx, %rsi
	addq	%rbx, %r13
	addq	%rbx, %rbp
	addq	%r10, %rbx
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%r10, %rdx
	subq	%r14, %rdx
	movq	%rbx, %r9
	movq	%rbp, %rdi
	movq	%r13, %r12
	movq	%rcx, %r11
.LBB0_4:                                # %for.cond.cleanup
	leaq	(%r9,%r9,2), %rax
	leaq	(%rdi,%rdi,4), %rcx
	xorq	%rax, %rcx
	leaq	(,%r12,8), %rax
	subq	%r12, %rax
	leaq	(%rsi,%rsi,8), %rsi
	xorq	%rcx, %rsi
	xorq	%rax, %rsi
	leaq	(%r11,%r11,4), %rax
	leaq	(%r11,%rax,2), %rcx
	leaq	(%rdx,%rdx,2), %rax
	leaq	(%rdx,%rax,4), %rax
	xorq	%rcx, %rax
	xorq	%rsi, %rax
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
