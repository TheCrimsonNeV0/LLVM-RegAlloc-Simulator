	.file	"pressure_14.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	subq	$136, %rsp
	.cfi_def_cfa_offset 144
	movq	%rdx, %rcx
	movq	%rsi, %rax
	movq	%rdi, %rdx
	movq	%rdx, 96(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	(%rcx), %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	-40(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -40(%rsp)                 # 8-byte Spill
	movq	%rax, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	shlq	$4, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	8(%rcx), %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-64(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	movq	16(%rcx), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	-104(%rsp), %rsi                # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -104(%rsp)                # 8-byte Spill
	leaq	(%rax,%rax,2), %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	24(%rcx), %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	movq	-56(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -56(%rsp)                 # 8-byte Spill
	movq	32(%rcx), %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	movq	40(%rcx), %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-88(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -88(%rsp)                 # 8-byte Spill
	movq	48(%rcx), %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-48(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -48(%rsp)                 # 8-byte Spill
	movq	56(%rcx), %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -80(%rsp)                 # 8-byte Spill
	leaq	(%rax,%rax,4), %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rax                 # 8-byte Reload
	addq	64(%rcx), %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	72(%rcx), %rsi
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rsi
	movq	80(%rcx), %rax
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	88(%rcx), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	96(%rcx), %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	104(%rcx), %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	movq	96(%rsp), %rcx                  # 8-byte Reload
	testq	%rcx, %rcx
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	movq	96(%rsp), %rcx                  # 8-byte Reload
	negq	%rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	movq	$-1, %rcx
	movq	$-2, %rdx
	movq	%rdx, 104(%rsp)                 # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	-40(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi), %rdx
	movq	-40(%rsp), %rdi                 # 8-byte Reload
	shrq	$3, %rdi
	movq	%rdi, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rdx                  # 8-byte Reload
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	leaq	(,%rdi,4), %rdx
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	shrq	$4, %rdi
	movq	%rdi, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	movq	-104(%rsp), %rdi                # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rdi                # 8-byte Reload
	leaq	(,%rdi,8), %rdx
	movq	-104(%rsp), %rdi                # 8-byte Reload
	shrq	$5, %rdi
	movq	%rdi, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rdi                # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rdi                # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	shlq	$4, %rdx
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	shrq	$6, %rdi
	movq	%rdi, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	shlq	$5, %rdx
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	shrq	$7, %rdi
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi), %rdx
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	shrq	$8, %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	leaq	(,%rdi,4), %rdx
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	shrq	$9, %rdi
	movq	%rdi, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdx                  # 8-byte Reload
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	leaq	(,%rdi,8), %rdx
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	shrq	$3, %rdi
	movq	%rdi, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rdx                  # 8-byte Reload
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	shlq	$4, %rdx
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	shrq	$4, %rdi
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdx, %rdi
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rdx                   # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	%rsi, %rdx
	shlq	$5, %rdx
	shrq	$5, %rsi
	xorq	%rdx, %rsi
	movq	%rsi, %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rdx                    # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	leaq	(%rax,%rax), %rdx
	shrq	$6, %rax
	xorq	%rdx, %rax
	movq	%rax, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %rax                  # 8-byte Reload
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,4), %rax
	movq	-112(%rsp), %rdx                # 8-byte Reload
	shrq	$7, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rax                 # 8-byte Reload
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,8), %rax
	movq	-120(%rsp), %rdx                # 8-byte Reload
	shrq	$8, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rax                 # 8-byte Reload
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rax
	shlq	$4, %rax
	movq	-128(%rsp), %rdx                # 8-byte Reload
	shrq	$9, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rsi                # 8-byte Reload
	movq	%rsi, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	movq	72(%rsp), %rsi                  # 8-byte Reload
	leaq	(%rsi,%rdx), %rax
	movq	104(%rsp), %rdx                 # 8-byte Reload
	leaq	2(%rdx,%rax), %rsi
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	leaq	1(%rcx,%rax), %rsi
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rcx,%rdx), %rax
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdi
	movq	%rdi, -112(%rsp)                # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdi
	movq	%rdi, -120(%rsp)                # 8-byte Spill
	movq	96(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rcx), %rdx
	incq	%rdx
	incq	%rcx
	movq	104(%rsp), %rdi                 # 8-byte Reload
	addq	$2, %rdi
	movq	%rdi, 104(%rsp)                 # 8-byte Spill
	cmpq	$-1, %rdx
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-32(%rsp), %rax                 # 8-byte Reload
	movq	104(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-8(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	addq	%rax, %rcx
	movq	-32(%rsp), %rax                 # 8-byte Reload
	movq	72(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	%rcx, %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	movq	%rax, %rsi
	movq	-8(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rax
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
.LBB0_4:                                # %for.cond.cleanup
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rcx
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rdx
	movq	%rdx, 112(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 112(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,8), %rcx
	movq	-104(%rsp), %rdx                # 8-byte Reload
	subq	%rdx, %rcx
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,8), %rdx
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	112(%rsp), %rcx                 # 8-byte Reload
	movq	88(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rcx,2), %rdx
	movq	%rdx, 128(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rcx
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rcx,4), %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	128(%rsp), %rcx                 # 8-byte Reload
	movq	80(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rcx                  # 8-byte Reload
	movq	80(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	leaq	(%rcx,%rcx,2), %rdx
	movq	%rdx, 120(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$4, %rcx
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	120(%rsp), %rdx                 # 8-byte Reload
	xorq	%rdx, %rcx
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,8), %rdx
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdx,2), %rdx
	xorq	%rcx, %rdx
	movq	80(%rsp), %rcx                  # 8-byte Reload
	xorq	%rcx, %rdx
	leaq	(%rsi,%rsi,4), %rcx
	leaq	(%rsi,%rcx,4), %rcx
	leaq	(%rax,%rax,2), %rsi
	shlq	$3, %rsi
	subq	%rax, %rsi
	xorq	%rcx, %rsi
	movq	-112(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rax,%rax,4), %rax
	xorq	%rsi, %rax
	movq	-120(%rsp), %rsi                # 8-byte Reload
	leaq	(%rsi,%rsi,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	xorq	%rax, %rcx
	xorq	%rdx, %rcx
	movq	-128(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rax
	leaq	(%rax,%rax,2), %rax
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	addq	$136, %rsp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
