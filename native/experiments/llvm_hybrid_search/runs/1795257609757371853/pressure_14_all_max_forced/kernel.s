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
	movq	%rdx, %r10
	movq	%rdi, %r11
	leaq	(%rsi,%rsi,8), %rbx
	movq	(%rdx), %rdx
	addq	%rbx, %rdx
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	8(%r10), %rcx
	addq	%rax, %rcx
	movq	%rax, %r8
	movq	16(%r10), %rax
	addq	%rbx, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rdi
	movq	%rsi, %r13
	movq	24(%r10), %rsi
	addq	%rdi, %rsi
	movq	32(%r10), %rbp
	addq	%r8, %rbp
	movq	40(%r10), %r9
	addq	%r8, %r9
	movq	48(%r10), %r12
	addq	%r8, %r12
	movq	56(%r10), %r15
	addq	%r8, %r15
	movq	%r8, -120(%rsp)                 # 8-byte Spill
	leaq	(,%r13,4), %r14
	addq	%r13, %r14
	addq	64(%r10), %r14
	movq	72(%r10), %r8
	addq	%rdi, %r8
	movq	80(%r10), %r13
	addq	%rdi, %r13
	addq	88(%r10), %rbx
	addq	96(%r10), %rdi
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	104(%r10), %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	testq	%r11, %r11
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	%r11
	movq	$-1, %r10
	movq	$-2, -104(%rsp)                 # 8-byte Folded Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	leaq	(%rdx,%rdx), %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	shrq	$3, %rdx
	xorq	-128(%rsp), %rdx                # 8-byte Folded Reload
	movq	-112(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	leaq	(,%rcx,4), %rdx
	shrq	$4, %rcx
	xorq	%rdx, %rcx
	addq	%rax, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	leaq	(,%rax,8), %rdx
	shrq	$5, %rax
	xorq	%rdx, %rax
	addq	%rsi, %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	%rsi, %rax
	shlq	$4, %rax
	shrq	$6, %rsi
	xorq	%rax, %rsi
	addq	%rbp, %rsi
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	movq	%rbp, %rax
	shlq	$5, %rax
	shrq	$7, %rbp
	xorq	%rax, %rbp
	addq	%r9, %rbp
	leaq	(%r9,%r9), %rax
	shrq	$8, %r9
	xorq	%rax, %r9
	addq	%r12, %r9
	leaq	(,%r12,4), %rax
	shrq	$9, %r12
	xorq	%rax, %r12
	addq	%r15, %r12
	leaq	(,%r15,8), %rax
	shrq	$3, %r15
	xorq	%rax, %r15
	addq	%r14, %r15
	movq	%r14, %rax
	shlq	$4, %rax
	shrq	$4, %r14
	xorq	%rax, %r14
	addq	%r8, %r14
	movq	%r8, %rax
	shlq	$5, %rax
	shrq	$5, %r8
	xorq	%rax, %r8
	addq	%r13, %r8
	leaq	(,%r13,2), %rax
	shrq	$6, %r13
	xorq	%rax, %r13
	addq	%rbx, %r13
	leaq	(,%rbx,4), %rax
	shrq	$7, %rbx
	xorq	%rax, %rbx
	addq	%rdi, %rbx
	leaq	(,%rdi,8), %rax
	shrq	$8, %rdi
	xorq	%rax, %rdi
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rdi
	movq	%rax, %rdx
	shlq	$4, %rdx
	shrq	$9, %rax
	xorq	%rdx, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rax), %rdx
	movq	-104(%rsp), %rax                # 8-byte Reload
	leaq	2(%rax,%rdx), %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	leaq	1(%r10,%rcx), %rdx
	movq	-112(%rsp), %rax                # 8-byte Reload
	leaq	1(%r10,%rax), %rcx
	movq	-88(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r10,%rax), %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%r10,%rsi), %rsi
	movq	%rbp, (%rsp)                    # 8-byte Spill
	leaq	1(%r10,%rbp), %rbp
	movq	%r9, -8(%rsp)                   # 8-byte Spill
	leaq	1(%r10,%r9), %r9
	movq	%r12, -24(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r12), %r12
	movq	%r15, -32(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r15), %r15
	movq	%r14, -40(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r14), %r14
	movq	%r8, -48(%rsp)                  # 8-byte Spill
	leaq	1(%r10,%r8), %r8
	movq	%r13, -56(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r13), %r13
	movq	%rbx, -64(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rbx), %rbx
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rdi), %rdi
	leaq	(%r11,%r10), %rax
	incq	%rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	incq	%r10
	addq	$2, -104(%rsp)                  # 8-byte Folded Spill
	cmpq	$-1, 8(%rsp)                    # 8-byte Folded Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-16(%rsp), %rax                 # 8-byte Reload
	addq	-104(%rsp), %rax                # 8-byte Folded Reload
	movq	%rax, %r11
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	addq	%r10, %rdi
	movq	-64(%rsp), %rbx                 # 8-byte Reload
	addq	%r10, %rbx
	movq	-56(%rsp), %r13                 # 8-byte Reload
	addq	%r10, %r13
	movq	-48(%rsp), %r8                  # 8-byte Reload
	addq	%r10, %r8
	movq	-40(%rsp), %r14                 # 8-byte Reload
	addq	%r10, %r14
	movq	-32(%rsp), %r15                 # 8-byte Reload
	addq	%r10, %r15
	movq	-24(%rsp), %r12                 # 8-byte Reload
	addq	%r10, %r12
	movq	-8(%rsp), %r9                   # 8-byte Reload
	addq	%r10, %r9
	movq	(%rsp), %rbp                    # 8-byte Reload
	addq	%r10, %rbp
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	addq	%r10, %rsi
	movq	-88(%rsp), %rax                 # 8-byte Reload
	addq	%r10, %rax
	movq	-112(%rsp), %rcx                # 8-byte Reload
	addq	%r10, %rcx
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %r10
	addq	%rdx, %r11
	movq	%r10, %rdx
	movq	%r11, %r10
	jmp	.LBB0_3
