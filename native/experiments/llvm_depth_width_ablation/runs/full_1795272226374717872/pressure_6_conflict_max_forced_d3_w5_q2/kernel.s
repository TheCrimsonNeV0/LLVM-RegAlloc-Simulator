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
	movq	%rdx, %rax
	leaq	(%rsi,%rsi,2), %rcx
	addq	(%rdx), %rcx
	leaq	(%rsi,%rsi,4), %rdx
	movq	8(%rax), %r9
	movq	%rsi, %r8
	shlq	$4, %r8
	addq	%rsi, %r8
	addq	16(%rax), %r8
	addq	%rdx, %r9
	leaq	(%rsi,%rsi,8), %rsi
	movq	24(%rax), %r10
	addq	%rsi, %r10
	addq	32(%rax), %rsi
	addq	40(%rax), %rdx
	lock		orl	$0, -64(%rsp)
	movq	%rdi, -8(%rsp)                  # 8-byte Spill
	testq	%rdi, %rdi
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	-8(%rsp)                        # 8-byte Folded Spill
	movq	$-1, %rbx
	movl	$2, %eax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	xorl	%r11d, %r11d
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%rcx,%rcx), %rax
	shrq	$3, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %r14
	addq	%r9, %r14
	leaq	(%rbx,%r14), %rcx
	incq	%rcx
	leaq	(,%r9,4), %rax
	shrq	$4, %r9
	xorq	%rax, %r9
	movq	%r9, %r15
	addq	%r8, %r15
	leaq	(%rbx,%r15), %r9
	incq	%r9
	leaq	(,%r8,8), %rax
	shrq	$5, %r8
	xorq	%rax, %r8
	movq	%r8, %r12
	addq	%r10, %r12
	leaq	(%rbx,%r12), %r8
	incq	%r8
	movq	%r10, %rax
	shlq	$4, %rax
	shrq	$6, %r10
	xorq	%rax, %r10
	movq	%r10, %r13
	addq	%rsi, %r13
	leaq	(%rbx,%r13), %r10
	incq	%r10
	movq	%rsi, %rax
	shlq	$5, %rax
	shrq	$7, %rsi
	xorq	%rax, %rsi
	movq	%rsi, %rbp
	addq	%rdx, %rbp
	leaq	(%rbx,%rbp), %rsi
	incq	%rsi
	leaq	(%rdx,%rdx), %rdi
	shrq	$8, %rdx
	movq	%rdx, %rax
	xorq	%rdi, %rax
	leaq	(%r11,%rax), %rdx
	addq	%r14, %rdx
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	addq	%rbx, %rdi
	incq	%rdi
	incq	%rbx
	addq	$-2, -16(%rsp)                  # 8-byte Folded Spill
	addq	$2, %r11
	cmpq	$-1, %rdi
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	addq	%rbx, %rbp
	addq	%rbx, %r13
	addq	%rbx, %r12
	addq	%rbx, %r15
	addq	%r14, %rbx
	addq	%r14, %rax
	subq	-16(%rsp), %rax                 # 8-byte Folded Reload
	movq	%rbx, %rcx
	movq	%r15, %r9
	movq	%r12, %r8
	movq	%r13, %r10
	movq	%rbp, %rsi
	movq	%rax, %rdx
.LBB0_4:                                # %for.cond.cleanup
	leaq	(%rcx,%rcx,2), %rax
	leaq	(%r9,%r9,4), %rcx
	xorq	%rax, %rcx
	leaq	(,%r8,8), %rax
	subq	%r8, %rax
	leaq	(%r10,%r10,8), %rdi
	xorq	%rcx, %rdi
	xorq	%rax, %rdi
	leaq	(%rsi,%rsi,4), %rax
	leaq	(%rsi,%rax,2), %rcx
	leaq	(%rdx,%rdx,2), %rax
	leaq	(%rdx,%rax,4), %rax
	xorq	%rcx, %rax
	xorq	%rdi, %rax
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
