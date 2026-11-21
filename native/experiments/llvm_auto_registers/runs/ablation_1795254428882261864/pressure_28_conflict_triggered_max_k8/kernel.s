	.file	"pressure_28.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	pushq	%rbx
	.cfi_def_cfa_offset 16
	subq	$312, %rsp                      # imm = 0x138
	.cfi_def_cfa_offset 328
	.cfi_offset %rbx, -16
	movq	%rdx, %r11
	movq	%rdi, %rcx
	movq	%rcx, 288(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	(%rdx), %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	40(%rsp), %rdx                  # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	8(%r11), %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	16(%r11), %rcx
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
	movq	24(%r11), %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	32(%r11), %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rcx                # 8-byte Reload
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	addq	%rcx, %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,4), %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	40(%r11), %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-80(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	48(%r11), %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	(%rsp), %rcx                    # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	56(%r11), %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-72(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	64(%r11), %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	-64(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	72(%r11), %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-56(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	80(%r11), %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	-48(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	88(%r11), %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	8(%rsp), %rcx                   # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	96(%r11), %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	16(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	104(%r11), %rcx
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rcx
	movq	112(%r11), %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	120(%r11), %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	128(%r11), %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	24(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	136(%r11), %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	144(%r11), %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	32(%rsp), %rdx                  # 8-byte Reload
	addq	%rax, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	152(%r11), %r10
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	%rax, %r10
	movq	160(%r11), %r9
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%rax, %r9
	movq	168(%r11), %r8
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%rax, %r8
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	176(%r11), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	184(%r11), %rdi
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rdi
	movq	192(%r11), %rdx
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rdx
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	200(%r11), %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	208(%r11), %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	216(%r11), %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	movq	288(%rsp), %rax                 # 8-byte Reload
	testq	%rax, %rax
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	movq	288(%rsp), %rax                 # 8-byte Reload
	negq	%rax
	movq	%rax, 288(%rsp)                 # 8-byte Spill
	movq	$-1, %rsi
	movq	$-2, %rax
	movq	%rax, 296(%rsp)                 # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	40(%rsp), %r11                  # 8-byte Reload
	leaq	(%r11,%r11), %rax
	movq	40(%rsp), %r11                  # 8-byte Reload
	shrq	$3, %r11
	movq	%r11, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %r11                  # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %r11                  # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 272(%rsp)                 # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	movq	-16(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 272(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %r11                 # 8-byte Reload
	leaq	(,%r11,4), %rax
	movq	-16(%rsp), %r11                 # 8-byte Reload
	shrq	$4, %r11
	movq	%r11, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -16(%rsp)                 # 8-byte Spill
	movq	-16(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 264(%rsp)                 # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	movq	-96(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 264(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %r11                 # 8-byte Reload
	leaq	(,%r11,8), %rax
	movq	-96(%rsp), %r11                 # 8-byte Reload
	shrq	$5, %r11
	movq	%r11, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -96(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 256(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	movq	-8(%rsp), %r11                  # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 256(%rsp)                 # 8-byte Spill
	movq	-8(%rsp), %r11                  # 8-byte Reload
	movq	%r11, %rax
	shlq	$4, %rax
	movq	-8(%rsp), %r11                  # 8-byte Reload
	shrq	$6, %r11
	movq	%r11, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %r11                  # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %r11                  # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 248(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	movq	-88(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 248(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	shlq	$5, %rax
	movq	-88(%rsp), %r11                 # 8-byte Reload
	shrq	$7, %r11
	movq	%r11, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -88(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 240(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	movq	-80(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 240(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11), %rax
	movq	-80(%rsp), %r11                 # 8-byte Reload
	shrq	$8, %r11
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 232(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	movq	(%rsp), %r11                    # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 232(%rsp)                 # 8-byte Spill
	movq	(%rsp), %r11                    # 8-byte Reload
	leaq	(,%r11,4), %rax
	movq	(%rsp), %r11                    # 8-byte Reload
	shrq	$9, %r11
	movq	%r11, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %r11                    # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %r11                    # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 224(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	movq	-72(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 224(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %r11                 # 8-byte Reload
	leaq	(,%r11,8), %rax
	movq	-72(%rsp), %r11                 # 8-byte Reload
	shrq	$3, %r11
	movq	%r11, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -72(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 216(%rsp)                 # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	movq	-64(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 216(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	shlq	$4, %rax
	movq	-64(%rsp), %r11                 # 8-byte Reload
	shrq	$4, %r11
	movq	%r11, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -64(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 208(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	movq	-56(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 208(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	shlq	$5, %rax
	movq	-56(%rsp), %r11                 # 8-byte Reload
	shrq	$5, %r11
	movq	%r11, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -56(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 200(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	movq	-48(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 200(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11), %rax
	movq	-48(%rsp), %r11                 # 8-byte Reload
	shrq	$6, %r11
	movq	%r11, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, -48(%rsp)                 # 8-byte Spill
	movq	-48(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 192(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rax                 # 8-byte Reload
	movq	8(%rsp), %r11                   # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 192(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %r11                   # 8-byte Reload
	leaq	(,%r11,4), %rax
	movq	8(%rsp), %r11                   # 8-byte Reload
	shrq	$7, %r11
	movq	%r11, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %r11                   # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %r11                   # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 184(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	movq	16(%rsp), %r11                  # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 184(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %r11                  # 8-byte Reload
	leaq	(,%r11,8), %rax
	movq	16(%rsp), %r11                  # 8-byte Reload
	shrq	$8, %r11
	movq	%r11, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %r11                  # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %r11                  # 8-byte Reload
	movq	%r11, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	movq	%rcx, %rax
	shlq	$4, %rax
	shrq	$9, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rax
	shlq	$5, %rax
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	shrq	$3, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx), %rax
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	shrq	$4, %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	movq	24(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	leaq	(,%rcx,4), %rax
	movq	24(%rsp), %rcx                  # 8-byte Reload
	shrq	$5, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	leaq	(,%rcx,8), %rax
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	shrq	$6, %rcx
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	movq	32(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rax
	shlq	$4, %rax
	movq	32(%rsp), %rcx                  # 8-byte Reload
	shrq	$7, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	addq	%r10, %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	%r10, %rax
	shlq	$5, %rax
	shrq	$8, %r10
	xorq	%rax, %r10
	movq	%r10, %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	addq	%r9, %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	leaq	(%r9,%r9), %rax
	shrq	$9, %r9
	xorq	%rax, %r9
	movq	%r9, %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rax                 # 8-byte Reload
	addq	%r8, %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	leaq	(,%r8,4), %rax
	shrq	$3, %r8
	xorq	%rax, %r8
	movq	%r8, %rax
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	-112(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rcx                # 8-byte Reload
	leaq	(,%rcx,8), %rax
	movq	-112(%rsp), %rcx                # 8-byte Reload
	shrq	$4, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rcx                # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	addq	%rdi, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	%rdi, %rax
	shlq	$4, %rax
	shrq	$5, %rdi
	xorq	%rax, %rdi
	movq	%rdi, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	%rdx, %rax
	shlq	$5, %rax
	shrq	$6, %rdx
	xorq	%rax, %rdx
	movq	%rdx, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rax                  # 8-byte Reload
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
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
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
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
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	movq	-104(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rcx                # 8-byte Reload
	leaq	(,%rcx,8), %rax
	movq	-104(%rsp), %rcx                # 8-byte Reload
	shrq	$9, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rcx                  # 8-byte Reload
	movq	272(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rcx), %rax
	movq	296(%rsp), %rcx                 # 8-byte Reload
	leaq	2(%rcx,%rax), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	272(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rcx
	movq	160(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %r10
	movq	112(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %r9
	movq	104(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %r8
	movq	96(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rsi,%rax), %rdi
	movq	80(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	72(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rsi,%rax), %r11
	movq	%r11, -120(%rsp)                # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rsi,%rax), %r11
	movq	%r11, -128(%rsp)                # 8-byte Spill
	movq	288(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%rsi), %rax
	incq	%rax
	incq	%rsi
	movq	296(%rsp), %r11                 # 8-byte Reload
	addq	$2, %r11
	movq	%r11, 296(%rsp)                 # 8-byte Spill
	cmpq	$-1, %rax
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	56(%rsp), %rax                  # 8-byte Reload
	movq	296(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rax                  # 8-byte Reload
	addq	%rsi, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	addq	%rsi, %rax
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
	addq	%rax, %rsi
	movq	56(%rsp), %rax                  # 8-byte Reload
	movq	272(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	%rsi, %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	movq	264(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	256(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	248(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	240(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	232(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	224(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rcx
	movq	160(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r10
	movq	112(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r9
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, %r8
	movq	96(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rdi
	movq	80(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rdx
	movq	72(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rsi
	movq	%rsi, -120(%rsp)                # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rsi
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rsi
	movq	%rsi, -104(%rsp)                # 8-byte Spill
.LBB0_4:                                # %for.cond.cleanup
	movq	40(%rsp), %rax                  # 8-byte Reload
	leaq	(%rax,%rax,2), %rsi
	movq	-16(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11,4), %rax
	xorq	%rsi, %rax
	movq	-96(%rsp), %r11                 # 8-byte Reload
	leaq	(,%r11,8), %rsi
	movq	-96(%rsp), %r11                 # 8-byte Reload
	subq	%r11, %rsi
	xorq	%rax, %rsi
	movq	-88(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11,4), %rax
	movq	-88(%rsp), %rbx                 # 8-byte Reload
	leaq	(%rbx,%rax,2), %r11
	movq	%r11, 280(%rsp)                 # 8-byte Spill
	movq	-8(%rsp), %r11                  # 8-byte Reload
	leaq	(%r11,%r11,8), %rax
	movq	280(%rsp), %r11                 # 8-byte Reload
	xorq	%rax, %r11
	movq	%r11, 280(%rsp)                 # 8-byte Spill
	movq	280(%rsp), %rax                 # 8-byte Reload
	xorq	%rsi, %rax
	movq	%rax, 280(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rsi,2), %rax
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rax,4), %rax
	movq	(%rsp), %r11                    # 8-byte Reload
	leaq	(%r11,%r11,4), %rsi
	leaq	(%rsi,%rsi,2), %rsi
	xorq	%rax, %rsi
	movq	-72(%rsp), %r11                 # 8-byte Reload
	movq	%r11, %rax
	shlq	$4, %rax
	movq	-72(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	xorq	%rsi, %rax
	movq	280(%rsp), %rsi                 # 8-byte Reload
	xorq	%rsi, %rax
	movq	-64(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11,8), %rsi
	movq	-64(%rsp), %rbx                 # 8-byte Reload
	leaq	(%rbx,%rsi,2), %r11
	movq	%r11, 304(%rsp)                 # 8-byte Spill
	movq	-56(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11,4), %rsi
	movq	-56(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%rsi,4), %rsi
	movq	304(%rsp), %r11                 # 8-byte Reload
	xorq	%r11, %rsi
	movq	-48(%rsp), %rbx                 # 8-byte Reload
	leaq	(%rbx,%rbx,2), %r11
	movq	%r11, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %r11                  # 8-byte Reload
	shlq	$3, %r11
	movq	%r11, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %r11                  # 8-byte Reload
	movq	-48(%rsp), %rbx                 # 8-byte Reload
	subq	%rbx, %r11
	movq	%r11, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %r11                  # 8-byte Reload
	xorq	%rsi, %r11
	movq	%r11, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rsi                  # 8-byte Reload
	xorq	%rax, %rsi
	movq	%rsi, 48(%rsp)                  # 8-byte Spill
	movq	8(%rsp), %rsi                   # 8-byte Reload
	leaq	(%rsi,%rsi,4), %rax
	leaq	(%rax,%rax,4), %rax
	movq	16(%rsp), %r11                  # 8-byte Reload
	leaq	(%r11,%r11,8), %rsi
	leaq	(%rsi,%rsi,2), %rsi
	xorq	%rax, %rsi
	leaq	(%rcx,%rcx,8), %rax
	leaq	(%rax,%rax,2), %rax
	addq	%rcx, %rcx
	addq	%rax, %rcx
	xorq	%rsi, %rcx
	movq	-40(%rsp), %rsi                 # 8-byte Reload
	movq	%rsi, %rax
	shlq	$5, %rax
	movq	-40(%rsp), %rsi                 # 8-byte Reload
	subq	%rsi, %rax
	xorq	%rcx, %rax
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	movq	%rsi, %rcx
	shlq	$5, %rcx
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rcx
	xorq	%rax, %rcx
	movq	48(%rsp), %rax                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	-24(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rsi,8), %rax
	movq	-24(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rax,4), %rax
	movq	24(%rsp), %r11                  # 8-byte Reload
	imulq	$35, %r11, %rsi
	xorq	%rsi, %rax
	movq	32(%rsp), %r11                  # 8-byte Reload
	imulq	$39, %r11, %rsi
	xorq	%rax, %rsi
	leaq	(%r10,%r10,4), %rax
	leaq	(%r10,%rax,8), %rax
	xorq	%rsi, %rax
	imulq	$43, %r9, %rsi
	xorq	%rax, %rsi
	xorq	%rcx, %rsi
	leaq	(%r8,%r8,8), %rax
	leaq	(%rax,%rax,4), %rax
	movq	-112(%rsp), %r8                 # 8-byte Reload
	imulq	$47, %r8, %rcx
	xorq	%rax, %rcx
	imulq	$49, %rdi, %rax
	xorq	%rcx, %rax
	imulq	$51, %rdx, %rcx
	xorq	%rax, %rcx
	movq	-120(%rsp), %rdx                # 8-byte Reload
	imulq	$53, %rdx, %rax
	xorq	%rcx, %rax
	movq	-128(%rsp), %rdx                # 8-byte Reload
	imulq	$55, %rdx, %rcx
	xorq	%rax, %rcx
	xorq	%rsi, %rcx
	movq	-104(%rsp), %rdx                # 8-byte Reload
	imulq	$57, %rdx, %rax
	xorq	%rcx, %rax
	addq	$312, %rsp                      # imm = 0x138
	.cfi_def_cfa_offset 16
	popq	%rbx
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
