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
	leaq	(%rsi,%rsi,8), %rax
	movq	(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	8(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %r14
	movq	16(%rdx), %rdi
	addq	%r14, %rdi
	movq	%rdi, -120(%rsp)                # 8-byte Spill
	movq	%rsi, %rdi
	shlq	$4, %rdi
	addq	%rsi, %rdi
	movq	24(%rdx), %r8
	addq	%rdi, %r8
	movq	%r8, -64(%rsp)                  # 8-byte Spill
	movq	32(%rdx), %r8
	addq	%r14, %r8
	movq	%r8, -72(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,4), %r11
	movq	40(%rdx), %rsi
	addq	%r11, %rsi
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	48(%rdx), %rsi
	addq	%rax, %rsi
	movq	%rsi, 96(%rsp)                  # 8-byte Spill
	movq	56(%rdx), %r9
	addq	%r14, %r9
	movq	64(%rdx), %r12
	addq	%rax, %r12
	movq	72(%rdx), %rbp
	addq	%r14, %rbp
	movq	80(%rdx), %r10
	addq	%rdi, %r10
	movq	88(%rdx), %rcx
	addq	%r11, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	96(%rdx), %rcx
	addq	%r11, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	104(%rdx), %r15
	addq	%r14, %r15
	movq	112(%rdx), %rsi
	addq	%r14, %rsi
	movq	120(%rdx), %r13
	addq	%r11, %r13
	movq	128(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	136(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	144(%rdx), %rcx
	addq	%rdi, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	152(%rdx), %rbx
	addq	%rax, %rbx
	movq	160(%rdx), %rcx
	addq	%r11, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	168(%rdx), %rcx
	addq	%r11, %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	addq	176(%rdx), %r11
	movq	184(%rdx), %r8
	addq	%r14, %r8
	movq	192(%rdx), %rcx
	addq	%rdi, %rcx
	addq	200(%rdx), %rax
	addq	208(%rdx), %rdi
	addq	216(%rdx), %r14
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 16(%rsp)                    # 8-byte Folded Reload
	movq	%r14, (%rsp)                    # 8-byte Spill
	movq	%rdi, -8(%rsp)                  # 8-byte Spill
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	%r11, -24(%rsp)                 # 8-byte Spill
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	16(%rsp)                        # 8-byte Folded Spill
	movq	$-1, 80(%rsp)                   # 8-byte Folded Spill
	movq	$-2, 88(%rsp)                   # 8-byte Folded Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	movq	-120(%rsp), %r14                # 8-byte Reload
	movq	-112(%rsp), %r11                # 8-byte Reload
	movq	-128(%rsp), %rax                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r11,%r11), %rdi
	shrq	$3, %r11
	xorq	%rdi, %r11
	addq	%rdx, %r11
	movq	%r11, -128(%rsp)                # 8-byte Spill
	leaq	(,%rdx,4), %rdi
	shrq	$4, %rdx
	xorq	%rdi, %rdx
	addq	%r14, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	leaq	(,%r14,8), %rdx
	shrq	$5, %r14
	xorq	%rdx, %r14
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %r14
	movq	%r14, 192(%rsp)                 # 8-byte Spill
	movq	%rdx, %rdi
	shlq	$4, %rdi
	shrq	$6, %rdx
	xorq	%rdi, %rdx
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 184(%rsp)                 # 8-byte Spill
	movq	%rdi, %rdx
	shlq	$5, %rdx
	shrq	$7, %rdi
	xorq	%rdx, %rdi
	movq	%rdi, %rdx
	addq	%rax, %rdx
	movq	%rdx, 176(%rsp)                 # 8-byte Spill
	leaq	(%rax,%rax), %rdx
	shrq	$8, %rax
	xorq	%rdx, %rax
	movq	96(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rax
	leaq	(,%rdx,4), %rdi
	shrq	$9, %rdx
	xorq	%rdi, %rdx
	addq	%r9, %rdx
	movq	%rdx, 168(%rsp)                 # 8-byte Spill
	leaq	(,%r9,8), %rdx
	shrq	$3, %r9
	xorq	%rdx, %r9
	addq	%r12, %r9
	movq	%r12, %rdx
	shlq	$4, %rdx
	shrq	$4, %r12
	xorq	%rdx, %r12
	addq	%rbp, %r12
	movq	%rbp, %rdx
	shlq	$5, %rdx
	shrq	$5, %rbp
	xorq	%rdx, %rbp
	addq	%r10, %rbp
	leaq	(%r10,%r10), %rdx
	shrq	$6, %r10
	xorq	%rdx, %r10
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %r10
	leaq	(,%rdx,4), %rdi
	shrq	$7, %rdx
	xorq	%rdi, %rdx
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 160(%rsp)                 # 8-byte Spill
	leaq	(,%rdi,8), %rdx
	shrq	$8, %rdi
	xorq	%rdx, %rdi
	addq	%r15, %rdi
	movq	%rdi, -112(%rsp)                # 8-byte Spill
	movq	%r15, %rdx
	shlq	$4, %rdx
	shrq	$9, %r15
	xorq	%rdx, %r15
	addq	%rsi, %r15
	movq	%rsi, %rdx
	shlq	$5, %rdx
	shrq	$3, %rsi
	xorq	%rdx, %rsi
	addq	%r13, %rsi
	leaq	(,%r13,2), %rdx
	shrq	$4, %r13
	xorq	%rdx, %r13
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %r13
	leaq	(,%rdx,4), %rdi
	shrq	$5, %rdx
	xorq	%rdi, %rdx
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	leaq	(,%rdi,8), %rdx
	shrq	$6, %rdi
	xorq	%rdx, %rdi
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	%rdi, 152(%rsp)                 # 8-byte Spill
	movq	%rdx, %rdi
	shlq	$4, %rdi
	shrq	$7, %rdx
	xorq	%rdi, %rdx
	addq	%rbx, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	%rbx, %rdx
	shlq	$5, %rdx
	shrq	$8, %rbx
	xorq	%rdx, %rbx
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rbx
	leaq	(%rdx,%rdx), %rdi
	shrq	$9, %rdx
	xorq	%rdi, %rdx
	movq	-32(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	leaq	(,%rdi,4), %rdx
	shrq	$3, %rdi
	xorq	%rdx, %rdi
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	(,%rdx,8), %rdi
	shrq	$4, %rdx
	xorq	%rdi, %rdx
	addq	%r8, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	%r8, %rdx
	shlq	$4, %rdx
	shrq	$5, %r8
	xorq	%rdx, %r8
	addq	%rcx, %r8
	movq	%rcx, %rdx
	shlq	$5, %rdx
	shrq	$6, %rcx
	xorq	%rdx, %rcx
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	leaq	(%rdx,%rdx), %rdi
	shrq	$7, %rdx
	xorq	%rdi, %rdx
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	leaq	(,%rdi,4), %rdx
	shrq	$8, %rdi
	xorq	%rdx, %rdi
	movq	(%rsp), %rdx                    # 8-byte Reload
	addq	%rdx, %rdi
	movq	%rdi, 32(%rsp)                  # 8-byte Spill
	leaq	(,%rdx,8), %rdi
	shrq	$9, %rdx
	xorq	%rdi, %rdx
	movq	-128(%rsp), %rdi                # 8-byte Reload
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	leaq	(%rdi,%rdx), %r11
	movq	88(%rsp), %rdx                  # 8-byte Reload
	leaq	2(%rdx,%r11), %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	80(%rsp), %r14                  # 8-byte Reload
	leaq	1(%r14,%rdi), %r11
	movq	-120(%rsp), %rdx                # 8-byte Reload
	leaq	1(%r14,%rdx), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	192(%rsp), %rdi                 # 8-byte Reload
	movq	%r14, %rdx
	leaq	1(%r14,%rdi), %r14
	movq	184(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -64(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rax), %rax
	movq	168(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, 96(%rsp)                  # 8-byte Spill
	movq	%r9, 136(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r9), %r9
	movq	%r12, 232(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r12), %r12
	movq	%rbp, 224(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbp), %rbp
	movq	%r10, 216(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r10), %r10
	movq	160(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rdi                # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	movq	%r15, 208(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r15), %r15
	movq	%rsi, 128(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rsi), %rsi
	movq	%r13, 200(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r13), %r13
	movq	72(%rsp), %rdi                  # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -80(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -56(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rdi                  # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -48(%rsp)                 # 8-byte Spill
	movq	%rbx, 120(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbx), %rbx
	movq	56(%rsp), %rdi                  # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -40(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rdi                  # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -32(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rdi                  # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -24(%rsp)                 # 8-byte Spill
	movq	%r8, 112(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r8), %r8
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rcx), %rcx
	movq	24(%rsp), %rdi                  # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -16(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rdi                  # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -8(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rdi                  # 8-byte Reload
	addq	%rdx, %rdi
	incq	%rdi
	movq	%rdi, 240(%rsp)                 # 8-byte Spill
	incq	%rdx
	movq	%rdx, %rdi
	movq	-104(%rsp), %rdx                # 8-byte Reload
	movq	%rdi, 80(%rsp)                  # 8-byte Spill
	addq	$2, 88(%rsp)                    # 8-byte Folded Spill
	cmpq	$-1, 240(%rsp)                  # 8-byte Folded Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	8(%rsp), %rax                   # 8-byte Reload
	addq	88(%rsp), %rax                  # 8-byte Folded Reload
	movq	%rax, %rbx
	movq	80(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, 32(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 24(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 104(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, 112(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 56(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 120(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, 64(%rsp)                  # 8-byte Folded Spill
	movq	152(%rsp), %r8                  # 8-byte Reload
	addq	%rdx, %r8
	addq	%rdx, 72(%rsp)                  # 8-byte Folded Spill
	movq	200(%rsp), %r13                 # 8-byte Reload
	addq	%rdx, %r13
	addq	%rdx, 128(%rsp)                 # 8-byte Folded Spill
	movq	208(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	addq	%rdx, -112(%rsp)                # 8-byte Folded Spill
	movq	160(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	movq	216(%rsp), %r10                 # 8-byte Reload
	addq	%rdx, %r10
	movq	224(%rsp), %rbp                 # 8-byte Reload
	addq	%rdx, %rbp
	movq	232(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	addq	%rdx, 136(%rsp)                 # 8-byte Folded Spill
	movq	168(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	addq	%rdx, 144(%rsp)                 # 8-byte Folded Spill
	movq	176(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	184(%rsp), %r9                  # 8-byte Reload
	addq	%rdx, %r9
	movq	192(%rsp), %rdi                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rdx
	addq	%rax, %rbx
	movq	%rbx, 8(%rsp)                   # 8-byte Spill
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	%rdi, -120(%rsp)                # 8-byte Spill
	movq	%r9, -64(%rsp)                  # 8-byte Spill
	movq	%rsi, -72(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	136(%rsp), %r9                  # 8-byte Reload
	movq	%r11, -96(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	128(%rsp), %rsi                 # 8-byte Reload
	movq	72(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	%r8, -56(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	120(%rsp), %rbx                 # 8-byte Reload
	movq	56(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %r8                  # 8-byte Reload
	movq	104(%rsp), %rcx                 # 8-byte Reload
	movq	24(%rsp), %rdi                  # 8-byte Reload
	movq	%rdi, -16(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	-128(%rsp), %r11                # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	-128(%rsp), %r11                # 8-byte Reload
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	96(%rsp), %r14                  # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%rdx,%rdx,2), %rax
	movq	-104(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%rax, %rdx
	movq	-120(%rsp), %rdi                # 8-byte Reload
	leaq	(,%rdi,8), %rax
	subq	%rdi, %rax
	xorq	%rdx, %rax
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdi
	leaq	(%rdx,%rdi,2), %rdi
	movq	-64(%rsp), %rdx                 # 8-byte Reload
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
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%rdx,%rdx,4), %rdi
	movq	-88(%rsp), %rdx                 # 8-byte Reload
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
	movq	-56(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rdx
	leaq	(%rax,%rdx,4), %rax
	imulq	$35, -80(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$39, -48(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	leaq	(%rbx,%rbx,4), %rax
	leaq	(%rbx,%rax,8), %rax
	xorq	%rdx, %rax
	imulq	$43, -40(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	xorq	%rsi, %rdx
	movq	-32(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, -24(%rsp), %rsi            # 8-byte Folded Reload
	xorq	%rax, %rsi
	imulq	$49, %r8, %rax
	xorq	%rsi, %rax
	imulq	$51, %rcx, %rcx
	xorq	%rax, %rcx
	imulq	$53, -16(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$55, -8(%rsp), %rcx             # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%rdx, %rcx
	imulq	$57, (%rsp), %rax               # 8-byte Folded Reload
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
