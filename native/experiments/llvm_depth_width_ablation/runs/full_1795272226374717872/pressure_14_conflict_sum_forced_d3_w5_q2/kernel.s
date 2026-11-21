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
	leaq	(%rsi,%rsi,8), %r13
	movq	(%rdx), %r10
	addq	%r13, %r10
	movq	%rsi, %rbp
	shlq	$4, %rbp
	addq	%rsi, %rbp
	movq	8(%rdx), %r9
	addq	%rbp, %r9
	movq	16(%rdx), %rcx
	addq	%r13, %rcx
	leaq	(%rsi,%rsi,2), %rax
	movq	24(%rdx), %r12
	addq	%rax, %r12
	movq	32(%rdx), %rbx
	addq	%rbp, %rbx
	movq	40(%rdx), %r15
	addq	%rbp, %r15
	movq	48(%rdx), %r14
	addq	%rbp, %r14
	movq	56(%rdx), %r8
	addq	%rbp, %r8
	leaq	(%rsi,%rsi,4), %rsi
	addq	64(%rdx), %rsi
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	72(%rdx), %rsi
	addq	%rax, %rsi
	movq	80(%rdx), %r11
	addq	%rax, %r11
	addq	88(%rdx), %r13
	addq	96(%rdx), %rax
	addq	104(%rdx), %rbp
	lock		orl	$0, -64(%rsp)
	movq	%rdi, -112(%rsp)                # 8-byte Spill
	testq	%rdi, %rdi
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	-112(%rsp)                      # 8-byte Folded Spill
	movq	$-1, -120(%rsp)                 # 8-byte Folded Spill
	movq	$-2, %rdi
	movq	%rbp, %rdx
	movq	-128(%rsp), %rbp                # 8-byte Reload
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r10,%r10), %rdx
	shrq	$3, %r10
	xorq	%rdx, %r10
	addq	%r9, %r10
	leaq	(,%r9,4), %rdx
	shrq	$4, %r9
	xorq	%rdx, %r9
	addq	%rcx, %r9
	leaq	(,%rcx,8), %rdx
	shrq	$5, %rcx
	xorq	%rdx, %rcx
	addq	%r12, %rcx
	movq	%r12, %rdx
	shlq	$4, %rdx
	shrq	$6, %r12
	xorq	%rdx, %r12
	addq	%rbx, %r12
	movq	%rbx, %rdx
	shlq	$5, %rdx
	shrq	$7, %rbx
	xorq	%rdx, %rbx
	addq	%r15, %rbx
	leaq	(%r15,%r15), %rdx
	shrq	$8, %r15
	xorq	%rdx, %r15
	addq	%r14, %r15
	leaq	(,%r14,4), %rdx
	shrq	$9, %r14
	xorq	%rdx, %r14
	addq	%r8, %r14
	leaq	(,%r8,8), %rdx
	shrq	$3, %r8
	xorq	%rdx, %r8
	addq	%rbp, %r8
	movq	%rbp, %rdx
	shlq	$4, %rdx
	shrq	$4, %rbp
	xorq	%rdx, %rbp
	addq	%rsi, %rbp
	movq	%rsi, %rdx
	shlq	$5, %rdx
	shrq	$5, %rsi
	xorq	%rdx, %rsi
	addq	%r11, %rsi
	leaq	(%r11,%r11), %rdx
	shrq	$6, %r11
	xorq	%rdx, %r11
	addq	%r13, %r11
	leaq	(,%r13,4), %rdx
	shrq	$7, %r13
	xorq	%rdx, %r13
	addq	%rax, %r13
	leaq	(,%rax,8), %rdx
	shrq	$8, %rax
	xorq	%rdx, %rax
	movq	-104(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	%rdx, %rax
	shlq	$4, %rax
	shrq	$9, %rdx
	xorq	%rax, %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	leaq	(%r10,%rdx), %rax
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	addq	%rax, %rdi
	addq	$2, %rdi
	movq	%rdi, -104(%rsp)                # 8-byte Spill
	movq	%r10, (%rsp)                    # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	leaq	1(%rdx,%r10), %r10
	movq	%r9, -8(%rsp)                   # 8-byte Spill
	leaq	1(%rdx,%r9), %r9
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rcx), %rcx
	movq	%r12, -24(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r12), %r12
	movq	%rbx, -32(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbx), %rbx
	movq	%r15, -40(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r15), %r15
	movq	%r14, -48(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r14), %r14
	movq	%r8, -56(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r8), %r8
	movq	%rbp, -64(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbp), %rbp
	movq	%rsi, -72(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rsi), %rsi
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r11), %r11
	movq	%r13, -88(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r13), %r13
	movq	-128(%rsp), %rax                # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	-112(%rsp), %rdi                # 8-byte Reload
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rdi, %rdx
	incq	%rdx
	movq	-120(%rsp), %rdi                # 8-byte Reload
	incq	%rdi
	movq	%rdi, -120(%rsp)                # 8-byte Spill
	movq	8(%rsp), %rdi                   # 8-byte Reload
	addq	$2, %rdi
	cmpq	$-1, %rdx
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	-120(%rsp), %r10                # 8-byte Reload
	addq	%r10, %rax
	movq	-88(%rsp), %r13                 # 8-byte Reload
	addq	%r10, %r13
	movq	-80(%rsp), %r11                 # 8-byte Reload
	addq	%r10, %r11
	movq	-72(%rsp), %rsi                 # 8-byte Reload
	addq	%r10, %rsi
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	addq	%r10, %rdi
	movq	-56(%rsp), %r8                  # 8-byte Reload
	addq	%r10, %r8
	movq	-48(%rsp), %r14                 # 8-byte Reload
	addq	%r10, %r14
	movq	-40(%rsp), %r15                 # 8-byte Reload
	addq	%r10, %r15
	movq	-32(%rsp), %rbx                 # 8-byte Reload
	addq	%r10, %rbx
	movq	-24(%rsp), %r12                 # 8-byte Reload
	addq	%r10, %r12
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	addq	%r10, %rcx
	movq	-8(%rsp), %r9                   # 8-byte Reload
	addq	%r10, %r9
	movq	(%rsp), %rbp                    # 8-byte Reload
	addq	%rbp, %r10
	addq	%rbp, %rdx
	movq	%rdx, %rbp
	jmp	.LBB0_3
