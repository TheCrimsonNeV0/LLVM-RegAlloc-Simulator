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
	subq	$240, %rsp
	.cfi_def_cfa_offset 296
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
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	8(%rdx), %r11
	addq	%rax, %r11
	leaq	(%rsi,%rsi,2), %r14
	movq	16(%rdx), %r13
	addq	%r14, %r13
	movq	%rsi, %rdi
	shlq	$4, %rdi
	addq	%rsi, %rdi
	movq	24(%rdx), %r8
	addq	%rdi, %r8
	movq	%r8, -64(%rsp)                  # 8-byte Spill
	movq	32(%rdx), %r8
	addq	%r14, %r8
	movq	%r8, -72(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,4), %rsi
	movq	40(%rdx), %r8
	addq	%rsi, %r8
	movq	%r8, -120(%rsp)                 # 8-byte Spill
	movq	48(%rdx), %r8
	addq	%rax, %r8
	movq	%r8, -112(%rsp)                 # 8-byte Spill
	movq	56(%rdx), %r9
	addq	%r14, %r9
	movq	64(%rdx), %r12
	addq	%rax, %r12
	movq	72(%rdx), %rbp
	addq	%r14, %rbp
	movq	80(%rdx), %r10
	addq	%rdi, %r10
	movq	88(%rdx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	96(%rdx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	104(%rdx), %r15
	addq	%r14, %r15
	movq	112(%rdx), %rcx
	addq	%r14, %rcx
	movq	120(%rdx), %r8
	addq	%rsi, %r8
	movq	%r8, -56(%rsp)                  # 8-byte Spill
	movq	128(%rdx), %r8
	addq	%rax, %r8
	movq	%r8, -48(%rsp)                  # 8-byte Spill
	movq	136(%rdx), %r8
	addq	%rax, %r8
	movq	%r8, -40(%rsp)                  # 8-byte Spill
	movq	144(%rdx), %r8
	addq	%rdi, %r8
	movq	%r8, -32(%rsp)                  # 8-byte Spill
	movq	152(%rdx), %rbx
	addq	%rax, %rbx
	movq	160(%rdx), %r8
	addq	%rsi, %r8
	movq	%r8, -88(%rsp)                  # 8-byte Spill
	movq	168(%rdx), %r8
	addq	%rsi, %r8
	movq	%r8, -24(%rsp)                  # 8-byte Spill
	addq	176(%rdx), %rsi
	movq	%rsi, -8(%rsp)                  # 8-byte Spill
	movq	184(%rdx), %r8
	addq	%r14, %r8
	movq	192(%rdx), %rsi
	addq	%rdi, %rsi
	addq	200(%rdx), %rax
	addq	208(%rdx), %rdi
	addq	216(%rdx), %r14
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 16(%rsp)                    # 8-byte Folded Reload
	movq	%r14, 8(%rsp)                   # 8-byte Spill
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	%rdi, -16(%rsp)                 # 8-byte Spill
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	16(%rsp)                        # 8-byte Folded Spill
	movq	$-1, 80(%rsp)                   # 8-byte Folded Spill
	movq	$-2, 88(%rsp)                   # 8-byte Folded Spill
	movq	%r11, %r14
	movq	-128(%rsp), %r11                # 8-byte Reload
	movq	-120(%rsp), %rdi                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r11,%r11), %rax
	shrq	$3, %r11
	xorq	%rax, %r11
	movq	%r11, %rdx
	addq	%r14, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	leaq	(,%r14,4), %rax
	shrq	$4, %r14
	xorq	%rax, %r14
	movq	%r14, %r11
	addq	%r13, %r11
	movq	%r11, 200(%rsp)                 # 8-byte Spill
	leaq	(,%r13,8), %rax
	shrq	$5, %r13
	xorq	%rax, %r13
	movq	-64(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %r13
	movq	%r13, 192(%rsp)                 # 8-byte Spill
	movq	%r14, %rax
	shlq	$4, %rax
	shrq	$6, %r14
	xorq	%rax, %r14
	movq	-72(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r14
	movq	%r14, 184(%rsp)                 # 8-byte Spill
	movq	%rax, %rdx
	shlq	$5, %rdx
	shrq	$7, %rax
	xorq	%rdx, %rax
	addq	%rdi, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	leaq	(%rdi,%rdi), %rax
	shrq	$8, %rdi
	xorq	%rax, %rdi
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rdi
	movq	%rdi, -120(%rsp)                # 8-byte Spill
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
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %r10
	leaq	(,%rdx,4), %rdi
	shrq	$7, %rdx
	xorq	%rdi, %rdx
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 160(%rsp)                 # 8-byte Spill
	leaq	(,%rdi,8), %rdx
	shrq	$8, %rdi
	xorq	%rdx, %rdi
	addq	%r15, %rdi
	movq	%rdi, 152(%rsp)                 # 8-byte Spill
	movq	%r15, %rdx
	shlq	$4, %rdx
	shrq	$9, %r15
	xorq	%rdx, %r15
	addq	%rcx, %r15
	movq	%rcx, %rdx
	shlq	$5, %rdx
	shrq	$3, %rcx
	xorq	%rdx, %rcx
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	leaq	(%rdx,%rdx), %rdi
	shrq	$4, %rdx
	xorq	%rdi, %rdx
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	leaq	(,%rdi,4), %rdx
	shrq	$5, %rdi
	xorq	%rdx, %rdi
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	%rdi, 64(%rsp)                  # 8-byte Spill
	leaq	(,%rdx,8), %rdi
	shrq	$6, %rdx
	xorq	%rdi, %rdx
	movq	-32(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 144(%rsp)                 # 8-byte Spill
	movq	%rdi, %rdx
	shlq	$4, %rdx
	shrq	$7, %rdi
	xorq	%rdx, %rdi
	movq	%rdi, %rdx
	addq	%rbx, %rdx
	movq	%rdx, 136(%rsp)                 # 8-byte Spill
	movq	%rbx, %rdx
	shlq	$5, %rdx
	shrq	$8, %rbx
	xorq	%rdx, %rbx
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rbx
	leaq	(%rdx,%rdx), %rdi
	shrq	$9, %rdx
	xorq	%rdi, %rdx
	movq	-24(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	leaq	(,%rdi,4), %rdx
	shrq	$3, %rdi
	xorq	%rdx, %rdi
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rdi
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	(,%rdx,8), %rdi
	shrq	$4, %rdx
	xorq	%rdi, %rdx
	addq	%r8, %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	%r8, %rdx
	shlq	$4, %rdx
	shrq	$5, %r8
	xorq	%rdx, %r8
	addq	%rsi, %r8
	movq	%rsi, %rdx
	shlq	$5, %rdx
	shrq	$6, %rsi
	xorq	%rdx, %rsi
	movq	(%rsp), %rdx                    # 8-byte Reload
	addq	%rdx, %rsi
	leaq	(%rdx,%rdx), %rdi
	shrq	$7, %rdx
	xorq	%rdi, %rdx
	movq	-16(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	leaq	(,%rdi,4), %rdx
	shrq	$8, %rdi
	xorq	%rdx, %rdi
	movq	8(%rsp), %rdx                   # 8-byte Reload
	addq	%rdx, %rdi
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	(,%rdx,8), %rdi
	shrq	$9, %rdx
	xorq	%rdi, %rdx
	movq	-128(%rsp), %rdi                # 8-byte Reload
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	leaq	(%rdi,%rdx), %r11
	movq	88(%rsp), %rdx                  # 8-byte Reload
	leaq	2(%rdx,%r11), %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	80(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rax,%rdi), %r11
	movq	200(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%rax,%rdi), %r14
	movq	192(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%rax,%rdi), %r13
	movq	184(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%rax,%rdi), %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rdi                 # 8-byte Reload
	movq	%rax, %rdx
	leaq	1(%rax,%rdi), %rdi
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	leaq	1(%rdx,%rax), %rdi
	movq	168(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	%r9, 128(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r9), %r9
	movq	%r12, 232(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r12), %r12
	movq	%rbp, 224(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbp), %rbp
	movq	%r10, 216(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r10), %r10
	movq	160(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	%r15, 208(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r15), %r15
	movq	%rcx, 120(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rcx), %rcx
	movq	72(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	%rbx, 112(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbx), %rbx
	movq	56(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	%r8, 104(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r8), %r8
	movq	%rsi, 96(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%rsi), %rsi
	movq	40(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	addq	%rdx, %rax
	incq	%rax
	incq	%rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	addq	$2, 88(%rsp)                    # 8-byte Folded Spill
	cmpq	$-1, %rax
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	88(%rsp), %rax                  # 8-byte Folded Reload
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	80(%rsp), %rax                  # 8-byte Reload
	addq	%rax, 24(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 96(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 104(%rsp)                 # 8-byte Folded Spill
	addq	%rax, 32(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 56(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 112(%rsp)                 # 8-byte Folded Spill
	movq	136(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	144(%rsp), %rbx                 # 8-byte Reload
	addq	%rax, %rbx
	addq	%rax, 64(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 72(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 120(%rsp)                 # 8-byte Folded Spill
	movq	208(%rsp), %r15                 # 8-byte Reload
	addq	%rax, %r15
	movq	152(%rsp), %r8                  # 8-byte Reload
	addq	%rax, %r8
	movq	160(%rsp), %r11                 # 8-byte Reload
	addq	%rax, %r11
	movq	216(%rsp), %r10                 # 8-byte Reload
	addq	%rax, %r10
	movq	224(%rsp), %rbp                 # 8-byte Reload
	addq	%rax, %rbp
	movq	232(%rsp), %r12                 # 8-byte Reload
	addq	%rax, %r12
	addq	%rax, 128(%rsp)                 # 8-byte Folded Spill
	movq	168(%rsp), %r14                 # 8-byte Reload
	addq	%rax, %r14
	addq	%rax, -120(%rsp)                # 8-byte Folded Spill
	movq	176(%rsp), %rdi                 # 8-byte Reload
	addq	%rax, %rdi
	movq	184(%rsp), %rsi                 # 8-byte Reload
	addq	%rax, %rsi
	movq	192(%rsp), %r13                 # 8-byte Reload
	addq	%rax, %r13
	movq	200(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	-128(%rsp), %r9                 # 8-byte Reload
	addq	%r9, %rax
	addq	%r9, -104(%rsp)                 # 8-byte Folded Spill
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rdi                # 8-byte Reload
	movq	128(%rsp), %r9                  # 8-byte Reload
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	movq	%r8, -96(%rsp)                  # 8-byte Spill
	movq	120(%rsp), %rcx                 # 8-byte Reload
	movq	72(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	%rbx, -40(%rsp)                 # 8-byte Spill
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rbx                 # 8-byte Reload
	movq	56(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	104(%rsp), %r8                  # 8-byte Reload
	movq	96(%rsp), %rsi                  # 8-byte Reload
	movq	40(%rsp), %rax                  # 8-byte Reload
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	-112(%rsp), %r11                # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	-120(%rsp), %rdi                # 8-byte Reload
	movq	-112(%rsp), %r14                # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	movq	-128(%rsp), %rax                # 8-byte Reload
	leaq	(%rax,%rax,2), %rdx
	leaq	(%r11,%r11,4), %rax
	xorq	%rdx, %rax
	leaq	(,%r13,8), %r11
	subq	%r13, %r11
	xorq	%rax, %r11
	movq	-72(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,4), %rdx
	leaq	(%rax,%rdx,2), %rdx
	movq	-64(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	xorq	%rax, %rdx
	xorq	%r11, %rdx
	leaq	(%rdi,%rdi,2), %rax
	leaq	(%rdi,%rax,4), %rax
	leaq	(%r14,%r14,4), %rdi
	leaq	(%rdi,%rdi,2), %rdi
	xorq	%rax, %rdi
	movq	%r9, %r11
	shlq	$4, %r11
	addq	%r9, %r11
	xorq	%rdi, %r11
	xorq	%rdx, %r11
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
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rdx
	leaq	(%rdx,%rdx,4), %rdx
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,8), %rdi
	leaq	(%rdi,%rdi,2), %rdi
	xorq	%rdx, %rdi
	leaq	(%r15,%r15,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	addq	%r15, %r15
	addq	%rdx, %r15
	xorq	%rdi, %r15
	movq	%rcx, %rdx
	shlq	$5, %rdx
	subq	%rcx, %rdx
	xorq	%r15, %rdx
	movq	-56(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %rdi
	shlq	$5, %rdi
	addq	%rcx, %rdi
	xorq	%rdx, %rdi
	xorq	%rax, %rdi
	movq	-40(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rax,%rcx,4), %rax
	imulq	$35, -48(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$39, -32(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	leaq	(%rbx,%rbx,4), %rax
	leaq	(%rbx,%rax,8), %rax
	xorq	%rcx, %rax
	imulq	$43, -88(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%rdi, %rcx
	movq	-24(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, -8(%rsp), %rdx             # 8-byte Folded Reload
	xorq	%rax, %rdx
	imulq	$49, %r8, %rax
	xorq	%rdx, %rax
	imulq	$51, %rsi, %rdx
	xorq	%rax, %rdx
	imulq	$53, (%rsp), %rax               # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$55, -16(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	xorq	%rcx, %rdx
	imulq	$57, 8(%rsp), %rax              # 8-byte Folded Reload
	xorq	%rdx, %rax
	addq	$240, %rsp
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
