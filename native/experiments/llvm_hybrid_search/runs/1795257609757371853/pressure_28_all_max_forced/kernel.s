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
	movq	%rdx, %rbx
	movq	%rdi, %r13
	leaq	(%rsi,%rsi,8), %rdx
	movq	(%rbx), %rax
	addq	%rdx, %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	8(%rbx), %rax
	addq	%rdx, %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %r9
	movq	16(%rbx), %rax
	addq	%r9, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	%rsi, %r14
	shlq	$4, %r14
	addq	%rsi, %r14
	movq	24(%rbx), %rax
	addq	%r14, %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	32(%rbx), %rax
	addq	%r9, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,4), %rsi
	movq	40(%rbx), %rax
	addq	%rsi, %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	48(%rbx), %rax
	addq	%rdx, %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	56(%rbx), %rax
	addq	%r9, %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	64(%rbx), %rax
	addq	%rdx, %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	72(%rbx), %rax
	addq	%r9, %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	80(%rbx), %rax
	addq	%r14, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	88(%rbx), %rax
	addq	%rsi, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	96(%rbx), %rax
	addq	%rsi, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	104(%rbx), %rax
	addq	%r9, %rax
	movq	112(%rbx), %rcx
	addq	%r9, %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	120(%rbx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	128(%rbx), %r15
	addq	%rdx, %r15
	movq	136(%rbx), %rbp
	addq	%rdx, %rbp
	movq	144(%rbx), %rcx
	addq	%r14, %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	152(%rbx), %rcx
	addq	%rdx, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	160(%rbx), %rdi
	addq	%rsi, %rdi
	movq	168(%rbx), %r12
	addq	%rsi, %r12
	addq	176(%rbx), %rsi
	movq	184(%rbx), %r10
	addq	%r9, %r10
	movq	192(%rbx), %r8
	addq	%r14, %r8
	addq	200(%rbx), %rdx
	addq	208(%rbx), %r14
	addq	216(%rbx), %r9
	lock		orl	$0, -64(%rsp)
	testq	%r13, %r13
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	%r13
	movq	%rax, 224(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	$-1, -112(%rsp)                 # 8-byte Folded Spill
	movq	$-2, 72(%rsp)                   # 8-byte Folded Spill
	movq	-120(%rsp), %rbx                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	-88(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11), %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	shrq	$3, %r11
	xorq	-128(%rsp), %r11                # 8-byte Folded Reload
	addq	%rbx, %r11
	movq	%r11, -120(%rsp)                # 8-byte Spill
	leaq	(,%rbx,4), %rax
	shrq	$4, %rbx
	xorq	%rax, %rbx
	movq	%rbx, %rax
	movq	-96(%rsp), %rbx                 # 8-byte Reload
	addq	%rbx, %rax
	movq	%rax, 216(%rsp)                 # 8-byte Spill
	leaq	(,%rbx,8), %rax
	shrq	$5, %rbx
	xorq	%rax, %rbx
	movq	-56(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rbx
	movq	%rbx, 208(%rsp)                 # 8-byte Spill
	movq	%rax, %r11
	shlq	$4, %r11
	shrq	$6, %rax
	xorq	%r11, %rax
	movq	80(%rsp), %r11                  # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 200(%rsp)                 # 8-byte Spill
	movq	%r11, %rax
	shlq	$5, %r11
	shrq	$7, %rax
	xorq	%r11, %rax
	movq	-64(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 192(%rsp)                 # 8-byte Spill
	leaq	(%r11,%r11), %rax
	shrq	$8, %r11
	xorq	%rax, %r11
	movq	-80(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r11
	movq	%r11, 48(%rsp)                  # 8-byte Spill
	leaq	(,%rax,4), %r11
	shrq	$9, %rax
	xorq	%r11, %rax
	movq	-72(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	leaq	(,%r11,8), %rax
	shrq	$3, %r11
	xorq	%rax, %r11
	movq	-48(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r11
	movq	%r11, 40(%rsp)                  # 8-byte Spill
	movq	%rax, %r11
	shlq	$4, %r11
	shrq	$4, %rax
	xorq	%r11, %rax
	movq	-40(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movq	%r11, %rax
	shlq	$5, %rax
	shrq	$5, %r11
	xorq	%rax, %r11
	movq	-32(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r11
	movq	%r11, 56(%rsp)                  # 8-byte Spill
	leaq	(%rax,%rax), %r11
	shrq	$6, %rax
	xorq	%r11, %rax
	addq	%rcx, %rax
	movq	%rax, 184(%rsp)                 # 8-byte Spill
	leaq	(,%rcx,4), %rax
	shrq	$7, %rcx
	xorq	%rax, %rcx
	movq	-24(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 168(%rsp)                 # 8-byte Spill
	leaq	(,%rax,8), %r11
	shrq	$8, %rax
	xorq	%r11, %rax
	movq	224(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	movq	%r11, %rax
	shlq	$4, %rax
	shrq	$9, %r11
	xorq	%rax, %r11
	movq	-8(%rsp), %rax                  # 8-byte Reload
	addq	%rax, %r11
	movq	%r11, 32(%rsp)                  # 8-byte Spill
	movq	%rax, %r11
	shlq	$5, %r11
	shrq	$3, %rax
	xorq	%r11, %rax
	movq	8(%rsp), %r11                   # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	leaq	(%r11,%r11), %rax
	shrq	$4, %r11
	xorq	%rax, %r11
	addq	%r15, %r11
	movq	%r11, 152(%rsp)                 # 8-byte Spill
	leaq	(,%r15,4), %rax
	shrq	$5, %r15
	xorq	%rax, %r15
	addq	%rbp, %r15
	leaq	(,%rbp,8), %rax
	shrq	$6, %rbp
	xorq	%rax, %rbp
	movq	-16(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rbp
	movq	%rax, %r11
	shlq	$4, %r11
	shrq	$7, %rax
	xorq	%r11, %rax
	movq	(%rsp), %r11                    # 8-byte Reload
	addq	%r11, %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	movq	%r11, %rax
	shlq	$5, %rax
	shrq	$8, %r11
	xorq	%rax, %r11
	addq	%rdi, %r11
	movq	%r11, 136(%rsp)                 # 8-byte Spill
	leaq	(%rdi,%rdi), %rax
	shrq	$9, %rdi
	xorq	%rax, %rdi
	addq	%r12, %rdi
	leaq	(,%r12,4), %rax
	shrq	$3, %r12
	xorq	%rax, %r12
	addq	%rsi, %r12
	leaq	(,%rsi,8), %rax
	shrq	$4, %rsi
	xorq	%rax, %rsi
	addq	%r10, %rsi
	movq	%rsi, 128(%rsp)                 # 8-byte Spill
	movq	%r10, %rax
	shlq	$4, %rax
	shrq	$5, %r10
	xorq	%rax, %r10
	addq	%r8, %r10
	movq	%r8, %rax
	shlq	$5, %rax
	shrq	$6, %r8
	xorq	%rax, %r8
	addq	%rdx, %r8
	movq	%r8, 16(%rsp)                   # 8-byte Spill
	leaq	(%rdx,%rdx), %rax
	shrq	$7, %rdx
	xorq	%rax, %rdx
	addq	%r14, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	leaq	(,%r14,4), %rax
	shrq	$8, %r14
	xorq	%rax, %r14
	addq	%r9, %r14
	leaq	(,%r9,8), %rax
	shrq	$9, %r9
	xorq	%rax, %r9
	movq	-120(%rsp), %rdx                # 8-byte Reload
	movq	%r9, -104(%rsp)                 # 8-byte Spill
	addq	%rdx, %r9
	movq	72(%rsp), %rax                  # 8-byte Reload
	leaq	2(%rax,%r9), %r9
	movq	-112(%rsp), %rbx                # 8-byte Reload
	leaq	1(%rbx,%rdx), %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	216(%rsp), %rax                 # 8-byte Reload
	movq	%rbx, %rdx
	leaq	1(%rbx,%rax), %rbx
	movq	%rdx, %rax
	movq	208(%rsp), %rdx                 # 8-byte Reload
	movq	%rax, %rcx
	leaq	1(%rax,%rdx), %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdx                # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rcx, %rsi
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rcx                 # 8-byte Reload
	leaq	1(%rsi,%rcx), %rcx
	movq	176(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rsi,%rdx), %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rsi,%rdx), %rdx
	movq	%rdx, 224(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rsi,%rdx), %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	152(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rsi,%rdx), %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	%r15, 120(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r15), %r15
	movq	%rbp, 112(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rbp), %rbp
	movq	144(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rsi,%rdx), %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rsi,%rdx), %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	%rdi, 232(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rdi), %rdi
	movq	%r12, 104(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r12), %r12
	movq	128(%rsp), %rdx                 # 8-byte Reload
	movq	%rsi, %r8
	leaq	1(%rsi,%rdx), %rsi
	movq	%r10, 96(%rsp)                  # 8-byte Spill
	leaq	1(%r8,%r10), %r10
	movq	16(%rsp), %rdx                  # 8-byte Reload
	movq	%r8, %rax
	leaq	1(%r8,%rdx), %r8
	movq	24(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rax,%rdx), %rdx
	movq	%r14, 88(%rsp)                  # 8-byte Spill
	movq	%rax, -112(%rsp)                # 8-byte Spill
	leaq	1(%rax,%r14), %r14
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%r13, %rax
	incq	%rax
	movq	-112(%rsp), %r11                # 8-byte Reload
	movq	%rax, 240(%rsp)                 # 8-byte Spill
	incq	%r11
	movq	%r11, -112(%rsp)                # 8-byte Spill
	addq	$2, 72(%rsp)                    # 8-byte Folded Spill
	cmpq	$-1, 240(%rsp)                  # 8-byte Folded Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	72(%rsp), %rax                  # 8-byte Folded Reload
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rbx                # 8-byte Reload
	addq	%rbx, 88(%rsp)                  # 8-byte Folded Spill
	addq	%rbx, 24(%rsp)                  # 8-byte Folded Spill
	addq	%rbx, 16(%rsp)                  # 8-byte Folded Spill
	addq	%rbx, 96(%rsp)                  # 8-byte Folded Spill
	movq	128(%rsp), %r13                 # 8-byte Reload
	addq	%rbx, %r13
	addq	%rbx, 104(%rsp)                 # 8-byte Folded Spill
	movq	232(%rsp), %r10                 # 8-byte Reload
	addq	%rbx, %r10
	movq	136(%rsp), %rdi                 # 8-byte Reload
	addq	%rbx, %rdi
	movq	144(%rsp), %r8                  # 8-byte Reload
	addq	%rbx, %r8
	addq	%rbx, 112(%rsp)                 # 8-byte Folded Spill
	addq	%rbx, 120(%rsp)                 # 8-byte Folded Spill
	movq	152(%rsp), %r14                 # 8-byte Reload
	addq	%rbx, %r14
	movq	160(%rsp), %r15                 # 8-byte Reload
	addq	%rbx, %r15
	addq	%rbx, 32(%rsp)                  # 8-byte Folded Spill
	movq	176(%rsp), %r9                  # 8-byte Reload
	addq	%rbx, %r9
	movq	168(%rsp), %rbp                 # 8-byte Reload
	addq	%rbx, %rbp
	movq	184(%rsp), %r12                 # 8-byte Reload
	addq	%rbx, %r12
	addq	%rbx, 56(%rsp)                  # 8-byte Folded Spill
	addq	%rbx, 64(%rsp)                  # 8-byte Folded Spill
	addq	%rbx, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rbx, -128(%rsp)                # 8-byte Folded Spill
	addq	%rbx, 48(%rsp)                  # 8-byte Folded Spill
	movq	192(%rsp), %r11                 # 8-byte Reload
	addq	%rbx, %r11
	movq	200(%rsp), %rax                 # 8-byte Reload
	addq	%rbx, %rax
	movq	208(%rsp), %rsi                 # 8-byte Reload
	addq	%rbx, %rsi
	movq	216(%rsp), %rdx                 # 8-byte Reload
	addq	%rbx, %rdx
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rbx
	addq	%rcx, -104(%rsp)                # 8-byte Folded Spill
	movq	%rbx, -88(%rsp)                 # 8-byte Spill
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	%r11, %rcx
	movq	48(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %r11                # 8-byte Reload
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	%r12, -32(%rsp)                 # 8-byte Spill
	movq	%rbp, -128(%rsp)                # 8-byte Spill
	movq	%r9, -24(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rbx                  # 8-byte Reload
	movq	%r15, -8(%rsp)                  # 8-byte Spill
	movq	%r14, 8(%rsp)                   # 8-byte Spill
	movq	120(%rsp), %r15                 # 8-byte Reload
	movq	112(%rsp), %rbp                 # 8-byte Reload
	movq	%r8, -16(%rsp)                  # 8-byte Spill
	movq	%rdi, (%rsp)                    # 8-byte Spill
	movq	%r10, %rdi
	movq	104(%rsp), %r12                 # 8-byte Reload
	movq	%r13, %rsi
	movq	96(%rsp), %r10                  # 8-byte Reload
	movq	16(%rsp), %r8                   # 8-byte Reload
	movq	24(%rsp), %rdx                  # 8-byte Reload
	movq	88(%rsp), %r14                  # 8-byte Reload
	movq	-104(%rsp), %r9                 # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	80(%rsp), %rcx                  # 8-byte Reload
	movq	%rax, %rbx
.LBB0_3:                                # %for.cond.cleanup
	movq	-88(%rsp), %r13                 # 8-byte Reload
	leaq	(,%r13,2), %rax
	addq	%r13, %rax
	movq	-120(%rsp), %r13                # 8-byte Reload
	leaq	(%r13,%r13,4), %r13
	xorq	%rax, %r13
	movq	-96(%rsp), %r11                 # 8-byte Reload
	leaq	(,%r11,8), %rax
	subq	%r11, %rax
	xorq	%r13, %rax
	leaq	(%rcx,%rcx,4), %r11
	leaq	(%rcx,%r11,2), %r11
	movq	-56(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rcx
	xorq	%rcx, %r11
	xorq	%rax, %r11
	movq	-64(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,2), %rax
	leaq	(%rcx,%rax,4), %r13
	movq	-80(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rax,%rax,2), %rax
	xorq	%r13, %rax
	movq	-72(%rsp), %r13                 # 8-byte Reload
	movq	%r13, %rcx
	shlq	$4, %rcx
	addq	%r13, %rcx
	xorq	%rax, %rcx
	xorq	%r11, %rcx
	movq	-48(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11,8), %rax
	leaq	(%r11,%rax,2), %r13
	movq	-40(%rsp), %r11                 # 8-byte Reload
	leaq	(%r11,%r11,4), %rax
	leaq	(%r11,%rax,4), %rax
	xorq	%r13, %rax
	movq	-32(%rsp), %r13                 # 8-byte Reload
	leaq	(,%r13,2), %r11
	addq	%r13, %r11
	shlq	$3, %r11
	subq	%r13, %r11
	xorq	%rax, %r11
	xorq	%rcx, %r11
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rax,%rax,4), %r13
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rax
	leaq	(%rax,%rax,2), %rcx
	xorq	%r13, %rcx
	leaq	(%rbx,%rbx,8), %rax
	leaq	(%rax,%rax,2), %rax
	addq	%rbx, %rbx
	addq	%rax, %rbx
	xorq	%rcx, %rbx
	movq	-8(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rax
	shlq	$5, %rax
	subq	%rcx, %rax
	xorq	%rbx, %rax
	movq	8(%rsp), %rbx                   # 8-byte Reload
	movq	%rbx, %rcx
	shlq	$5, %rcx
	addq	%rbx, %rcx
	xorq	%rax, %rcx
	xorq	%r11, %rcx
	leaq	(,%rbp,8), %rax
	addq	%rbp, %rax
	leaq	(,%rax,4), %r11
	addq	%rbp, %r11
	imulq	$35, %r15, %rax
	xorq	%rax, %r11
	imulq	$39, -16(%rsp), %rbx            # 8-byte Folded Reload
	xorq	%r11, %rbx
	movq	(%rsp), %r11                    # 8-byte Reload
	leaq	(%r11,%r11,4), %rax
	leaq	(%r11,%rax,8), %rax
	xorq	%rbx, %rax
	imulq	$43, %rdi, %r11
	xorq	%rax, %r11
	xorq	%rcx, %r11
	leaq	(%r12,%r12,8), %rax
	leaq	(%rax,%rax,4), %rcx
	imulq	$47, %rsi, %rax
	xorq	%rcx, %rax
	imulq	$49, %r10, %rcx
	xorq	%rax, %rcx
	imulq	$51, %r8, %rax
	xorq	%rcx, %rax
	imulq	$53, %rdx, %rdi
	xorq	%rax, %rdi
	imulq	$55, %r14, %rcx
	xorq	%rdi, %rcx
	xorq	%r11, %rcx
	imulq	$57, %r9, %rax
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
