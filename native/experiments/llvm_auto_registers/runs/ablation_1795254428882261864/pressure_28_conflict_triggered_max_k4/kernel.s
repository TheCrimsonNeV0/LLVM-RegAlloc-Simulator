	.file	"pressure_28.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	subq	$352, %rsp                      # imm = 0x160
	.cfi_def_cfa_offset 360
	movq	%rdx, %r8
	movq	%rdi, %rcx
	movq	%rcx, 320(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	(%rdx), %rcx
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	72(%rsp), %rdx                  # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	8(%r8), %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	16(%r8), %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rcx                # 8-byte Reload
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	%rsi, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	shlq	$4, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rsi, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	24(%r8), %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	(%rsp), %rdx                    # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	32(%r8), %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rcx                # 8-byte Reload
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,4), %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	40(%r8), %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-80(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	48(%r8), %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	8(%rsp), %rcx                   # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	56(%r8), %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-72(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	64(%r8), %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	-64(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	72(%r8), %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-56(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	80(%r8), %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	-48(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	88(%r8), %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	16(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	96(%r8), %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	24(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	104(%r8), %rdx
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rdx
	movq	112(%r8), %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	120(%r8), %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	128(%r8), %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	32(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	136(%r8), %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	144(%r8), %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	40(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	152(%r8), %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	160(%r8), %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	48(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movq	168(%r8), %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	56(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	176(%r8), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	184(%r8), %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	64(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	192(%r8), %rax
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	200(%r8), %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	208(%r8), %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rcx                # 8-byte Reload
	addq	216(%r8), %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	movq	320(%rsp), %rcx                 # 8-byte Reload
	testq	%rcx, %rcx
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	movq	320(%rsp), %rcx                 # 8-byte Reload
	negq	%rcx
	movq	%rcx, 320(%rsp)                 # 8-byte Spill
	movq	$-1, %rsi
	movq	$-2, %rcx
	movq	%rcx, 328(%rsp)                 # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	72(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi), %rcx
	movq	72(%rsp), %rdi                  # 8-byte Reload
	shrq	$3, %rdi
	movq	%rdi, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rdi                  # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rdi                  # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 304(%rsp)                 # 8-byte Spill
	movq	304(%rsp), %rcx                 # 8-byte Reload
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 304(%rsp)                 # 8-byte Spill
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	leaq	(,%rdi,4), %rcx
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	shrq	$4, %rdi
	movq	%rdi, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 296(%rsp)                 # 8-byte Spill
	movq	296(%rsp), %rcx                 # 8-byte Reload
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 296(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	leaq	(,%rdi,8), %rcx
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	shrq	$5, %rdi
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 288(%rsp)                 # 8-byte Spill
	movq	288(%rsp), %rcx                 # 8-byte Reload
	movq	(%rsp), %rdi                    # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 288(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rdi                    # 8-byte Reload
	movq	%rdi, %rcx
	shlq	$4, %rcx
	movq	(%rsp), %rdi                    # 8-byte Reload
	shrq	$6, %rdi
	movq	%rdi, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rdi                    # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rdi                    # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 280(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rcx                 # 8-byte Reload
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 280(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	shlq	$5, %rcx
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	shrq	$7, %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 272(%rsp)                 # 8-byte Spill
	movq	272(%rsp), %rcx                 # 8-byte Reload
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 272(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi), %rcx
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	shrq	$8, %rdi
	movq	%rdi, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 264(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rcx                 # 8-byte Reload
	movq	8(%rsp), %rdi                   # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 264(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rdi                   # 8-byte Reload
	leaq	(,%rdi,4), %rcx
	movq	8(%rsp), %rdi                   # 8-byte Reload
	shrq	$9, %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rdi                   # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rdi                   # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 256(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rcx                 # 8-byte Reload
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 256(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	leaq	(,%rdi,8), %rcx
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	shrq	$3, %rdi
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 248(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rcx                 # 8-byte Reload
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 248(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	shlq	$4, %rcx
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	shrq	$4, %rdi
	movq	%rdi, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 240(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rcx                 # 8-byte Reload
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 240(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	shlq	$5, %rcx
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	shrq	$5, %rdi
	movq	%rdi, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 232(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rcx                 # 8-byte Reload
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 232(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi), %rcx
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	shrq	$6, %rdi
	movq	%rdi, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 224(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rcx                 # 8-byte Reload
	movq	16(%rsp), %rdi                  # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 224(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %rdi                  # 8-byte Reload
	leaq	(,%rdi,4), %rcx
	movq	16(%rsp), %rdi                  # 8-byte Reload
	shrq	$7, %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rdi                  # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rdi                  # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 216(%rsp)                 # 8-byte Spill
	movq	216(%rsp), %rcx                 # 8-byte Reload
	movq	24(%rsp), %rdi                  # 8-byte Reload
	addq	%rdi, %rcx
	movq	%rcx, 216(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rdi                  # 8-byte Reload
	leaq	(,%rdi,8), %rcx
	movq	24(%rsp), %rdi                  # 8-byte Reload
	shrq	$8, %rdi
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdi                  # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdi                  # 8-byte Reload
	movq	%rdi, %rcx
	movq	%rcx, 208(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rcx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 208(%rsp)                 # 8-byte Spill
	movq	%rdx, %rcx
	shlq	$4, %rcx
	shrq	$9, %rdx
	xorq	%rcx, %rdx
	movq	%rdx, %rcx
	movq	%rcx, 200(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rcx                 # 8-byte Reload
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 200(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$5, %rcx
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	shrq	$3, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 192(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rcx                 # 8-byte Reload
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 192(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx), %rcx
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	shrq	$4, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 184(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rcx                 # 8-byte Reload
	movq	32(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 184(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,4), %rcx
	movq	32(%rsp), %rdx                  # 8-byte Reload
	shrq	$5, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 176(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rcx                 # 8-byte Reload
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 176(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	leaq	(,%rdx,8), %rcx
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	shrq	$6, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 168(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rcx                 # 8-byte Reload
	movq	40(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 168(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$4, %rcx
	movq	40(%rsp), %rdx                  # 8-byte Reload
	shrq	$7, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 160(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rcx                 # 8-byte Reload
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 160(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$5, %rcx
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	shrq	$8, %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 152(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rcx                 # 8-byte Reload
	movq	48(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 152(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx), %rcx
	movq	48(%rsp), %rdx                  # 8-byte Reload
	shrq	$9, %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 144(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rcx                 # 8-byte Reload
	movq	56(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 144(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,4), %rcx
	movq	56(%rsp), %rdx                  # 8-byte Reload
	shrq	$3, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 136(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rcx                 # 8-byte Reload
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 136(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	leaq	(,%rdx,8), %rcx
	movq	-112(%rsp), %rdx                # 8-byte Reload
	shrq	$4, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 128(%rsp)                 # 8-byte Spill
	movq	128(%rsp), %rcx                 # 8-byte Reload
	movq	64(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rcx
	movq	%rcx, 128(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$4, %rcx
	movq	64(%rsp), %rdx                  # 8-byte Reload
	shrq	$5, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 120(%rsp)                 # 8-byte Spill
	movq	120(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 120(%rsp)                 # 8-byte Spill
	movq	%rax, %rcx
	shlq	$5, %rcx
	shrq	$6, %rax
	xorq	%rcx, %rax
	movq	%rax, %rcx
	movq	%rcx, 112(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx), %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	shrq	$7, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	(,%rcx,4), %rax
	movq	-128(%rsp), %rcx                # 8-byte Reload
	shrq	$8, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	movq	-104(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rcx                # 8-byte Reload
	leaq	(,%rcx,8), %rax
	movq	-104(%rsp), %rcx                # 8-byte Reload
	shrq	$9, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rcx                  # 8-byte Reload
	movq	304(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rcx), %rax
	movq	328(%rsp), %rcx                 # 8-byte Reload
	leaq	2(%rcx,%rax), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	304(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	movq	296(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	288(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	192(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	112(%rsp), %rcx                 # 8-byte Reload
	leaq	1(%rsi,%rcx), %rax
	movq	104(%rsp), %rcx                 # 8-byte Reload
	leaq	1(%rsi,%rcx), %rdi
	movq	%rdi, -120(%rsp)                # 8-byte Spill
	movq	96(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rsi,%rcx), %rdi
	movq	%rdi, -128(%rsp)                # 8-byte Spill
	movq	320(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rsi), %rcx
	incq	%rcx
	incq	%rsi
	movq	328(%rsp), %rdi                 # 8-byte Reload
	addq	$2, %rdi
	movq	%rdi, 328(%rsp)                 # 8-byte Spill
	cmpq	$-1, %rcx
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	88(%rsp), %rax                  # 8-byte Reload
	movq	328(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 184(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 192(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 200(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 208(%rsp)                 # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 216(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 224(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 232(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 240(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 248(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 256(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 264(%rsp)                 # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 272(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 280(%rsp)                 # 8-byte Spill
	movq	288(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 288(%rsp)                 # 8-byte Spill
	movq	296(%rsp), %rax                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 296(%rsp)                 # 8-byte Spill
	movq	304(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rsi
	movq	88(%rsp), %rax                  # 8-byte Reload
	movq	304(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	%rsi, %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	movq	296(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	288(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rdx
	movq	192(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	112(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rax
	movq	104(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rsi
	movq	%rsi, -120(%rsp)                # 8-byte Spill
	movq	96(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rsi
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	88(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rsi
	movq	%rsi, -104(%rsp)                # 8-byte Spill
.LBB0_4:                                # %for.cond.cleanup
	movq	72(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,2), %rsi
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rcx
	xorq	%rsi, %rcx
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	leaq	(,%rdi,8), %rsi
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	subq	%rdi, %rsi
	xorq	%rcx, %rsi
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rcx
	movq	-88(%rsp), %r8                  # 8-byte Reload
	leaq	(%r8,%rcx,2), %rdi
	movq	%rdi, 312(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rdi                    # 8-byte Reload
	leaq	(%rdi,%rdi,8), %rcx
	movq	312(%rsp), %rdi                 # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, 312(%rsp)                 # 8-byte Spill
	movq	312(%rsp), %rcx                 # 8-byte Reload
	xorq	%rsi, %rcx
	movq	%rcx, 312(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rsi,2), %rcx
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rcx,4), %rsi
	movq	%rsi, 344(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %rcx                   # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rsi
	leaq	(%rsi,%rsi,2), %rcx
	movq	344(%rsp), %rsi                 # 8-byte Reload
	xorq	%rsi, %rcx
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	movq	%rdi, %rsi
	shlq	$4, %rsi
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rsi
	xorq	%rcx, %rsi
	movq	312(%rsp), %rcx                 # 8-byte Reload
	xorq	%rcx, %rsi
	movq	-64(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,8), %rcx
	movq	-64(%rsp), %r8                  # 8-byte Reload
	leaq	(%r8,%rcx,2), %rdi
	movq	%rdi, 336(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rcx
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rcx,4), %rcx
	movq	336(%rsp), %rdi                 # 8-byte Reload
	xorq	%rdi, %rcx
	movq	-48(%rsp), %r8                  # 8-byte Reload
	leaq	(%r8,%r8,2), %rdi
	movq	%rdi, 80(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rdi                  # 8-byte Reload
	shlq	$3, %rdi
	movq	%rdi, 80(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rdi                  # 8-byte Reload
	movq	-48(%rsp), %r8                  # 8-byte Reload
	subq	%r8, %rdi
	movq	%rdi, 80(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rdi                  # 8-byte Reload
	xorq	%rcx, %rdi
	movq	%rdi, 80(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rcx                  # 8-byte Reload
	xorq	%rsi, %rcx
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rsi                  # 8-byte Reload
	leaq	(%rsi,%rsi,4), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	movq	24(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi,8), %rsi
	leaq	(%rsi,%rsi,2), %rsi
	xorq	%rcx, %rsi
	leaq	(%rdx,%rdx,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%rdx, %rdx
	addq	%rcx, %rdx
	xorq	%rsi, %rdx
	movq	-40(%rsp), %rsi                 # 8-byte Reload
	movq	%rsi, %rcx
	shlq	$5, %rcx
	movq	-40(%rsp), %rsi                 # 8-byte Reload
	subq	%rsi, %rcx
	xorq	%rdx, %rcx
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	movq	%rsi, %rdx
	shlq	$5, %rdx
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rdx
	xorq	%rcx, %rdx
	movq	80(%rsp), %rcx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	-24(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rsi,8), %rcx
	movq	-24(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rcx,4), %rcx
	movq	32(%rsp), %rdi                  # 8-byte Reload
	imulq	$35, %rdi, %rsi
	xorq	%rsi, %rcx
	movq	40(%rsp), %rdi                  # 8-byte Reload
	imulq	$39, %rdi, %rsi
	xorq	%rcx, %rsi
	movq	-16(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rcx
	movq	-16(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rcx,8), %rcx
	xorq	%rsi, %rcx
	movq	48(%rsp), %rdi                  # 8-byte Reload
	imulq	$43, %rdi, %rsi
	xorq	%rcx, %rsi
	xorq	%rdx, %rsi
	movq	56(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	movq	-112(%rsp), %rdi                # 8-byte Reload
	imulq	$47, %rdi, %rdx
	xorq	%rcx, %rdx
	movq	64(%rsp), %rdi                  # 8-byte Reload
	imulq	$49, %rdi, %rcx
	xorq	%rdx, %rcx
	imulq	$51, %rax, %rax
	xorq	%rcx, %rax
	movq	-120(%rsp), %rdx                # 8-byte Reload
	imulq	$53, %rdx, %rcx
	xorq	%rax, %rcx
	movq	-128(%rsp), %rdx                # 8-byte Reload
	imulq	$55, %rdx, %rax
	xorq	%rcx, %rax
	xorq	%rsi, %rax
	movq	-104(%rsp), %rdx                # 8-byte Reload
	imulq	$57, %rdx, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	addq	$352, %rsp                      # imm = 0x160
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
