	.file	"pressure_14.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	subq	$168, %rsp
	.cfi_def_cfa_offset 176
	movq	%rdx, %rax
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	movq	%rdx, 120(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	(%rax), %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	-24(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -24(%rsp)                 # 8-byte Spill
	movq	%rcx, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	shlq	$4, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	8(%rax), %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-48(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -48(%rsp)                 # 8-byte Spill
	movq	16(%rax), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	-104(%rsp), %rsi                # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -104(%rsp)                # 8-byte Spill
	leaq	(%rcx,%rcx,2), %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	24(%rax), %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	movq	-40(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -40(%rsp)                 # 8-byte Spill
	movq	32(%rax), %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	movq	40(%rax), %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-88(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -88(%rsp)                 # 8-byte Spill
	movq	48(%rax), %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -32(%rsp)                 # 8-byte Spill
	movq	56(%rax), %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -80(%rsp)                 # 8-byte Spill
	leaq	(%rcx,%rcx,4), %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rcx                 # 8-byte Reload
	addq	64(%rax), %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	72(%rax), %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	80(%rax), %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rcx                # 8-byte Reload
	addq	88(%rax), %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	96(%rax), %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	104(%rax), %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	movq	120(%rsp), %rax                 # 8-byte Reload
	testq	%rax, %rax
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	movq	120(%rsp), %rax                 # 8-byte Reload
	negq	%rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	$-1, %rax
	movq	$-2, %rcx
	movq	%rcx, 128(%rsp)                 # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx), %rcx
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	shrq	$3, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rcx                  # 8-byte Reload
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,4), %rcx
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	shrq	$4, %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rcx                  # 8-byte Reload
	movq	-104(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,8), %rcx
	movq	-104(%rsp), %rdx                # 8-byte Reload
	shrq	$5, %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rcx                  # 8-byte Reload
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$4, %rcx
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	shrq	$6, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rcx                  # 8-byte Reload
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$5, %rcx
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	shrq	$7, %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rcx                  # 8-byte Reload
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx), %rcx
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	shrq	$8, %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rcx                  # 8-byte Reload
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,4), %rcx
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	shrq	$9, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rcx                  # 8-byte Reload
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,8), %rcx
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	shrq	$3, %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rcx                  # 8-byte Reload
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$4, %rcx
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	shrq	$4, %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$5, %rcx
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	shrq	$5, %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rcx                  # 8-byte Reload
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx), %rcx
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	shrq	$6, %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rcx                   # 8-byte Reload
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,4), %rcx
	movq	-112(%rsp), %rdx                # 8-byte Reload
	shrq	$7, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rcx                    # 8-byte Reload
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,8), %rcx
	movq	-120(%rsp), %rdx                # 8-byte Reload
	shrq	$8, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %rcx                  # 8-byte Reload
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$4, %rcx
	movq	-128(%rsp), %rdx                # 8-byte Reload
	shrq	$9, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rsi                # 8-byte Reload
	movq	%rsi, %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	movq	88(%rsp), %rsi                  # 8-byte Reload
	leaq	(%rsi,%rdx), %rcx
	movq	128(%rsp), %rdx                 # 8-byte Reload
	leaq	2(%rdx,%rcx), %rsi
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	88(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	64(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rcx                   # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rcx                    # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-8(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rax,%rcx), %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	120(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rax), %rcx
	incq	%rcx
	incq	%rax
	movq	128(%rsp), %rdx                 # 8-byte Reload
	addq	$2, %rdx
	movq	%rdx, 128(%rsp)                 # 8-byte Spill
	cmpq	$-1, %rcx
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	movq	128(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	-8(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	(%rsp), %rcx                    # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	8(%rsp), %rcx                   # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	16(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	movq	88(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	%rax, %rcx
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	-8(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	-16(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
.LBB0_4:                                # %for.cond.cleanup
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,2), %rax
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	movq	%rcx, 136(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 136(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rcx                # 8-byte Reload
	leaq	(,%rcx,8), %rax
	movq	-104(%rsp), %rcx                # 8-byte Reload
	subq	%rcx, %rax
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rcx
	movq	%rcx, 112(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 112(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	movq	112(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 112(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rax,2), %rcx
	movq	%rcx, 160(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,2), %rax
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rax,4), %rcx
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	movq	104(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	104(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rax,%rax,2), %rcx
	movq	%rcx, 152(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rax
	shlq	$4, %rax
	movq	-80(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	152(%rsp), %rcx                 # 8-byte Reload
	xorq	%rcx, %rax
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rcx
	movq	-72(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rcx,2), %rdx
	movq	%rdx, 96(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	96(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	movq	-64(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rax,4), %rcx
	movq	%rcx, 144(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,2), %rax
	shlq	$3, %rax
	movq	-56(%rsp), %rcx                 # 8-byte Reload
	subq	%rcx, %rax
	movq	144(%rsp), %rcx                 # 8-byte Reload
	xorq	%rcx, %rax
	movq	-112(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	xorq	%rax, %rcx
	movq	-120(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rax
	leaq	(%rax,%rax,2), %rax
	xorq	%rcx, %rax
	movq	96(%rsp), %rcx                  # 8-byte Reload
	xorq	%rcx, %rax
	movq	-128(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	addq	$168, %rsp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
