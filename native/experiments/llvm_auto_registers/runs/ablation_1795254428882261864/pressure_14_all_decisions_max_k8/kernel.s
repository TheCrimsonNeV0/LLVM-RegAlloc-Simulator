	.file	"pressure_14.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	subq	$80, %rsp
	.cfi_def_cfa_offset 88
	movq	%rdx, %r10
	movq	%rsi, %rdx
	movq	%rdi, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	(%r10), %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-72(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	%rsi, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	shlq	$4, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	8(%r10), %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	-88(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	16(%r10), %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-104(%rsp), %rcx                # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	24(%r10), %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	-80(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	32(%r10), %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	-96(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	40(%r10), %rdi
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rdi
	movq	48(%r10), %rsi
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rsi
	movq	56(%r10), %rcx
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rcx
	leaq	(%rdx,%rdx,4), %rdx
	addq	64(%r10), %rdx
	movq	72(%r10), %r8
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	%rax, %r8
	movq	80(%r10), %r9
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	%rax, %r9
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	88(%r10), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	96(%r10), %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	104(%r10), %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	movq	56(%rsp), %rax                  # 8-byte Reload
	testq	%rax, %rax
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	movq	56(%rsp), %rax                  # 8-byte Reload
	negq	%rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	$-1, %r10
	movq	$-2, %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	-72(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11), %rax
	movq	-72(%rsp), %r11                 # 8-byte Reload
	shrq	$3, %r11
	movq	%r11, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	movq	-88(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	movq	-88(%rsp), %r11                 # 8-byte Reload
	leaq	(,%r11,4), %rax
	movq	-88(%rsp), %r11                 # 8-byte Reload
	shrq	$4, %r11
	movq	%r11, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	-104(%rsp), %r11                # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %r11                # 8-byte Reload
	leaq	(,%r11,8), %rax
	movq	-104(%rsp), %r11                # 8-byte Reload
	shrq	$5, %r11
	movq	%r11, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %r11                # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %r11                # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	-80(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	movq	-80(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	shlq	$4, %rax
	movq	-80(%rsp), %r11                 # 8-byte Reload
	shrq	$6, %r11
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	movq	-96(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	-96(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	shlq	$5, %rax
	movq	-96(%rsp), %r11                 # 8-byte Reload
	shrq	$7, %r11
	movq	%r11, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	addq	%rdi, %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	leaq	(%rdi,%rdi), %rax
	shrq	$8, %rdi
	xorq	%rax, %rdi
	movq	%rdi, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	leaq	(,%rsi,4), %rax
	shrq	$9, %rsi
	xorq	%rax, %rsi
	movq	%rsi, %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	leaq	(,%rcx,8), %rax
	shrq	$3, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rax                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	%rdx, %rax
	shlq	$4, %rax
	shrq	$4, %rdx
	xorq	%rax, %rdx
	movq	%rdx, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rax                 # 8-byte Reload
	addq	%r8, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	%r8, %rax
	shlq	$5, %rax
	shrq	$5, %r8
	xorq	%rax, %r8
	movq	%r8, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rax                 # 8-byte Reload
	addq	%r9, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	leaq	(%r9,%r9), %rax
	shrq	$6, %r9
	xorq	%rax, %r9
	movq	%r9, %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rax                 # 8-byte Reload
	movq	-112(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rcx                # 8-byte Reload
	leaq	(,%rcx,4), %rax
	movq	-112(%rsp), %rcx                # 8-byte Reload
	shrq	$7, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rcx                # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rax                 # 8-byte Reload
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	leaq	(,%rcx,8), %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	shrq	$8, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rax                 # 8-byte Reload
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	shlq	$4, %rax
	movq	-128(%rsp), %rcx                # 8-byte Reload
	shrq	$9, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rcx                 # 8-byte Reload
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rcx), %rax
	movq	64(%rsp), %rcx                  # 8-byte Reload
	leaq	2(%rcx,%rax), %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r10,%rax), %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r10,%rax), %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r10,%rax), %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r10,%rax), %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	leaq	1(%r10,%rax), %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	leaq	1(%r10,%rax), %rdi
	movq	-8(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r10,%rax), %rsi
	movq	-16(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r10,%rax), %rcx
	movq	-24(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r10,%rax), %rdx
	movq	-32(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r10,%rax), %r8
	movq	-40(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r10,%rax), %r9
	movq	-48(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r10,%rax), %r11
	movq	%r11, -112(%rsp)                # 8-byte Spill
	movq	-56(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r10,%rax), %r11
	movq	%r11, -120(%rsp)                # 8-byte Spill
	movq	56(%rsp), %r11                  # 8-byte Reload
	leaq	(%r11,%r10), %rax
	incq	%rax
	incq	%r10
	movq	64(%rsp), %r11                  # 8-byte Reload
	addq	$2, %r11
	movq	%r11, 64(%rsp)                  # 8-byte Spill
	cmpq	$-1, %rax
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-64(%rsp), %rax                 # 8-byte Reload
	movq	64(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rax                 # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rax                 # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rax                 # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rax                 # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rax                 # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rax                 # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-8(%rsp), %rax                  # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	addq	%rax, %r10
	movq	-64(%rsp), %rax                 # 8-byte Reload
	movq	40(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	%r10, %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	movq	%rax, %rdi
	movq	-8(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rsi
	movq	-16(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	-24(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rdx
	movq	-32(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r8
	movq	-40(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r9
	movq	-48(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r10
	movq	%r10, -112(%rsp)                # 8-byte Spill
	movq	-56(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r10
	movq	%r10, -120(%rsp)                # 8-byte Spill
	movq	-64(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r10
	movq	%r10, -128(%rsp)                # 8-byte Spill
.LBB0_4:                                # %for.cond.cleanup
	movq	-72(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,2), %r10
	movq	-88(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11,4), %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	xorq	%r10, %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	leaq	(,%rax,8), %r10
	movq	-104(%rsp), %rax                # 8-byte Reload
	subq	%rax, %r10
	movq	-80(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11,8), %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	xorq	%r10, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	movq	48(%rsp), %r10                  # 8-byte Reload
	xorq	%rax, %r10
	movq	%r10, 48(%rsp)                  # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,4), %r10
	movq	-96(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r10,2), %rax
	leaq	(%rdi,%rdi,2), %r10
	leaq	(%rdi,%r10,4), %rdi
	xorq	%rax, %rdi
	movq	48(%rsp), %rax                  # 8-byte Reload
	xorq	%rax, %rdi
	leaq	(%rsi,%rsi,4), %rax
	leaq	(%rax,%rax,2), %rax
	movq	%rcx, %rsi
	shlq	$4, %rsi
	addq	%rcx, %rsi
	xorq	%rax, %rsi
	leaq	(%rdx,%rdx,8), %rax
	leaq	(%rdx,%rax,2), %rax
	xorq	%rsi, %rax
	xorq	%rdi, %rax
	leaq	(%r8,%r8,4), %rcx
	leaq	(%r8,%rcx,4), %rcx
	leaq	(%r9,%r9,2), %rdx
	shlq	$3, %rdx
	subq	%r9, %rdx
	xorq	%rcx, %rdx
	movq	-112(%rsp), %rsi                # 8-byte Reload
	leaq	(%rsi,%rsi,4), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	xorq	%rdx, %rcx
	movq	-120(%rsp), %rsi                # 8-byte Reload
	leaq	(%rsi,%rsi,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rax
	leaq	(%rax,%rax,2), %rax
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	xorq	%rdx, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	addq	$80, %rsp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