.LBB0_1:
	movq	-128(%rsp), %rdi                # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%r10,%r10,2), %rdx
	leaq	(%r9,%r9,4), %r9
	xorq	%rdx, %r9
	leaq	(,%rcx,8), %rdx
	subq	%rcx, %rdx
	leaq	(%r12,%r12,8), %rcx
	xorq	%rdx, %rcx
	xorq	%r9, %rcx
	leaq	(%rbx,%rbx,4), %rdx
	leaq	(%rbx,%rdx,2), %rdx
	leaq	(%r15,%r15,2), %r9
	leaq	(%r15,%r9,4), %r9
	xorq	%rdx, %r9
	xorq	%rcx, %r9
	leaq	(%r14,%r14,4), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	movq	%r8, %rdx
	shlq	$4, %rdx
	addq	%r8, %rdx
	xorq	%rcx, %rdx
	leaq	(%rdi,%rdi,8), %rcx
	leaq	(%rdi,%rcx,2), %rcx
	xorq	%rdx, %rcx
	xorq	%r9, %rcx
	leaq	(%rsi,%rsi,4), %rdx
	leaq	(%rsi,%rdx,4), %rdx
	leaq	(%r11,%r11,2), %rsi
	shlq	$3, %rsi
	subq	%r11, %rsi
	xorq	%rdx, %rsi
	leaq	(,%r13,4), %rdx
	addq	%r13, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%rsi, %rdx
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,2), %rax
	xorq	%rdx, %rax
	xorq	%rcx, %rax
	leaq	(,%rbp,8), %rcx
	addq	%rbp, %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%rbp, %rbp
	addq	%rcx, %rbp
	xorq	%rax, %rbp
	movq	%rbp, %rax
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
