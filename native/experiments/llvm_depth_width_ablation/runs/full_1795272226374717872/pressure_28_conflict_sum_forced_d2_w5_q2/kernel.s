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
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	8(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,2), %r13
	movq	16(%rdx), %r11
	addq	%r13, %r11
	movq	%rsi, %rdi
	shlq	$4, %rdi
	addq	%rsi, %rdi
	movq	24(%rdx), %r8
	addq	%rdi, %r8
	movq	%r8, -72(%rsp)                  # 8-byte Spill
	movq	32(%rdx), %r8
	addq	%r13, %r8
	movq	%r8, -80(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,4), %r8
	movq	40(%rdx), %rsi
	addq	%r8, %rsi
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	movq	48(%rdx), %r14
	addq	%rax, %r14
	movq	56(%rdx), %r9
	addq	%r13, %r9
	movq	64(%rdx), %r12
	addq	%rax, %r12
	movq	72(%rdx), %rbp
	addq	%r13, %rbp
	movq	80(%rdx), %r10
	addq	%rdi, %r10
	movq	88(%rdx), %rcx
	addq	%r8, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	96(%rdx), %rcx
	addq	%r8, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	104(%rdx), %r15
	addq	%r13, %r15
	movq	112(%rdx), %rcx
	addq	%r13, %rcx
	movq	120(%rdx), %rsi
	addq	%r8, %rsi
	movq	%rsi, -112(%rsp)                # 8-byte Spill
	movq	128(%rdx), %rsi
	addq	%rax, %rsi
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	movq	136(%rdx), %rsi
	addq	%rax, %rsi
	movq	%rsi, -56(%rsp)                 # 8-byte Spill
	movq	144(%rdx), %rsi
	addq	%rdi, %rsi
	movq	%rsi, -32(%rsp)                 # 8-byte Spill
	movq	152(%rdx), %rbx
	addq	%rax, %rbx
	movq	160(%rdx), %rsi
	addq	%r8, %rsi
	movq	%rsi, -48(%rsp)                 # 8-byte Spill
	movq	168(%rdx), %rsi
	addq	%r8, %rsi
	movq	%rsi, -40(%rsp)                 # 8-byte Spill
	addq	176(%rdx), %r8
	movq	184(%rdx), %rsi
	addq	%r13, %rsi
	movq	%rsi, -24(%rsp)                 # 8-byte Spill
	movq	192(%rdx), %rsi
	addq	%rdi, %rsi
	addq	200(%rdx), %rax
	addq	208(%rdx), %rdi
	addq	216(%rdx), %r13
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 16(%rsp)                    # 8-byte Folded Reload
	movq	%r13, (%rsp)                    # 8-byte Spill
	movq	%rdi, -8(%rsp)                  # 8-byte Spill
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	16(%rsp)                        # 8-byte Folded Spill
	movq	$-1, 64(%rsp)                   # 8-byte Folded Spill
	movq	$-2, 72(%rsp)                   # 8-byte Folded Spill
	movq	%r14, %rax
	movq	%r11, %r14
	movq	-112(%rsp), %r13                # 8-byte Reload
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %r11                # 8-byte Reload
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rax                # 8-byte Reload
	shrq	$3, %rax
	xorq	-128(%rsp), %rax                # 8-byte Folded Reload
	addq	-88(%rsp), %rax                 # 8-byte Folded Reload
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	-88(%rsp), %rax                 # 8-byte Reload
	leaq	(,%rax,4), %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	-88(%rsp), %rax                 # 8-byte Reload
	shrq	$4, %rax
	xorq	-120(%rsp), %rax                # 8-byte Folded Reload
	addq	%r14, %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	leaq	(,%r14,8), %rax
	shrq	$5, %r14
	xorq	%rax, %r14
	movq	-72(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r14
	movq	%r14, 184(%rsp)                 # 8-byte Spill
	movq	%rax, %r14
	shlq	$4, %r14
	shrq	$6, %rax
	xorq	%r14, %rax
	movq	-80(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %rax
	movq	%rax, 176(%rsp)                 # 8-byte Spill
	movq	%r14, %rax
	shlq	$5, %rax
	shrq	$7, %r14
	xorq	%rax, %r14
	movq	%r14, %rax
	addq	%rdi, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	leaq	(%rdi,%rdi), %rax
	shrq	$8, %rdi
	xorq	%rax, %rdi
	movq	152(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rdi
	movq	%rdi, -128(%rsp)                # 8-byte Spill
	leaq	(,%rax,4), %rdi
	shrq	$9, %rax
	xorq	%rdi, %rax
	addq	%r9, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	leaq	(,%r9,8), %rax
	shrq	$3, %r9
	xorq	%rax, %r9
	addq	%r12, %r9
	movq	%r12, %rax
	shlq	$4, %rax
	shrq	$4, %r12
	xorq	%rax, %r12
	addq	%rbp, %r12
	movq	%rbp, %rax
	shlq	$5, %rax
	shrq	$5, %rbp
	xorq	%rax, %rbp
	addq	%r10, %rbp
	leaq	(%r10,%r10), %rax
	shrq	$6, %r10
	xorq	%rax, %r10
	addq	%rdx, %r10
	leaq	(,%rdx,4), %rax
	shrq	$7, %rdx
	xorq	%rax, %rdx
	addq	%r11, %rdx
	leaq	(,%r11,8), %rax
	shrq	$8, %r11
	xorq	%rax, %r11
	addq	%r15, %r11
	movq	%r15, %rax
	shlq	$4, %rax
	shrq	$9, %r15
	xorq	%rax, %r15
	addq	%rcx, %r15
	movq	%rcx, %rax
	shlq	$5, %rax
	shrq	$3, %rcx
	xorq	%rax, %rcx
	addq	%r13, %rcx
	leaq	(,%r13,2), %rax
	shrq	$4, %r13
	xorq	%rax, %r13
	movq	-64(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r13
	leaq	(,%rax,4), %rdi
	shrq	$5, %rax
	xorq	%rdi, %rax
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	leaq	(,%rdi,8), %rax
	shrq	$6, %rdi
	xorq	%rax, %rdi
	movq	-32(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rdi
	movq	%rdi, 136(%rsp)                 # 8-byte Spill
	movq	%rax, %rdi
	shlq	$4, %rdi
	shrq	$7, %rax
	xorq	%rdi, %rax
	addq	%rbx, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	%rbx, %rax
	shlq	$5, %rax
	shrq	$8, %rbx
	xorq	%rax, %rbx
	movq	-48(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rbx
	leaq	(%rdi,%rdi), %rax
	shrq	$9, %rdi
	xorq	%rax, %rdi
	movq	-40(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rdi
	movq	%rdi, 40(%rsp)                  # 8-byte Spill
	leaq	(,%rax,4), %rdi
	shrq	$3, %rax
	xorq	%rdi, %rax
	addq	%r8, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	leaq	(,%r8,8), %rax
	shrq	$4, %r8
	xorq	%rax, %r8
	movq	-24(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r8
	movq	%rax, %rdi
	shlq	$4, %rdi
	shrq	$5, %rax
	xorq	%rdi, %rax
	addq	%rsi, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	%rsi, %rax
	shlq	$5, %rax
	shrq	$6, %rsi
	xorq	%rax, %rsi
	movq	-16(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rsi
	leaq	(%rax,%rax), %rdi
	shrq	$7, %rax
	xorq	%rdi, %rax
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	addq	%rdi, %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	leaq	(,%rdi,4), %rax
	shrq	$8, %rdi
	xorq	%rax, %rdi
	movq	(%rsp), %rax                    # 8-byte Reload
	addq	%rax, %rdi
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	(,%rax,8), %rdi
	shrq	$9, %rax
	xorq	%rdi, %rax
	movq	-104(%rsp), %rdi                # 8-byte Reload
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	leaq	(%rdi,%rax), %r14
	movq	72(%rsp), %rax                  # 8-byte Reload
	leaq	2(%rax,%r14), %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	64(%rsp), %r14                  # 8-byte Reload
	leaq	1(%r14,%rdi), %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	-112(%rsp), %rdi                # 8-byte Reload
	movq	%r14, %rax
	leaq	1(%r14,%rdi), %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%r14,%rdi), %rdi
	movq	%rdi, 240(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%r14,%rdi), %rdi
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rdi                 # 8-byte Reload
	leaq	1(%r14,%rdi), %rdi
	movq	%rdi, -80(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdi                # 8-byte Reload
	leaq	1(%r14,%rdi), %rdi
	movq	160(%rsp), %r14                 # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, 152(%rsp)                 # 8-byte Spill
	movq	%r9, 128(%rsp)                  # 8-byte Spill
	leaq	1(%rax,%r9), %r9
	movq	%r12, 224(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r12), %r12
	movq	%rbp, 216(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%rbp), %rbp
	movq	%r10, 208(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r10), %r10
	movq	%rdx, 120(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%rdx), %rdx
	movq	%r11, 200(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r11), %r11
	movq	%r15, 112(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r15), %r15
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%rcx), %rcx
	movq	%r13, 192(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r13), %r13
	movq	144(%rsp), %r14                 # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, -64(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %r14                 # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, -56(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %r14                 # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, -32(%rsp)                 # 8-byte Spill
	movq	%rbx, 96(%rsp)                  # 8-byte Spill
	leaq	1(%rax,%rbx), %rbx
	movq	40(%rsp), %r14                  # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, -48(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %r14                  # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, -40(%rsp)                 # 8-byte Spill
	movq	%r8, 88(%rsp)                   # 8-byte Spill
	leaq	1(%rax,%r8), %r8
	movq	48(%rsp), %r14                  # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, -24(%rsp)                 # 8-byte Spill
	movq	%rsi, 80(%rsp)                  # 8-byte Spill
	leaq	1(%rax,%rsi), %rsi
	movq	32(%rsp), %r14                  # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, -16(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %r14                  # 8-byte Reload
	leaq	1(%rax,%r14), %r14
	movq	%r14, -8(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %r14                  # 8-byte Reload
	addq	%rax, %r14
	incq	%r14
	movq	%r14, 232(%rsp)                 # 8-byte Spill
	movq	240(%rsp), %r14                 # 8-byte Reload
	incq	%rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	addq	$2, 72(%rsp)                    # 8-byte Folded Spill
	cmpq	$-1, 232(%rsp)                  # 8-byte Folded Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	8(%rsp), %rax                   # 8-byte Reload
	addq	72(%rsp), %rax                  # 8-byte Folded Reload
	movq	%rax, %r15
	movq	64(%rsp), %r13                  # 8-byte Reload
	addq	%r13, 24(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 32(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 80(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 48(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 88(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 56(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 40(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 96(%rsp)                  # 8-byte Folded Spill
	addq	%r13, -96(%rsp)                 # 8-byte Folded Spill
	movq	136(%rsp), %rdx                 # 8-byte Reload
	addq	%r13, %rdx
	movq	144(%rsp), %rbx                 # 8-byte Reload
	addq	%r13, %rbx
	movq	192(%rsp), %r8                  # 8-byte Reload
	addq	%r13, %r8
	addq	%r13, 104(%rsp)                 # 8-byte Folded Spill
	addq	%r13, 112(%rsp)                 # 8-byte Folded Spill
	movq	200(%rsp), %rdi                 # 8-byte Reload
	addq	%r13, %rdi
	addq	%r13, 120(%rsp)                 # 8-byte Folded Spill
	movq	208(%rsp), %r10                 # 8-byte Reload
	addq	%r13, %r10
	movq	216(%rsp), %rbp                 # 8-byte Reload
	addq	%r13, %rbp
	movq	224(%rsp), %r12                 # 8-byte Reload
	addq	%r13, %r12
	addq	%r13, 128(%rsp)                 # 8-byte Folded Spill
	movq	160(%rsp), %r14                 # 8-byte Reload
	addq	%r13, %r14
	addq	%r13, -128(%rsp)                # 8-byte Folded Spill
	movq	168(%rsp), %rsi                 # 8-byte Reload
	addq	%r13, %rsi
	movq	176(%rsp), %rcx                 # 8-byte Reload
	addq	%r13, %rcx
	movq	184(%rsp), %r11                 # 8-byte Reload
	addq	%r13, %r11
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%r13, %rax
	movq	-104(%rsp), %r9                 # 8-byte Reload
	addq	%r9, %r13
	addq	%r9, %r15
	movq	%r15, 8(%rsp)                   # 8-byte Spill
	movq	%r13, -120(%rsp)                # 8-byte Spill
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	%rsi, -80(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %r13                # 8-byte Reload
	movq	128(%rsp), %r9                  # 8-byte Reload
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	%rdi, -104(%rsp)                # 8-byte Spill
	movq	112(%rsp), %r15                 # 8-byte Reload
	movq	104(%rsp), %rcx                 # 8-byte Reload
	movq	%r8, -112(%rsp)                 # 8-byte Spill
	movq	%rbx, -64(%rsp)                 # 8-byte Spill
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	96(%rsp), %rbx                  # 8-byte Reload
	movq	40(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %r8                   # 8-byte Reload
	movq	48(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rsi                  # 8-byte Reload
	movq	32(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	%rax, (%rsp)                    # 8-byte Spill
	jmp	.LBB0_3
.LBB0_1:
	movq	-96(%rsp), %r13                 # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	movq	-80(%rsp), %rdi                 # 8-byte Reload
	movq	-120(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rax
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%rax, %rdx
	movq	%rdx, %rax
	leaq	(,%r11,8), %rdx
	subq	%r11, %rdx
	xorq	%rax, %rdx
	leaq	(%rdi,%rdi,4), %rax
	leaq	(%rdi,%rax,2), %rdi
	movq	-72(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	xorq	%rax, %rdi
	xorq	%rdx, %rdi
	leaq	(,%r13,2), %rax
	addq	%r13, %rax
	leaq	(,%rax,4), %rax
	addq	%r13, %rax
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
	movq	-128(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%rdx,%rdx,4), %rdi
	movq	-104(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rdi, %rdx
	leaq	(%r15,%r15,8), %rdi
	leaq	(%rdi,%rdi,2), %rdi
	addq	%r15, %r15
	addq	%rdi, %r15
	xorq	%rdx, %r15
	movq	%rcx, %rdx
	shlq	$5, %rdx
	subq	%rcx, %rdx
	xorq	%r15, %rdx
	movq	-112(%rsp), %rcx                # 8-byte Reload
	movq	%rcx, %rdi
	shlq	$5, %rdi
	addq	%rcx, %rdi
	xorq	%rdx, %rdi
	xorq	%rax, %rdi
	movq	-56(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rax,%rcx,4), %rax
	imulq	$35, -64(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$39, -32(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	leaq	(%rbx,%rbx,4), %rax
	leaq	(%rbx,%rax,8), %rax
	xorq	%rcx, %rax
	imulq	$43, -48(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%rdi, %rcx
	movq	-40(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, %r8, %rdx
	xorq	%rax, %rdx
	imulq	$49, -24(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$51, %rsi, %rdx
	xorq	%rax, %rdx
	imulq	$53, -16(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$55, -8(%rsp), %rdx             # 8-byte Folded Reload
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
