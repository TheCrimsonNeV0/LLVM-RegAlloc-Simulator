	.file	"pressure_14.c"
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
	subq	$16, %rsp
	.cfi_def_cfa_offset 72
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	leaq	(%rsi,%rsi,8), %r9
	movq	(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	8(%rdx), %r8
	addq	%rax, %r8
	movq	16(%rdx), %rbp
	addq	%r9, %rbp
	leaq	(%rsi,%rsi,2), %r10
	movq	24(%rdx), %r12
	addq	%r10, %r12
	movq	32(%rdx), %rbx
	addq	%rax, %rbx
	movq	40(%rdx), %r13
	addq	%rax, %r13
	movq	%rax, %rcx
	movq	48(%rdx), %rax
	addq	%rcx, %rax
	movq	56(%rdx), %r15
	addq	%rcx, %r15
	leaq	(%rsi,%rsi,4), %r14
	addq	64(%rdx), %r14
	movq	72(%rdx), %r11
	addq	%r10, %r11
	movq	80(%rdx), %rsi
	addq	%r10, %rsi
	addq	88(%rdx), %r9
	addq	96(%rdx), %r10
	addq	104(%rdx), %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	movq	%rdi, -104(%rsp)                # 8-byte Spill
	testq	%rdi, %rdi
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	-104(%rsp)                      # 8-byte Folded Spill
	movq	$-1, -112(%rsp)                 # 8-byte Folded Spill
	movq	$-2, %rdi
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx), %rdx
	shrq	$3, %rcx
	xorq	%rdx, %rcx
	addq	%r8, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	leaq	(,%r8,4), %rcx
	shrq	$4, %r8
	xorq	%rcx, %r8
	addq	%rbp, %r8
	leaq	(,%rbp,8), %rcx
	shrq	$5, %rbp
	xorq	%rcx, %rbp
	addq	%r12, %rbp
	movq	%r12, %rcx
	shlq	$4, %rcx
	shrq	$6, %r12
	xorq	%rcx, %r12
	addq	%rbx, %r12
	movq	%rbx, %rcx
	shlq	$5, %rcx
	shrq	$7, %rbx
	xorq	%rcx, %rbx
	addq	%r13, %rbx
	leaq	(,%r13,2), %rcx
	shrq	$8, %r13
	xorq	%rcx, %r13
	addq	%rax, %r13
	leaq	(,%rax,4), %rcx
	shrq	$9, %rax
	xorq	%rcx, %rax
	addq	%r15, %rax
	leaq	(,%r15,8), %rcx
	shrq	$3, %r15
	xorq	%rcx, %r15
	addq	%r14, %r15
	movq	%r14, %rcx
	shlq	$4, %rcx
	shrq	$4, %r14
	xorq	%rcx, %r14
	addq	%r11, %r14
	movq	%r11, %rcx
	shlq	$5, %rcx
	shrq	$5, %r11
	xorq	%rcx, %r11
	addq	%rsi, %r11
	leaq	(%rsi,%rsi), %rcx
	shrq	$6, %rsi
	xorq	%rcx, %rsi
	addq	%r9, %rsi
	leaq	(,%r9,4), %rcx
	shrq	$7, %r9
	xorq	%rcx, %r9
	addq	%r10, %r9
	leaq	(,%r10,8), %rcx
	shrq	$8, %r10
	xorq	%rcx, %r10
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %r10
	movq	%rcx, %rdx
	shlq	$4, %rdx
	shrq	$9, %rcx
	xorq	%rdx, %rcx
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	addq	%rdx, %rcx
	leaq	2(%rdi,%rcx), %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rcx                # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	%r8, 8(%rsp)                    # 8-byte Spill
	leaq	1(%rcx,%r8), %r8
	movq	%rbp, (%rsp)                    # 8-byte Spill
	leaq	1(%rcx,%rbp), %rbp
	movq	%r12, -8(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r12), %r12
	movq	%rbx, -16(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rbx), %rbx
	movq	%r13, -24(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r13), %r13
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rax), %rax
	movq	%r15, -40(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r15), %r15
	movq	%r14, -48(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r14), %r14
	movq	%r11, -56(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r11), %r11
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rsi), %rsi
	movq	%r9, -72(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r9), %r9
	movq	%r10, -80(%rsp)                 # 8-byte Spill
	addq	%rcx, %r10
	incq	%r10
	movq	-104(%rsp), %rdx                # 8-byte Reload
	addq	%rcx, %rdx
	incq	%rdx
	incq	%rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	addq	$2, %rdi
	cmpq	$-1, %rdx
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	-80(%rsp), %r10                 # 8-byte Reload
	movq	-112(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %r10
	movq	-72(%rsp), %r9                  # 8-byte Reload
	addq	%rcx, %r9
	movq	-64(%rsp), %rsi                 # 8-byte Reload
	addq	%rcx, %rsi
	movq	-56(%rsp), %r11                 # 8-byte Reload
	addq	%rcx, %r11
	movq	-48(%rsp), %r14                 # 8-byte Reload
	addq	%rcx, %r14
	movq	-40(%rsp), %r15                 # 8-byte Reload
	addq	%rcx, %r15
	movq	-32(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	-24(%rsp), %r13                 # 8-byte Reload
	addq	%rcx, %r13
	movq	-16(%rsp), %rbx                 # 8-byte Reload
	addq	%rcx, %rbx
	movq	-8(%rsp), %r12                  # 8-byte Reload
	addq	%rcx, %r12
	movq	(%rsp), %rbp                    # 8-byte Reload
	addq	%rcx, %rbp
	movq	8(%rsp), %r8                    # 8-byte Reload
	addq	%rcx, %r8
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rcx
	addq	%rdi, %rdx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	%rdx, -120(%rsp)                # 8-byte Spill
.LBB0_4:                                # %for.cond.cleanup
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,2), %rcx
	leaq	(%r8,%r8,4), %rdi
	xorq	%rcx, %rdi
	leaq	(,%rbp,8), %rcx
	subq	%rbp, %rcx
	leaq	(%r12,%r12,8), %rdx
	xorq	%rcx, %rdx
	xorq	%rdi, %rdx
	leaq	(%rbx,%rbx,4), %rcx
	leaq	(%rbx,%rcx,2), %r8
	leaq	(,%r13,2), %rcx
	addq	%r13, %rcx
	leaq	(,%rcx,4), %rdi
	addq	%r13, %rdi
	xorq	%r8, %rdi
	xorq	%rdx, %rdi
	leaq	(%rax,%rax,4), %rax
	leaq	(%rax,%rax,2), %rdx
	movq	%r15, %rax
	shlq	$4, %rax
	addq	%r15, %rax
	xorq	%rdx, %rax
	leaq	(%r14,%r14,8), %rcx
	leaq	(%r14,%rcx,2), %r8
	xorq	%rax, %r8
	xorq	%rdi, %r8
	leaq	(%r11,%r11,4), %rax
	leaq	(%r11,%rax,4), %rax
	leaq	(%rsi,%rsi,2), %rcx
	shlq	$3, %rcx
	subq	%rsi, %rcx
	xorq	%rax, %rcx
	leaq	(%r9,%r9,4), %rax
	leaq	(%rax,%rax,4), %rsi
	xorq	%rcx, %rsi
	leaq	(%r10,%r10,8), %rax
	leaq	(%rax,%rax,2), %rdx
	xorq	%rsi, %rdx
	xorq	%r8, %rdx
	movq	-120(%rsp), %rax                # 8-byte Reload
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%rax, %rax
	addq	%rcx, %rax
	xorq	%rdx, %rax
	addq	$16, %rsp
	.cfi_def_cfa_offset 56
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
