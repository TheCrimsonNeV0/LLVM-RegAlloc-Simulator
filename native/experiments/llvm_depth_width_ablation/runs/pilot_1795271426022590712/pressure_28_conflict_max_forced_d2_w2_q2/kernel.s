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
	leaq	(%rsi,%rsi,8), %rcx
	movq	(%rdx), %rax
	addq	%rcx, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	8(%rdx), %rax
	addq	%rcx, %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rbp
	movq	16(%rdx), %rax
	addq	%rbp, %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	24(%rdx), %rdi
	addq	%rax, %rdi
	movq	%rdi, -104(%rsp)                # 8-byte Spill
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	32(%rdx), %rdi
	addq	%rbp, %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,4), %r8
	movq	40(%rdx), %r13
	addq	%r8, %r13
	movq	48(%rdx), %rsi
	addq	%rcx, %rsi
	movq	%rsi, -80(%rsp)                 # 8-byte Spill
	movq	56(%rdx), %r15
	addq	%rbp, %r15
	movq	64(%rdx), %r14
	addq	%rcx, %r14
	movq	72(%rdx), %rbx
	addq	%rbp, %rbx
	movq	80(%rdx), %r11
	addq	%rax, %r11
	movq	88(%rdx), %r10
	addq	%r8, %r10
	movq	96(%rdx), %r9
	addq	%r8, %r9
	movq	104(%rdx), %rdi
	addq	%rbp, %rdi
	movq	112(%rdx), %rsi
	addq	%rbp, %rsi
	movq	120(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	128(%rdx), %rax
	addq	%rcx, %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	136(%rdx), %rax
	addq	%rcx, %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	144(%rdx), %rax
	movq	-128(%rsp), %r12                # 8-byte Reload
	addq	%r12, %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	152(%rdx), %rax
	addq	%rcx, %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	160(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	168(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	addq	176(%rdx), %r8
	movq	184(%rdx), %rax
	addq	%rbp, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	192(%rdx), %rax
	addq	%r12, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	addq	200(%rdx), %rcx
	addq	208(%rdx), %r12
	movq	%r12, -128(%rsp)                # 8-byte Spill
	addq	216(%rdx), %rbp
	movq	%rbp, (%rsp)                    # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 16(%rsp)                    # 8-byte Folded Reload
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	16(%rsp)                        # 8-byte Folded Spill
	movq	$-1, -112(%rsp)                 # 8-byte Folded Spill
	movq	$-2, 104(%rsp)                  # 8-byte Folded Spill
	movq	-120(%rsp), %r12                # 8-byte Reload
	movq	-128(%rsp), %rbp                # 8-byte Reload
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%rdx,%rdx), %rcx
	shrq	$3, %rdx
	xorq	%rcx, %rdx
	movq	%rdx, %rcx
	addq	%r12, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	leaq	(,%r12,4), %rcx
	shrq	$4, %r12
	xorq	%rcx, %r12
	movq	%r12, %rdx
	movq	112(%rsp), %r12                 # 8-byte Reload
	addq	%r12, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	leaq	(,%r12,8), %rcx
	shrq	$5, %r12
	xorq	%rcx, %r12
	addq	%rax, %r12
	movq	%r12, 192(%rsp)                 # 8-byte Spill
	movq	%rax, %rcx
	shlq	$4, %rcx
	shrq	$6, %rax
	xorq	%rcx, %rax
	movq	-88(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 184(%rsp)                 # 8-byte Spill
	movq	%rcx, %rax
	shlq	$5, %rax
	shrq	$7, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	addq	%r13, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	leaq	(,%r13,2), %rax
	shrq	$8, %r13
	xorq	%rax, %r13
	movq	-80(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r13
	leaq	(,%rax,4), %rcx
	shrq	$9, %rax
	xorq	%rcx, %rax
	addq	%r15, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	leaq	(,%r15,8), %rax
	shrq	$3, %r15
	xorq	%rax, %r15
	addq	%r14, %r15
	movq	%r14, %rax
	shlq	$4, %rax
	shrq	$4, %r14
	xorq	%rax, %r14
	addq	%rbx, %r14
	movq	%rbx, %rax
	shlq	$5, %rax
	shrq	$5, %rbx
	xorq	%rax, %rbx
	addq	%r11, %rbx
	leaq	(%r11,%r11), %rax
	shrq	$6, %r11
	xorq	%rax, %r11
	addq	%r10, %r11
	leaq	(,%r10,4), %rax
	shrq	$7, %r10
	xorq	%rax, %r10
	addq	%r9, %r10
	leaq	(,%r9,8), %rax
	shrq	$8, %r9
	xorq	%rax, %r9
	addq	%rdi, %r9
	movq	%rdi, %rax
	shlq	$4, %rax
	shrq	$9, %rdi
	xorq	%rax, %rdi
	addq	%rsi, %rdi
	movq	%rsi, %rax
	shlq	$5, %rax
	shrq	$3, %rsi
	xorq	%rax, %rsi
	movq	120(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rsi
	movq	%rsi, 160(%rsp)                 # 8-byte Spill
	leaq	(%rax,%rax), %rcx
	shrq	$4, %rax
	xorq	%rcx, %rax
	movq	-64(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	leaq	(,%rcx,4), %rax
	shrq	$5, %rcx
	xorq	%rax, %rcx
	movq	-56(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	leaq	(,%rax,8), %rcx
	shrq	$6, %rax
	xorq	%rcx, %rax
	movq	-48(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	%rcx, %rax
	shlq	$4, %rax
	shrq	$7, %rcx
	xorq	%rax, %rcx
	movq	-72(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	movq	%rax, %rcx
	shlq	$5, %rcx
	shrq	$8, %rax
	xorq	%rcx, %rax
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rcx), %rax
	shrq	$9, %rcx
	xorq	%rax, %rcx
	movq	-32(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	leaq	(,%rax,4), %rcx
	shrq	$3, %rax
	xorq	%rcx, %rax
	addq	%r8, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	leaq	(,%r8,8), %rax
	shrq	$4, %r8
	xorq	%rax, %r8
	movq	-24(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r8
	movq	%r8, 56(%rsp)                   # 8-byte Spill
	movq	%rax, %rcx
	shlq	$4, %rcx
	shrq	$5, %rax
	xorq	%rcx, %rax
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	%rcx, %rax
	shlq	$5, %rax
	shrq	$6, %rcx
	xorq	%rax, %rcx
	movq	-8(%rsp), %rax                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	leaq	(%rax,%rax), %rcx
	shrq	$7, %rax
	xorq	%rcx, %rax
	addq	%rbp, %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	leaq	(,%rbp,4), %rax
	shrq	$8, %rbp
	xorq	%rax, %rbp
	movq	(%rsp), %rax                    # 8-byte Reload
	addq	%rax, %rbp
	movq	%rbp, 24(%rsp)                  # 8-byte Spill
	leaq	(,%rax,8), %rcx
	shrq	$9, %rax
	xorq	%rcx, %rax
	movq	-104(%rsp), %rcx                # 8-byte Reload
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	leaq	(%rcx,%rax), %rdx
	movq	104(%rsp), %rax                 # 8-byte Reload
	leaq	2(%rax,%rdx), %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	-112(%rsp), %r12                # 8-byte Reload
	leaq	1(%r12,%rcx), %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	%r12, %rcx
	leaq	1(%r12,%rax), %r12
	movq	192(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rax
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rcx,%rax), %rax
	movq	%rcx, %rsi
	movq	176(%rsp), %rcx                 # 8-byte Reload
	leaq	1(%rsi,%rcx), %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	%r13, 232(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r13), %r13
	movq	168(%rsp), %rcx                 # 8-byte Reload
	leaq	1(%rsi,%rcx), %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	%r15, 224(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r15), %r15
	movq	%r14, 216(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r14), %r14
	movq	%rbx, 208(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rbx), %rbx
	movq	%r11, 200(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r11), %r11
	movq	%r10, 144(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r10), %r10
	movq	%r9, 136(%rsp)                  # 8-byte Spill
	leaq	1(%rsi,%r9), %r9
	movq	%rdi, 128(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rdi), %rdi
	movq	160(%rsp), %rcx                 # 8-byte Reload
	movq	%rsi, %r8
	leaq	1(%rsi,%rcx), %rsi
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	1(%r8,%rcx), %rcx
	movq	%rcx, 120(%rsp)                 # 8-byte Spill
	movq	96(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%r8,%rcx), %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%r8,%rcx), %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%r8,%rcx), %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%r8,%rcx), %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%r8,%rcx), %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rcx                 # 8-byte Reload
	leaq	1(%r8,%rcx), %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rcx                  # 8-byte Reload
	movq	%r8, %rbp
	leaq	1(%r8,%rcx), %r8
	movq	48(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rbp,%rcx), %rcx
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rcx                  # 8-byte Reload
	leaq	1(%rbp,%rcx), %rcx
	movq	%rcx, -16(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rcx                  # 8-byte Reload
	movq	%rbp, -112(%rsp)                # 8-byte Spill
	leaq	1(%rbp,%rcx), %rcx
	movq	%rcx, -8(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	movq	-112(%rsp), %rbp                # 8-byte Reload
	leaq	1(%rbp,%rcx), %rbp
	movq	16(%rsp), %rcx                  # 8-byte Reload
	movq	-112(%rsp), %rdx                # 8-byte Reload
	leaq	1(%rcx,%rdx), %rcx
	movq	%rcx, 240(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	movq	-112(%rsp), %rcx                # 8-byte Reload
	incq	%rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	addq	$2, 104(%rsp)                   # 8-byte Folded Spill
	cmpq	$-1, 240(%rsp)                  # 8-byte Folded Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	8(%rsp), %rax                   # 8-byte Reload
	addq	104(%rsp), %rax                 # 8-byte Folded Reload
	movq	%rax, %r13
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, 24(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 32(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 56(%rsp)                  # 8-byte Folded Spill
	movq	152(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	addq	%rdx, 64(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 72(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 80(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 88(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 96(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, -128(%rsp)                # 8-byte Folded Spill
	movq	160(%rsp), %rbp                 # 8-byte Reload
	addq	%rdx, %rbp
	addq	%rdx, 128(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, 136(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, 144(%rsp)                 # 8-byte Folded Spill
	movq	200(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	movq	208(%rsp), %rbx                 # 8-byte Reload
	addq	%rdx, %rbx
	movq	216(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	movq	224(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	movq	168(%rsp), %rdi                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	232(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	176(%rsp), %r9                  # 8-byte Reload
	addq	%rdx, %r9
	movq	184(%rsp), %r8                  # 8-byte Reload
	addq	%rdx, %r8
	movq	192(%rsp), %rcx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	%rdx, %rax
	movq	-104(%rsp), %r10                # 8-byte Reload
	addq	%r10, %rdx
	addq	%r10, %r13
	movq	%r13, 8(%rsp)                   # 8-byte Spill
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	%rcx, %rdx
	movq	%r8, -104(%rsp)                 # 8-byte Spill
	movq	%r9, -88(%rsp)                  # 8-byte Spill
	movq	%rsi, %r13
	movq	%rdi, -80(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %r10                 # 8-byte Reload
	movq	136(%rsp), %r9                  # 8-byte Reload
	movq	128(%rsp), %rdi                 # 8-byte Reload
	movq	%rbp, %rsi
	movq	-128(%rsp), %rcx                # 8-byte Reload
	movq	96(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %r8                   # 8-byte Reload
	movq	%r8, -56(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %r8                   # 8-byte Reload
	movq	%r8, -48(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %r8                   # 8-byte Reload
	movq	%r8, -72(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %r8                   # 8-byte Reload
	movq	%r8, -40(%rsp)                  # 8-byte Spill
	movq	%r12, -32(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %r8                   # 8-byte Reload
	movq	48(%rsp), %r12                  # 8-byte Reload
	movq	%r12, -24(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %r12                  # 8-byte Reload
	movq	%r12, -16(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %r12                  # 8-byte Reload
	movq	%r12, -8(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %r12                  # 8-byte Reload
	movq	%r12, -128(%rsp)                # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	-96(%rsp), %r12                 # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	120(%rsp), %rcx                 # 8-byte Reload
	movq	-96(%rsp), %r12                 # 8-byte Reload
	movq	-120(%rsp), %rax                # 8-byte Reload
	movq	112(%rsp), %rdx                 # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%r12,%r12,2), %r12
	leaq	(%rax,%rax,4), %rax
	xorq	%r12, %rax
	leaq	(,%rdx,8), %r12
	subq	%rdx, %r12
	xorq	%rax, %r12
	movq	-88(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,4), %rdx
	leaq	(%rax,%rdx,2), %rdx
	movq	-104(%rsp), %rax                # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	xorq	%rax, %rdx
	xorq	%r12, %rdx
	leaq	(,%r13,2), %rax
	addq	%r13, %rax
	leaq	(%r13,%rax,4), %r12
	movq	-80(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,4), %rax
	leaq	(%rax,%rax,2), %rax
	xorq	%r12, %rax
	movq	%r15, %r12
	shlq	$4, %r12
	addq	%r15, %r12
	xorq	%rax, %r12
	xorq	%rdx, %r12
	leaq	(%r14,%r14,8), %rax
	leaq	(%r14,%rax,2), %rax
	leaq	(%rbx,%rbx,4), %rdx
	leaq	(%rbx,%rdx,4), %rdx
	xorq	%rax, %rdx
	leaq	(%r11,%r11,2), %rax
	shlq	$3, %rax
	subq	%r11, %rax
	xorq	%rdx, %rax
	xorq	%r12, %rax
	leaq	(%r10,%r10,4), %rdx
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%r9,%r9,8), %r9
	leaq	(%r9,%r9,2), %r9
	xorq	%rdx, %r9
	leaq	(%rdi,%rdi,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	addq	%rdi, %rdi
	addq	%rdx, %rdi
	xorq	%r9, %rdi
	movq	%rsi, %rdx
	shlq	$5, %rdx
	subq	%rsi, %rdx
	xorq	%rdi, %rdx
	movq	%rcx, %rsi
	shlq	$5, %rsi
	addq	%rcx, %rsi
	xorq	%rdx, %rsi
	xorq	%rax, %rsi
	movq	-56(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rax,%rcx,4), %rax
	imulq	$35, -64(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$39, -48(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	movq	-72(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,4), %rdx
	leaq	(%rax,%rdx,8), %rax
	xorq	%rcx, %rax
	imulq	$43, -40(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%rsi, %rcx
	movq	-32(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, %r8, %rdx
	xorq	%rax, %rdx
	imulq	$49, -24(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$51, -16(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	imulq	$53, -8(%rsp), %rax             # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$55, -128(%rsp), %rdx           # 8-byte Folded Reload
	xorq	%rax, %rdx
	xorq	%rcx, %rdx
	imulq	$57, (%rsp), %rax               # 8-byte Folded Reload
	xorq	%rdx, %rax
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
