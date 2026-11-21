	.file	"pressure_28.c"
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
	subq	$248, %rsp
	.cfi_def_cfa_offset 304
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,8), %r11
	movq	(%rdx), %rax
	addq	%r11, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	8(%rdx), %rax
	addq	%r11, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rax
	movq	16(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	%rsi, %rdi
	shlq	$4, %rdi
	addq	%rsi, %rdi
	movq	24(%rdx), %rcx
	addq	%rdi, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	32(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,4), %rcx
	movq	40(%rdx), %rsi
	addq	%rcx, %rsi
	movq	%rsi, -104(%rsp)                # 8-byte Spill
	movq	48(%rdx), %r14
	addq	%r11, %r14
	movq	56(%rdx), %r9
	addq	%rax, %r9
	movq	64(%rdx), %r12
	addq	%r11, %r12
	movq	72(%rdx), %rbp
	addq	%rax, %rbp
	movq	80(%rdx), %r10
	addq	%rdi, %r10
	movq	88(%rdx), %rsi
	addq	%rcx, %rsi
	movq	%rsi, -112(%rsp)                # 8-byte Spill
	movq	96(%rdx), %rsi
	addq	%rcx, %rsi
	movq	%rsi, -120(%rsp)                # 8-byte Spill
	movq	104(%rdx), %r15
	addq	%rax, %r15
	movq	112(%rdx), %rsi
	addq	%rax, %rsi
	movq	120(%rdx), %r13
	addq	%rcx, %r13
	movq	128(%rdx), %r8
	addq	%r11, %r8
	movq	%r8, -88(%rsp)                  # 8-byte Spill
	movq	136(%rdx), %r8
	addq	%r11, %r8
	movq	%r8, -64(%rsp)                  # 8-byte Spill
	movq	144(%rdx), %r8
	addq	%rdi, %r8
	movq	%r8, -56(%rsp)                  # 8-byte Spill
	movq	152(%rdx), %rbx
	addq	%r11, %rbx
	movq	160(%rdx), %r8
	addq	%rcx, %r8
	movq	%r8, -48(%rsp)                  # 8-byte Spill
	movq	168(%rdx), %r8
	addq	%rcx, %r8
	movq	%r8, -40(%rsp)                  # 8-byte Spill
	addq	176(%rdx), %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	184(%rdx), %r8
	addq	%rax, %r8
	movq	192(%rdx), %rcx
	addq	%rdi, %rcx
	addq	200(%rdx), %r11
	addq	208(%rdx), %rdi
	addq	216(%rdx), %rax
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 16(%rsp)                    # 8-byte Folded Reload
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	%rdi, -16(%rsp)                 # 8-byte Spill
	movq	%r11, -24(%rsp)                 # 8-byte Spill
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	16(%rsp)                        # 8-byte Folded Spill
	movq	$-1, 96(%rsp)                   # 8-byte Folded Spill
	movq	$-2, 104(%rsp)                  # 8-byte Folded Spill
	movq	-128(%rsp), %r11                # 8-byte Reload
	movq	-120(%rsp), %rdx                # 8-byte Reload
	movq	%r14, 144(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rdi                # 8-byte Reload
	movq	-104(%rsp), %rax                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	(%rsp), %r14                    # 8-byte Reload
	addq	%r14, %r14
	movq	%r14, -128(%rsp)                # 8-byte Spill
	movq	(%rsp), %r14                    # 8-byte Reload
	shrq	$3, %r14
	xorq	-128(%rsp), %r14                # 8-byte Folded Reload
	addq	%r11, %r14
	movq	%r14, -112(%rsp)                # 8-byte Spill
	leaq	(,%r11,4), %r14
	shrq	$4, %r11
	xorq	%r14, %r11
	movq	-96(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %r11
	movq	%r11, -120(%rsp)                # 8-byte Spill
	leaq	(,%r14,8), %r11
	shrq	$5, %r14
	xorq	%r11, %r14
	movq	%r14, %r11
	movq	-72(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %r11
	movq	%r11, 176(%rsp)                 # 8-byte Spill
	movq	%r14, %r11
	shlq	$4, %r11
	shrq	$6, %r14
	xorq	%r11, %r14
	movq	%r14, %r11
	movq	-80(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %r11
	movq	%r11, 168(%rsp)                 # 8-byte Spill
	movq	%r14, %r11
	shlq	$5, %r11
	shrq	$7, %r14
	xorq	%r11, %r14
	movq	%r14, %r11
	addq	%rax, %r11
	movq	%r11, 160(%rsp)                 # 8-byte Spill
	leaq	(%rax,%rax), %r11
	shrq	$8, %rax
	xorq	%r11, %rax
	movq	144(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	leaq	(,%r11,4), %r14
	shrq	$9, %r11
	xorq	%r14, %r11
	addq	%r9, %r11
	movq	%r11, 152(%rsp)                 # 8-byte Spill
	leaq	(,%r9,8), %r11
	shrq	$3, %r9
	xorq	%r11, %r9
	addq	%r12, %r9
	movq	%r12, %r11
	shlq	$4, %r11
	shrq	$4, %r12
	xorq	%r11, %r12
	addq	%rbp, %r12
	movq	%rbp, %r11
	shlq	$5, %r11
	shrq	$5, %rbp
	xorq	%r11, %rbp
	addq	%r10, %rbp
	leaq	(%r10,%r10), %r11
	shrq	$6, %r10
	xorq	%r11, %r10
	addq	%rdi, %r10
	leaq	(,%rdi,4), %r11
	shrq	$7, %rdi
	xorq	%r11, %rdi
	addq	%rdx, %rdi
	leaq	(,%rdx,8), %r11
	shrq	$8, %rdx
	xorq	%r11, %rdx
	addq	%r15, %rdx
	movq	%r15, %r11
	shlq	$4, %r11
	shrq	$9, %r15
	xorq	%r11, %r15
	addq	%rsi, %r15
	movq	%rsi, %r11
	shlq	$5, %r11
	shrq	$3, %rsi
	xorq	%r11, %rsi
	addq	%r13, %rsi
	leaq	(,%r13,2), %r11
	shrq	$4, %r13
	xorq	%r11, %r13
	movq	-88(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %r13
	leaq	(,%r11,4), %r14
	shrq	$5, %r11
	xorq	%r14, %r11
	movq	-64(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %r11
	movq	%r11, 88(%rsp)                  # 8-byte Spill
	leaq	(,%r14,8), %r11
	shrq	$6, %r14
	xorq	%r11, %r14
	movq	-56(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %r14
	movq	%r14, 80(%rsp)                  # 8-byte Spill
	movq	%r11, %r14
	shlq	$4, %r14
	shrq	$7, %r11
	xorq	%r14, %r11
	addq	%rbx, %r11
	movq	%r11, 72(%rsp)                  # 8-byte Spill
	movq	%rbx, %r11
	shlq	$5, %r11
	shrq	$8, %rbx
	xorq	%r11, %rbx
	movq	-48(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rbx
	leaq	(%r11,%r11), %r14
	shrq	$9, %r11
	xorq	%r14, %r11
	movq	-40(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %r11
	movq	%r11, 64(%rsp)                  # 8-byte Spill
	leaq	(,%r14,4), %r11
	shrq	$3, %r14
	xorq	%r11, %r14
	movq	-32(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %r14
	movq	%r14, 56(%rsp)                  # 8-byte Spill
	leaq	(,%r11,8), %r14
	shrq	$4, %r11
	xorq	%r14, %r11
	addq	%r8, %r11
	movq	%r11, 48(%rsp)                  # 8-byte Spill
	movq	%r8, %r11
	shlq	$4, %r11
	shrq	$5, %r8
	xorq	%r11, %r8
	addq	%rcx, %r8
	movq	%rcx, %r11
	shlq	$5, %r11
	shrq	$6, %rcx
	xorq	%r11, %rcx
	movq	-24(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	leaq	(%r11,%r11), %r14
	shrq	$7, %r11
	xorq	%r14, %r11
	movq	-16(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %r11
	movq	%r11, 24(%rsp)                  # 8-byte Spill
	leaq	(,%r14,4), %r11
	shrq	$8, %r14
	xorq	%r11, %r14
	movq	-8(%rsp), %r11                  # 8-byte Reload
	addq	%r11, %r14
	movq	%r14, 32(%rsp)                  # 8-byte Spill
	leaq	(,%r11,8), %r14
	shrq	$9, %r11
	xorq	%r14, %r11
	movq	-112(%rsp), %r14                # 8-byte Reload
	movq	%r11, 8(%rsp)                   # 8-byte Spill
	leaq	(%r14,%r11), %rax
	movq	104(%rsp), %r11                 # 8-byte Reload
	leaq	2(%r11,%rax), %r11
	movq	%r11, -8(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rcx,%r14), %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	-120(%rsp), %r11                # 8-byte Reload
	movq	%rcx, %r14
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -128(%rsp)                # 8-byte Spill
	movq	176(%rsp), %r11                 # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -96(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %r11                 # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -72(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %r11                 # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	leaq	1(%rcx,%rax), %rax
	movq	152(%rsp), %r11                 # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, 144(%rsp)                 # 8-byte Spill
	movq	%r9, 232(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r9), %r9
	movq	%r12, 224(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r12), %r12
	movq	%rbp, 216(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rbp), %rbp
	movq	%r10, 208(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r10), %r10
	movq	%rdi, 200(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rdi), %rdi
	movq	%rdx, 136(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rdx), %rdx
	movq	%r15, 192(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r15), %r15
	movq	%rsi, 128(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rsi), %rsi
	movq	%r13, 184(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r13), %r13
	movq	88(%rsp), %r11                  # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -88(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %r11                  # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -64(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %r11                  # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -56(%rsp)                 # 8-byte Spill
	movq	%rbx, 120(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rbx), %rbx
	movq	64(%rsp), %r11                  # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -48(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %r11                  # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -40(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %r11                  # 8-byte Reload
	leaq	1(%rcx,%r11), %r11
	movq	%r11, -32(%rsp)                 # 8-byte Spill
	movq	%r8, 112(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r8), %r8
	movq	40(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%r14,%rcx), %rcx
	movq	24(%rsp), %r11                  # 8-byte Reload
	leaq	1(%r14,%r11), %r11
	movq	%r11, -24(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %r11                  # 8-byte Reload
	leaq	1(%r14,%r11), %r11
	movq	%r11, -16(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %r11                  # 8-byte Reload
	addq	%r14, %r11
	incq	%r11
	movq	%r11, 240(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %r11                # 8-byte Reload
	incq	%r14
	movq	%r14, 96(%rsp)                  # 8-byte Spill
	addq	$2, 104(%rsp)                   # 8-byte Folded Spill
	cmpq	$-1, 240(%rsp)                  # 8-byte Folded Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	8(%rsp), %rax                   # 8-byte Reload
	addq	104(%rsp), %rax                 # 8-byte Folded Reload
	movq	%rax, %rbx
	movq	96(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, 32(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 24(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 112(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 56(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 64(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 120(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, 72(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 80(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 88(%rsp)                  # 8-byte Folded Spill
	movq	184(%rsp), %r13                 # 8-byte Reload
	addq	%rdx, %r13
	addq	%rdx, 128(%rsp)                 # 8-byte Folded Spill
	movq	192(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	addq	%rdx, 136(%rsp)                 # 8-byte Folded Spill
	movq	200(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	movq	208(%rsp), %r10                 # 8-byte Reload
	addq	%rdx, %r10
	movq	216(%rsp), %rbp                 # 8-byte Reload
	addq	%rdx, %rbp
	movq	224(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	movq	232(%rsp), %r9                  # 8-byte Reload
	addq	%rdx, %r9
	movq	152(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	addq	%rdx, -104(%rsp)                # 8-byte Folded Spill
	movq	160(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	168(%rsp), %r8                  # 8-byte Reload
	addq	%rdx, %r8
	movq	176(%rsp), %rdi                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rdx
	addq	%rax, %rbx
	movq	%rbx, 8(%rsp)                   # 8-byte Spill
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	%r8, -72(%rsp)                  # 8-byte Spill
	movq	%rsi, -80(%rsp)                 # 8-byte Spill
	movq	%r11, -112(%rsp)                # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	128(%rsp), %rsi                 # 8-byte Reload
	movq	88(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	120(%rsp), %rbx                 # 8-byte Reload
	movq	64(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %r8                  # 8-byte Reload
	movq	40(%rsp), %rcx                  # 8-byte Reload
	movq	24(%rsp), %rdi                  # 8-byte Reload
	movq	%rdi, -24(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %r11                # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	-104(%rsp), %r11                # 8-byte Reload
	movq	(%rsp), %rdx                    # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%rdx,%rdx,2), %rax
	movq	-128(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%rax, %rdx
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	leaq	(,%rdi,8), %rax
	subq	%rdi, %rax
	xorq	%rdx, %rax
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdi
	leaq	(%rdx,%rdi,2), %rdi
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rdx
	xorq	%rdx, %rdi
	xorq	%rax, %rdi
	leaq	(%r11,%r11,2), %rax
	leaq	(%r11,%rax,4), %rax
	leaq	(%r14,%r14,4), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rax, %rdx
	movq	%r9, %r11
	shlq	$4, %r11
	addq	%r9, %r11
	xorq	%rdx, %r11
	xorq	%rdi, %r11
	leaq	(%r12,%r12,8), %rax
	leaq	(%r12,%rax,2), %rax
	leaq	(,%rbp,4), %rdx
	addq	%rbp, %rdx
	leaq	(,%rdx,4), %rdx
	addq	%rbp, %rdx
	xorq	%rax, %rdx
	leaq	(%r10,%r10,2), %rax
	shlq	$3, %rax
	subq	%r10, %rax
	xorq	%rdx, %rax
	xorq	%r11, %rax
	movq	-112(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%rdx,%rdx,4), %rdi
	movq	-120(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rdi, %rdx
	leaq	(%r15,%r15,8), %rdi
	leaq	(%rdi,%rdi,2), %rdi
	addq	%r15, %r15
	addq	%rdi, %r15
	xorq	%rdx, %r15
	movq	%rsi, %rdx
	shlq	$5, %rdx
	subq	%rsi, %rdx
	xorq	%r15, %rdx
	movq	%r13, %rsi
	shlq	$5, %rsi
	addq	%r13, %rsi
	xorq	%rdx, %rsi
	xorq	%rax, %rsi
	movq	-64(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rdx
	leaq	(%rax,%rdx,4), %rax
	imulq	$35, -88(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$39, -56(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	leaq	(%rbx,%rbx,4), %rax
	leaq	(%rbx,%rax,8), %rax
	xorq	%rdx, %rax
	imulq	$43, -48(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	xorq	%rsi, %rdx
	movq	-40(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, -32(%rsp), %rsi            # 8-byte Folded Reload
	xorq	%rax, %rsi
	imulq	$49, %r8, %rax
	xorq	%rsi, %rax
	imulq	$51, %rcx, %rcx
	xorq	%rax, %rcx
	imulq	$53, -24(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$55, -16(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%rdx, %rcx
	imulq	$57, -8(%rsp), %rax             # 8-byte Folded Reload
	xorq	%rcx, %rax
	addq	$248, %rsp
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
