	.file	"pressure_28.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	subq	$384, %rsp                      # imm = 0x180
	.cfi_def_cfa_offset 392
	movq	%rdx, %rcx
	movq	%rsi, %rax
	movq	%rdi, %rdx
	movq	%rdx, 352(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	(%rcx), %rdx
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	88(%rsp), %rsi                  # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 88(%rsp)                  # 8-byte Spill
	movq	8(%rcx), %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	(%rsp), %rsi                    # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, (%rsp)                    # 8-byte Spill
	leaq	(%rax,%rax,2), %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	16(%rcx), %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	movq	-88(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -88(%rsp)                 # 8-byte Spill
	movq	%rax, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	shlq	$4, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	24(%rcx), %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	8(%rsp), %rsi                   # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 8(%rsp)                   # 8-byte Spill
	movq	32(%rcx), %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, -80(%rsp)                 # 8-byte Spill
	leaq	(%rax,%rax,4), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	40(%rcx), %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	48(%rcx), %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	16(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	56(%rcx), %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	64(%rcx), %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	72(%rcx), %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	80(%rcx), %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	88(%rcx), %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	24(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	96(%rcx), %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	32(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	104(%rcx), %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	112(%rcx), %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	120(%rcx), %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	128(%rcx), %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	40(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	136(%rcx), %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	144(%rcx), %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	48(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	152(%rcx), %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	160(%rcx), %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	56(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	168(%rcx), %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	64(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	176(%rcx), %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	184(%rcx), %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	72(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	192(%rcx), %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	80(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	200(%rcx), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	208(%rcx), %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	addq	216(%rcx), %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	movq	352(%rsp), %rax                 # 8-byte Reload
	testq	%rax, %rax
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	movq	352(%rsp), %rax                 # 8-byte Reload
	negq	%rax
	movq	%rax, 352(%rsp)                 # 8-byte Spill
	movq	$-1, %rcx
	movq	$-2, %rax
	movq	%rax, 360(%rsp)                 # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	88(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx), %rax
	movq	88(%rsp), %rdx                  # 8-byte Reload
	shrq	$3, %rdx
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 328(%rsp)                 # 8-byte Spill
	movq	328(%rsp), %rax                 # 8-byte Reload
	movq	(%rsp), %rdx                    # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 328(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rdx                    # 8-byte Reload
	leaq	(,%rdx,4), %rax
	movq	(%rsp), %rdx                    # 8-byte Reload
	shrq	$4, %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rdx                    # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rdx                    # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 320(%rsp)                 # 8-byte Spill
	movq	320(%rsp), %rax                 # 8-byte Reload
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 320(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,8), %rax
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	shrq	$5, %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 312(%rsp)                 # 8-byte Spill
	movq	312(%rsp), %rax                 # 8-byte Reload
	movq	8(%rsp), %rdx                   # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 312(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rdx                   # 8-byte Reload
	movq	%rdx, %rax
	shlq	$4, %rax
	movq	8(%rsp), %rdx                   # 8-byte Reload
	shrq	$6, %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rdx                   # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rdx                   # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 304(%rsp)                 # 8-byte Spill
	movq	304(%rsp), %rax                 # 8-byte Reload
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 304(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	shlq	$5, %rax
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	shrq	$7, %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 296(%rsp)                 # 8-byte Spill
	movq	296(%rsp), %rax                 # 8-byte Reload
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 296(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx), %rax
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	shrq	$8, %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 288(%rsp)                 # 8-byte Spill
	movq	288(%rsp), %rax                 # 8-byte Reload
	movq	16(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 288(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,4), %rax
	movq	16(%rsp), %rdx                  # 8-byte Reload
	shrq	$9, %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 280(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rax                 # 8-byte Reload
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 280(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,8), %rax
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	shrq	$3, %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 272(%rsp)                 # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 272(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	shlq	$4, %rax
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	shrq	$4, %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 264(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 264(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	shlq	$5, %rax
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	shrq	$5, %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 256(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 256(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx), %rax
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	shrq	$6, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 248(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	movq	24(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 248(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,4), %rax
	movq	24(%rsp), %rdx                  # 8-byte Reload
	shrq	$7, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 240(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	movq	32(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 240(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,8), %rax
	movq	32(%rsp), %rdx                  # 8-byte Reload
	shrq	$8, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 232(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 232(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rax
	shlq	$4, %rax
	movq	-120(%rsp), %rdx                # 8-byte Reload
	shrq	$9, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 224(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 224(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	shlq	$5, %rax
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	shrq	$3, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 216(%rsp)                 # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 216(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx), %rax
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	shrq	$4, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 208(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	movq	40(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 208(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,4), %rax
	movq	40(%rsp), %rdx                  # 8-byte Reload
	shrq	$5, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 200(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 200(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,8), %rax
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	shrq	$6, %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 192(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rax                 # 8-byte Reload
	movq	48(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 192(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	shlq	$4, %rax
	movq	48(%rsp), %rdx                  # 8-byte Reload
	shrq	$7, %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 184(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 184(%rsp)                 # 8-byte Spill
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	shlq	$5, %rax
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	shrq	$8, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	movq	56(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx), %rax
	movq	56(%rsp), %rdx                  # 8-byte Reload
	shrq	$9, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	movq	64(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,4), %rax
	movq	64(%rsp), %rdx                  # 8-byte Reload
	shrq	$3, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	movq	-104(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,8), %rax
	movq	-104(%rsp), %rdx                # 8-byte Reload
	shrq	$4, %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	movq	72(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	shlq	$4, %rax
	movq	72(%rsp), %rdx                  # 8-byte Reload
	shrq	$5, %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	movq	80(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	shlq	$5, %rax
	movq	80(%rsp), %rdx                  # 8-byte Reload
	shrq	$6, %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx), %rax
	movq	-112(%rsp), %rdx                # 8-byte Reload
	shrq	$7, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,4), %rax
	movq	-128(%rsp), %rdx                # 8-byte Reload
	shrq	$8, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,8), %rax
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	shrq	$9, %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	movq	%rsi, %rdx
	movq	%rdx, 112(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 112(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rdx                 # 8-byte Reload
	movq	328(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rdx), %rax
	movq	360(%rsp), %rdx                 # 8-byte Reload
	leaq	2(%rdx,%rax), %rsi
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	movq	328(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	movq	320(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	312(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	304(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	296(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	288(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	192(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	352(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rcx), %rax
	incq	%rax
	incq	%rcx
	movq	360(%rsp), %rdx                 # 8-byte Reload
	addq	$2, %rdx
	movq	%rdx, 360(%rsp)                 # 8-byte Spill
	cmpq	$-1, %rax
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	360(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 184(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 192(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 200(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 208(%rsp)                 # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 216(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 224(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 232(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 240(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 248(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 256(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 264(%rsp)                 # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 272(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 280(%rsp)                 # 8-byte Spill
	movq	288(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 288(%rsp)                 # 8-byte Spill
	movq	296(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 296(%rsp)                 # 8-byte Spill
	movq	304(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 304(%rsp)                 # 8-byte Spill
	movq	312(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 312(%rsp)                 # 8-byte Spill
	movq	320(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 320(%rsp)                 # 8-byte Spill
	movq	328(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rcx
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	328(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	movq	%rcx, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	320(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	312(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	304(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	296(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	288(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	192(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
.LBB0_4:                                # %for.cond.cleanup
	movq	88(%rsp), %rax                  # 8-byte Reload
	leaq	(%rax,%rax,2), %rcx
	movq	(%rsp), %rdx                    # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rax
	xorq	%rcx, %rax
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,8), %rcx
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	subq	%rdx, %rcx
	xorq	%rax, %rcx
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rax
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rax,2), %rdx
	movq	%rdx, 344(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rdx                   # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rax
	movq	344(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 344(%rsp)                 # 8-byte Spill
	movq	344(%rsp), %rax                 # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, 344(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,2), %rax
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rax,4), %rcx
	movq	16(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rax
	leaq	(%rax,%rax,2), %rax
	xorq	%rcx, %rax
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$4, %rcx
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	xorq	%rax, %rcx
	movq	344(%rsp), %rax                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rax
	movq	-56(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rax,2), %rdx
	movq	%rdx, 376(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rax
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rax,4), %rax
	movq	376(%rsp), %rdx                 # 8-byte Reload
	xorq	%rdx, %rax
	movq	-40(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rsi,2), %rdx
	movq	%rdx, 104(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rdx                 # 8-byte Reload
	shlq	$3, %rdx
	movq	%rdx, 104(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rdx                 # 8-byte Reload
	movq	-40(%rsp), %rsi                 # 8-byte Reload
	subq	%rsi, %rdx
	movq	%rdx, 104(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rdx                 # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 104(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rax,%rax,4), %rax
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	xorq	%rax, %rcx
	movq	-120(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rax
	leaq	(%rax,%rax,2), %rax
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	-32(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	shlq	$5, %rcx
	movq	-32(%rsp), %rax                 # 8-byte Reload
	subq	%rax, %rcx
	movq	-120(%rsp), %rax                # 8-byte Reload
	xorq	%rax, %rcx
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	shlq	$5, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	96(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rax
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rax,4), %rcx
	movq	40(%rsp), %rdx                  # 8-byte Reload
	imulq	$35, %rdx, %rax
	xorq	%rax, %rcx
	movq	48(%rsp), %rdx                  # 8-byte Reload
	imulq	$39, %rdx, %rax
	xorq	%rcx, %rax
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rcx,8), %rcx
	xorq	%rax, %rcx
	movq	56(%rsp), %rdx                  # 8-byte Reload
	imulq	$43, %rdx, %rax
	movq	%rax, 336(%rsp)                 # 8-byte Spill
	movq	336(%rsp), %rax                 # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, 336(%rsp)                 # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	movq	336(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 336(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rax
	leaq	(%rax,%rax,4), %rax
	movq	-104(%rsp), %rdx                # 8-byte Reload
	imulq	$47, %rdx, %rcx
	xorq	%rax, %rcx
	movq	72(%rsp), %rdx                  # 8-byte Reload
	imulq	$49, %rdx, %rax
	xorq	%rcx, %rax
	movq	80(%rsp), %rdx                  # 8-byte Reload
	imulq	$51, %rdx, %rcx
	xorq	%rax, %rcx
	movq	-112(%rsp), %rdx                # 8-byte Reload
	imulq	$53, %rdx, %rax
	movq	%rax, 368(%rsp)                 # 8-byte Spill
	movq	368(%rsp), %rax                 # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, 368(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	imulq	$55, %rcx, %rax
	movq	368(%rsp), %rcx                 # 8-byte Reload
	xorq	%rcx, %rax
	movq	336(%rsp), %rcx                 # 8-byte Reload
	xorq	%rcx, %rax
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	imulq	$57, %rdx, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	addq	$384, %rsp                      # imm = 0x180
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
