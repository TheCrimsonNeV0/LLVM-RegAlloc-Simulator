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
	leaq	(%rsi,%rsi,4), %r11
	movq	8(%rdx), %r9
	movq	%rsi, %r8
	shlq	$4, %r8
	addq	%rsi, %r8
	addq	16(%rdx), %r8
	addq	%r11, %r9
	leaq	(%rsi,%rsi,8), %rsi
	movq	24(%rdx), %r10
	addq	%rsi, %r10
	addq	32(%rdx), %rsi
	addq	40(%rdx), %r11
	lock		orl	$0, -64(%rsp)
	movq	%rdi, -24(%rsp)                 # 8-byte Spill
	testq	%rdi, %rdi
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	-24(%rsp)                       # 8-byte Folded Spill
	movq	$-1, %rdx
	movl	$2, %eax
	xorl	%edi, %edi
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rcx), %rax
	shrq	$3, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %r14
	addq	%r9, %r14
	leaq	(%rdx,%r14), %rcx
	incq	%rcx
	leaq	(,%r9,4), %rax
	shrq	$4, %r9
	xorq	%rax, %r9
	movq	%r9, %r15
	addq	%r8, %r15
	leaq	(%rdx,%r15), %r9
	incq	%r9
	leaq	(,%r8,8), %rax
	shrq	$5, %r8
	xorq	%rax, %r8
	movq	%r8, %r12
	addq	%r10, %r12
	leaq	(%rdx,%r12), %r8
	incq	%r8
	movq	%r10, %rax
	shlq	$4, %rax
	shrq	$6, %r10
	xorq	%rax, %r10
	movq	%r10, %r13
	addq	%rsi, %r13
	leaq	(%rdx,%r13), %r10
	incq	%r10
	movq	%rsi, %rax
	shlq	$5, %rax
	shrq	$7, %rsi
	xorq	%rax, %rsi
	movq	%rsi, %rbp
	addq	%r11, %rbp
	leaq	(%rdx,%rbp), %rsi
	incq	%rsi
	leaq	(%r11,%r11), %rax
	shrq	$8, %r11
	movq	%r11, %rbx
	xorq	%rax, %rbx
	leaq	(%rdi,%rbx), %r11
	addq	%r14, %r11
	movq	-24(%rsp), %rax                 # 8-byte Reload
	addq	%rdx, %rax
	incq	%rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-8(%rsp), %rax                  # 8-byte Reload
	incq	%rdx
	addq	$-2, %rax
	addq	$2, %rdi
	cmpq	$-1, -16(%rsp)                  # 8-byte Folded Reload
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	addq	%rdx, %rbp
	addq	%rdx, %r13
	addq	%rdx, %r12
	addq	%rdx, %r15
	addq	%r14, %rdx
	addq	%r14, %rbx
	subq	%rax, %rbx
	movq	%rdx, %rcx
	movq	%r15, %r9
	movq	%r12, %r8
	movq	%r13, %r10
	movq	%rbp, %rsi
	movq	%rbx, %r11
.LBB0_4:                                # %for.cond.cleanup
	leaq	(%rcx,%rcx,2), %rax
	leaq	(%r9,%r9,4), %rcx
	xorq	%rax, %rcx
	leaq	(,%r8,8), %rax
	subq	%r8, %rax
	leaq	(%r10,%r10,8), %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	leaq	(%rsi,%rsi,4), %rax
	leaq	(%rsi,%rax,2), %rcx
	leaq	(%r11,%r11,2), %rax
	leaq	(%r11,%rax,4), %rax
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
