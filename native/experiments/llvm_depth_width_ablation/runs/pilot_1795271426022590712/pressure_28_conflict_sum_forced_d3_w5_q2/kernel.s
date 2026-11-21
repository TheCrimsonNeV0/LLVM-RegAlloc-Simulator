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
	leaq	(%rsi,%rsi,8), %r12
	movq	(%rdx), %rax
	addq	%r12, %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	8(%rdx), %rax
	addq	%r12, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %r9
	movq	16(%rdx), %rbx
	addq	%r9, %rbx
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	24(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	%rax, %r10
	movq	32(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,4), %rsi
	movq	40(%rdx), %rax
	addq	%rsi, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	48(%rdx), %rbp
	addq	%r12, %rbp
	movq	56(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	64(%rdx), %r8
	addq	%r12, %r8
	movq	72(%rdx), %rax
	addq	%r9, %rax
	movq	80(%rdx), %rcx
	addq	%r10, %rcx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	88(%rdx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	96(%rdx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	104(%rdx), %r15
	addq	%r9, %r15
	movq	112(%rdx), %r14
	addq	%r9, %r14
	movq	120(%rdx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	128(%rdx), %rcx
	addq	%r12, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	movq	136(%rdx), %rcx
	addq	%r12, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	144(%rdx), %rcx
	addq	%r10, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	152(%rdx), %rcx
	addq	%r12, %rcx
	movq	160(%rdx), %rdi
	addq	%rsi, %rdi
	movq	%rdi, -32(%rsp)                 # 8-byte Spill
	movq	168(%rdx), %rdi
	addq	%rsi, %rdi
	addq	176(%rdx), %rsi
	movq	%rsi, -24(%rsp)                 # 8-byte Spill
	movq	184(%rdx), %rsi
	addq	%r9, %rsi
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	movq	192(%rdx), %rsi
	addq	%r10, %rsi
	addq	200(%rdx), %r12
	movq	%r12, -8(%rsp)                  # 8-byte Spill
	addq	208(%rdx), %r10
	addq	216(%rdx), %r9
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 16(%rsp)                    # 8-byte Folded Reload
	movq	%r9, 8(%rsp)                    # 8-byte Spill
	movq	%r10, (%rsp)                    # 8-byte Spill
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	16(%rsp)                        # 8-byte Folded Spill
	movq	$-1, 32(%rsp)                   # 8-byte Folded Spill
	movq	$-2, 40(%rsp)                   # 8-byte Folded Spill
	movq	-112(%rsp), %rdx                # 8-byte Reload
	movq	%rbx, -72(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rbx                 # 8-byte Reload
	movq	-128(%rsp), %r13                # 8-byte Reload
	movq	-104(%rsp), %r10                # 8-byte Reload
	movq	-80(%rsp), %r12                 # 8-byte Reload
	movq	%rbp, 192(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %r11                 # 8-byte Reload
	movq	-120(%rsp), %r9                 # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r12,%r12), %rbp
	shrq	$3, %r12
	xorq	%rbp, %r12
	addq	%r13, %r12
	movq	%r12, 208(%rsp)                 # 8-byte Spill
	leaq	(,%r13,4), %r12
	shrq	$4, %r13
	xorq	%r12, %r13
	movq	%r13, %rbp
	movq	-72(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %rbp
	movq	%rbp, -112(%rsp)                # 8-byte Spill
	leaq	(,%r13,8), %r12
	shrq	$5, %r13
	xorq	%r12, %r13
	movq	-56(%rsp), %r12                 # 8-byte Reload
	addq	%r12, %r13
	movq	%r13, 216(%rsp)                 # 8-byte Spill
	movq	%r12, %r13
	shlq	$4, %r13
	shrq	$6, %r12
	xorq	%r13, %r12
	movq	-64(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %r12
	movq	%r12, -96(%rsp)                 # 8-byte Spill
	movq	%r13, %r12
	shlq	$5, %r12
	shrq	$7, %r13
	xorq	%r12, %r13
	movq	%r13, %r12
	movq	48(%rsp), %r13                  # 8-byte Reload
	addq	%r13, %r12
	movq	%r12, -104(%rsp)                # 8-byte Spill
	leaq	(,%r13,2), %r12
	shrq	$8, %r13
	xorq	%r12, %r13
	movq	%r13, %r12
	movq	192(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %r12
	movq	%r12, -128(%rsp)                # 8-byte Spill
	leaq	(,%r13,4), %r12
	shrq	$9, %r13
	xorq	%r12, %r13
	movq	%r13, %r12
	movq	56(%rsp), %r13                  # 8-byte Reload
	addq	%r13, %r12
	movq	%r12, 200(%rsp)                 # 8-byte Spill
	leaq	(,%r13,8), %r12
	shrq	$3, %r13
	xorq	%r12, %r13
	movq	%r13, %r12
	addq	%r8, %r12
	movq	%r12, -120(%rsp)                # 8-byte Spill
	movq	%r8, %r12
	shlq	$4, %r12
	shrq	$4, %r8
	xorq	%r12, %r8
	addq	%rax, %r8
	movq	%rax, %r12
	shlq	$5, %r12
	shrq	$5, %rax
	xorq	%r12, %rax
	addq	%rbx, %rax
	leaq	(%rbx,%rbx), %r12
	shrq	$6, %rbx
	xorq	%r12, %rbx
	addq	%r11, %rbx
	leaq	(,%r11,4), %r12
	shrq	$7, %r11
	xorq	%r12, %r11
	addq	%r10, %r11
	leaq	(,%r10,8), %r12
	shrq	$8, %r10
	xorq	%r12, %r10
	addq	%r15, %r10
	movq	%r15, %r12
	shlq	$4, %r12
	shrq	$9, %r15
	xorq	%r12, %r15
	addq	%r14, %r15
	movq	%r14, %r12
	shlq	$5, %r12
	shrq	$3, %r14
	xorq	%r12, %r14
	addq	%rdx, %r14
	leaq	(%rdx,%rdx), %r12
	shrq	$4, %rdx
	xorq	%r12, %rdx
	movq	-48(%rsp), %r12                 # 8-byte Reload
	addq	%r12, %rdx
	leaq	(,%r12,4), %r13
	shrq	$5, %r12
	xorq	%r13, %r12
	addq	%r9, %r12
	movq	%r12, -88(%rsp)                 # 8-byte Spill
	leaq	(,%r9,8), %r12
	shrq	$6, %r9
	xorq	%r12, %r9
	movq	-40(%rsp), %r12                 # 8-byte Reload
	addq	%r12, %r9
	movq	%r12, %r13
	shlq	$4, %r13
	shrq	$7, %r12
	xorq	%r13, %r12
	addq	%rcx, %r12
	movq	%r12, 184(%rsp)                 # 8-byte Spill
	movq	%rcx, %r12
	shlq	$5, %r12
	shrq	$8, %rcx
	xorq	%r12, %rcx
	movq	-32(%rsp), %r12                 # 8-byte Reload
	addq	%r12, %rcx
	leaq	(%r12,%r12), %r13
	shrq	$9, %r12
	xorq	%r13, %r12
	addq	%rdi, %r12
	movq	%r12, 176(%rsp)                 # 8-byte Spill
	leaq	(,%rdi,4), %r12
	shrq	$3, %rdi
	xorq	%r12, %rdi
	movq	-24(%rsp), %r12                 # 8-byte Reload
	addq	%r12, %rdi
	leaq	(,%r12,8), %r13
	shrq	$4, %r12
	xorq	%r13, %r12
	movq	-16(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %r12
	movq	%r12, 168(%rsp)                 # 8-byte Spill
	movq	%r13, %r12
	shlq	$4, %r12
	shrq	$5, %r13
	xorq	%r12, %r13
	addq	%rsi, %r13
	movq	%r13, 160(%rsp)                 # 8-byte Spill
	movq	%rsi, %r12
	shlq	$5, %r12
	shrq	$6, %rsi
	xorq	%r12, %rsi
	movq	-8(%rsp), %r12                  # 8-byte Reload
	addq	%r12, %rsi
	leaq	(%r12,%r12), %r13
	shrq	$7, %r12
	xorq	%r13, %r12
	movq	(%rsp), %r13                    # 8-byte Reload
	addq	%r13, %r12
	movq	%r12, 24(%rsp)                  # 8-byte Spill
	leaq	(,%r13,4), %r12
	shrq	$8, %r13
	xorq	%r12, %r13
	movq	8(%rsp), %r12                   # 8-byte Reload
	addq	%r12, %r13
	movq	%r13, 152(%rsp)                 # 8-byte Spill
	leaq	(,%r12,8), %r13
	shrq	$9, %r12
	xorq	%r13, %r12
	movq	%r12, 224(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %r13                 # 8-byte Reload
	leaq	(%r12,%r13), %rbp
	movq	40(%rsp), %r12                  # 8-byte Reload
	leaq	2(%r12,%rbp), %r12
	movq	%r12, 8(%rsp)                   # 8-byte Spill
	movq	32(%rsp), %rbp                  # 8-byte Reload
	leaq	1(%rbp,%r13), %r12
	movq	%r12, -80(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %r13                # 8-byte Reload
	movq	%rbp, %r12
	leaq	1(%rbp,%r13), %r13
	movq	216(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -72(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -56(%rsp)                 # 8-byte Spill
	movq	-104(%rsp), %rbp                # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -64(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rbp                # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, 48(%rsp)                  # 8-byte Spill
	movq	200(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, 192(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %rbp                # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, 56(%rsp)                  # 8-byte Spill
	movq	%r8, 144(%rsp)                  # 8-byte Spill
	leaq	1(%r12,%r8), %r8
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	leaq	1(%r12,%rax), %rax
	movq	%rbx, 128(%rsp)                 # 8-byte Spill
	leaq	1(%r12,%rbx), %rbx
	movq	%r11, 120(%rsp)                 # 8-byte Spill
	leaq	1(%r12,%r11), %r11
	movq	%r10, 232(%rsp)                 # 8-byte Spill
	leaq	1(%r12,%r10), %r10
	movq	%r15, 112(%rsp)                 # 8-byte Spill
	leaq	1(%r12,%r15), %r15
	movq	%r14, 104(%rsp)                 # 8-byte Spill
	leaq	1(%r12,%r14), %r14
	movq	%rdx, 96(%rsp)                  # 8-byte Spill
	leaq	1(%r12,%rdx), %rdx
	movq	-88(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -48(%rsp)                 # 8-byte Spill
	movq	%r9, 88(%rsp)                   # 8-byte Spill
	leaq	1(%r12,%r9), %r9
	movq	184(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -40(%rsp)                 # 8-byte Spill
	movq	%rcx, 80(%rsp)                  # 8-byte Spill
	leaq	1(%r12,%rcx), %rcx
	movq	176(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -32(%rsp)                 # 8-byte Spill
	movq	%rdi, 72(%rsp)                  # 8-byte Spill
	leaq	1(%r12,%rdi), %rdi
	movq	168(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -24(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -16(%rsp)                 # 8-byte Spill
	movq	%rsi, 64(%rsp)                  # 8-byte Spill
	leaq	1(%r12,%rsi), %rsi
	movq	24(%rsp), %rbp                  # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, -8(%rsp)                  # 8-byte Spill
	movq	152(%rsp), %rbp                 # 8-byte Reload
	leaq	1(%r12,%rbp), %rbp
	movq	%rbp, (%rsp)                    # 8-byte Spill
	movq	16(%rsp), %rbp                  # 8-byte Reload
	addq	%r12, %rbp
	incq	%rbp
	movq	%rbp, 240(%rsp)                 # 8-byte Spill
	incq	%r12
	movq	%r12, %rbp
	movq	-80(%rsp), %r12                 # 8-byte Reload
	movq	%rbp, 32(%rsp)                  # 8-byte Spill
	addq	$2, 40(%rsp)                    # 8-byte Folded Spill
	cmpq	$-1, 240(%rsp)                  # 8-byte Folded Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	224(%rsp), %r10                 # 8-byte Reload
	addq	40(%rsp), %r10                  # 8-byte Folded Reload
	movq	32(%rsp), %r13                  # 8-byte Reload
	movq	152(%rsp), %r12                 # 8-byte Reload
	addq	%r13, %r12
	addq	%r13, 24(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 64(%rsp)                  # 8-byte Folded Spill
	movq	160(%rsp), %rsi                 # 8-byte Reload
	addq	%r13, %rsi
	movq	168(%rsp), %rbx                 # 8-byte Reload
	addq	%r13, %rbx
	addq	%r13, 72(%rsp)                  # 8-byte Folded Spill
	movq	176(%rsp), %rdi                 # 8-byte Reload
	addq	%r13, %rdi
	addq	%r13, 80(%rsp)                  # 8-byte Folded Spill
	movq	184(%rsp), %rcx                 # 8-byte Reload
	addq	%r13, %rcx
	addq	%r13, 88(%rsp)                  # 8-byte Folded Spill
	addq	%r13, -88(%rsp)                 # 8-byte Folded Spill
	addq	%r13, 96(%rsp)                  # 8-byte Folded Spill
	addq	%r13, 104(%rsp)                 # 8-byte Folded Spill
	addq	%r13, 112(%rsp)                 # 8-byte Folded Spill
	movq	232(%rsp), %r15                 # 8-byte Reload
	addq	%r13, %r15
	addq	%r13, 120(%rsp)                 # 8-byte Folded Spill
	addq	%r13, 128(%rsp)                 # 8-byte Folded Spill
	addq	%r13, 136(%rsp)                 # 8-byte Folded Spill
	addq	%r13, 144(%rsp)                 # 8-byte Folded Spill
	addq	%r13, -120(%rsp)                # 8-byte Folded Spill
	movq	200(%rsp), %rbp                 # 8-byte Reload
	addq	%r13, %rbp
	movq	-128(%rsp), %r14                # 8-byte Reload
	addq	%r13, %r14
	movq	-104(%rsp), %r8                 # 8-byte Reload
	addq	%r13, %r8
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	addq	%r13, %rdx
	movq	216(%rsp), %rax                 # 8-byte Reload
	addq	%r13, %rax
	movq	-112(%rsp), %r9                 # 8-byte Reload
	addq	%r13, %r9
	movq	208(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %r13
	addq	%r11, %r10
	movq	%r13, -80(%rsp)                 # 8-byte Spill
	movq	%r9, -128(%rsp)                 # 8-byte Spill
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	%r8, -64(%rsp)                  # 8-byte Spill
	movq	%r14, %r11
	movq	-120(%rsp), %r13                # 8-byte Reload
	movq	144(%rsp), %r8                  # 8-byte Reload
	movq	136(%rsp), %rax                 # 8-byte Reload
	movq	128(%rsp), %r9                  # 8-byte Reload
	movq	120(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	%r15, -104(%rsp)                # 8-byte Spill
	movq	112(%rsp), %r15                 # 8-byte Reload
	movq	104(%rsp), %r14                 # 8-byte Reload
	movq	96(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rcx                  # 8-byte Reload
	movq	%rdi, -32(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rdi                  # 8-byte Reload
	movq	%rbx, -24(%rsp)                 # 8-byte Spill
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rbx                 # 8-byte Reload
	movq	64(%rsp), %rsi                  # 8-byte Reload
	movq	24(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	%r12, (%rsp)                    # 8-byte Spill
	movq	%r10, 8(%rsp)                   # 8-byte Spill
	movq	%r9, %rdx
	jmp	.LBB0_3
.LBB0_1:
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	movq	56(%rsp), %r13                  # 8-byte Reload
	movq	48(%rsp), %r11                  # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	movq	-128(%rsp), %r9                 # 8-byte Reload
	movq	-80(%rsp), %r10                 # 8-byte Reload
	leaq	(%r10,%r10,2), %r10
	leaq	(%r9,%r9,4), %r9
	xorq	%r10, %r9
	leaq	(,%rbx,8), %r10
	subq	%rbx, %r10
	xorq	%r9, %r10
	movq	-64(%rsp), %r9                  # 8-byte Reload
	leaq	(%r9,%r9,4), %rbx
	leaq	(%r9,%rbx,2), %rbx
	movq	-56(%rsp), %r9                  # 8-byte Reload
	leaq	(%r9,%r9,8), %r9
	xorq	%r9, %rbx
	xorq	%r10, %rbx
	leaq	(%r11,%r11,2), %r9
	leaq	(%r11,%r9,4), %r9
	leaq	(,%rbp,4), %r10
	addq	%rbp, %r10
	leaq	(%r10,%r10,2), %r10
	xorq	%r9, %r10
	movq	%r13, %r9
	shlq	$4, %r9
	addq	%r13, %r9
	xorq	%r10, %r9
	xorq	%rbx, %r9
	leaq	(%r8,%r8,8), %r10
	leaq	(%r8,%r10,2), %r8
	leaq	(%rax,%rax,4), %r10
	leaq	(%rax,%r10,4), %r10
	xorq	%r8, %r10
	leaq	(%rdx,%rdx,2), %rax
	shlq	$3, %rax
	subq	%rdx, %rax
	xorq	%r10, %rax
	xorq	%r9, %rax
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%rdx,%rdx,4), %r8
	movq	-104(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%r8, %rdx
	leaq	(%r15,%r15,8), %r8
	leaq	(%r8,%r8,2), %r8
	addq	%r15, %r15
	addq	%r8, %r15
	xorq	%rdx, %r15
	movq	%r14, %rdx
	shlq	$5, %rdx
	subq	%r14, %rdx
	xorq	%r15, %rdx
	movq	-112(%rsp), %r8                 # 8-byte Reload
	movq	%r8, %r9
	shlq	$5, %r9
	addq	%r8, %r9
	xorq	%rdx, %r9
	xorq	%rax, %r9
	movq	-120(%rsp), %rax                # 8-byte Reload
	leaq	(%rax,%rax,8), %rdx
	leaq	(%rax,%rdx,4), %rax
	imulq	$35, -48(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$39, -40(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rcx,%rax,8), %rax
	xorq	%rdx, %rax
	imulq	$43, -32(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%r9, %rcx
	leaq	(%rdi,%rdi,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, -24(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	imulq	$49, -16(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$51, %rsi, %rdx
	xorq	%rax, %rdx
	imulq	$53, -8(%rsp), %rax             # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$55, (%rsp), %rdx               # 8-byte Folded Reload
	xorq	%rax, %rdx
	xorq	%rcx, %rdx
	imulq	$57, 8(%rsp), %rax              # 8-byte Folded Reload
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
