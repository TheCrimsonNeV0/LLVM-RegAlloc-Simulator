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
	leaq	(%rsi,%rsi,2), %rcx
	addq	(%rdx), %rcx
	leaq	(%rsi,%rsi,4), %rax
	movq	8(%rdx), %r9
	movq	%rsi, %r8
	shlq	$4, %r8
	addq	%rsi, %r8
	addq	16(%rdx), %r8
	addq	%rax, %r9
	leaq	(%rsi,%rsi,8), %rsi
	movq	24(%rdx), %r10
	addq	%rsi, %r10
	addq	32(%rdx), %rsi
	addq	40(%rdx), %rax
	lock		orl	$0, -64(%rsp)
	movq	%rdi, -16(%rsp)                 # 8-byte Spill
	testq	%rdi, %rdi
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	-16(%rsp)                       # 8-byte Folded Spill
	movq	$-1, %rdx
	movl	$2, %r11d
	xorl	%ebx, %ebx
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	%rbx, -8(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rcx), %rdi
	shrq	$3, %rcx
	xorq	%rdi, %rcx
	movq	%rcx, %r14
	addq	%r9, %r14
	leaq	(%rdx,%r14), %rcx
	incq	%rcx
	leaq	(,%r9,4), %rdi
	shrq	$4, %r9
	xorq	%rdi, %r9
	movq	%r9, %r15
	addq	%r8, %r15
	leaq	(%rdx,%r15), %r9
	incq	%r9
	leaq	(,%r8,8), %rdi
	shrq	$5, %r8
	xorq	%rdi, %r8
	movq	%r8, %r12
	addq	%r10, %r12
	leaq	(%rdx,%r12), %r8
	incq	%r8
	movq	%r10, %rdi
	shlq	$4, %rdi
	shrq	$6, %r10
	xorq	%rdi, %r10
	movq	%r10, %r13
	addq	%rsi, %r13
	leaq	(%rdx,%r13), %r10
	incq	%r10
	movq	%rsi, %rdi
	shlq	$5, %rdi
	shrq	$7, %rsi
	xorq	%rdi, %rsi
	movq	%rsi, %rbp
	addq	%rax, %rbp
	leaq	(%rdx,%rbp), %rsi
	incq	%rsi
	leaq	(%rax,%rax), %rdi
	movq	%rdi, -24(%rsp)                 # 8-byte Spill
	shrq	$8, %rax
	movq	%rax, %rdi
	xorq	-24(%rsp), %rdi                 # 8-byte Folded Reload
	leaq	(%rbx,%rdi), %rax
	addq	%r14, %rax
	movq	%r11, %rbx
	movq	-16(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	incq	%r11
	movq	%r11, -24(%rsp)                 # 8-byte Spill
	movq	%rbx, %r11
	movq	-8(%rsp), %rbx                  # 8-byte Reload
	incq	%rdx
	addq	$-2, %r11
	addq	$2, %rbx
	cmpq	$-1, -24(%rsp)                  # 8-byte Folded Reload
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	addq	%rdx, %rbp
	addq	%rdx, %r13
	addq	%rdx, %r12
	addq	%rdx, %r15
	addq	%r14, %rdx
	addq	%r14, %rdi
	subq	%r11, %rdi
	movq	%rdx, %rcx
	movq	%r15, %r9
	movq	%r12, %r8
	movq	%r13, %r10
	movq	%rbp, %rsi
	movq	%rdi, %rax
.LBB0_4:                                # %for.cond.cleanup
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%r9,%r9,4), %rdx
	xorq	%rcx, %rdx
	leaq	(,%r8,8), %rcx
	subq	%r8, %rcx
	leaq	(%r10,%r10,8), %rdi
	xorq	%rdx, %rdi
	xorq	%rcx, %rdi
	leaq	(%rsi,%rsi,4), %rcx
	leaq	(%rsi,%rcx,2), %rcx
	leaq	(%rax,%rax,2), %rdx
	leaq	(%rax,%rdx,4), %rax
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