.LBB0_1:
	movq	-120(%rsp), %r10                # 8-byte Reload
	movq	-128(%rsp), %rax                # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%rdx,%rdx,2), %rdx
	leaq	(%rcx,%rcx,4), %rcx
	xorq	%rdx, %rcx
	leaq	(,%rax,8), %rdx
	subq	%rax, %rdx
	leaq	(%rsi,%rsi,8), %rax
	xorq	%rdx, %rax
	xorq	%rcx, %rax
	leaq	(,%rbp,4), %rcx
	addq	%rbp, %rcx
	leaq	(,%rcx,2), %rcx
	addq	%rbp, %rcx
	leaq	(%r9,%r9,2), %rdx
	leaq	(%r9,%rdx,4), %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	leaq	(%r12,%r12,4), %rax
	leaq	(%rax,%rax,2), %rax
	movq	%r15, %rcx
	shlq	$4, %rcx
	addq	%r15, %rcx
	xorq	%rax, %rcx
	leaq	(%r14,%r14,8), %rax
	leaq	(%r14,%rax,2), %rax
	xorq	%rcx, %rax
	xorq	%rdx, %rax
	leaq	(%r8,%r8,4), %rcx
	leaq	(%r8,%rcx,4), %rcx
	leaq	(,%r13,2), %rdx
	addq	%r13, %rdx
	shlq	$3, %rdx
	subq	%r13, %rdx
	xorq	%rcx, %rdx
	leaq	(%rbx,%rbx,4), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	xorq	%rdx, %rcx
	leaq	(%rdi,%rdi,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	leaq	(%r10,%r10,8), %rax
	leaq	(%rax,%rax,2), %rax
	addq	%r10, %r10
	addq	%rax, %r10
	xorq	%rdx, %r10
	movq	%r10, %rax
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
