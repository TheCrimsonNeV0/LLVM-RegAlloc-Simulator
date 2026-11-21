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
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rax
	movq	(%rdx), %rcx
	addq	%rax, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	8(%rdx), %r11
	addq	%rax, %r11
	leaq	(%rsi,%rsi,2), %r13
	movq	16(%rdx), %rdi
	addq	%r13, %rdi
	movq	%rdi, 72(%rsp)                  # 8-byte Spill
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
	movq	%rsi, -112(%rsp)                # 8-byte Spill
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
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	96(%rdx), %rcx
	addq	%r8, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	104(%rdx), %r15
	addq	%r13, %r15
	movq	112(%rdx), %rcx
	addq	%r13, %rcx
	movq	120(%rdx), %rsi
	addq	%r8, %rsi
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	movq	128(%rdx), %rsi
	addq	%rax, %rsi
	movq	%rsi, -56(%rsp)                 # 8-byte Spill
	movq	136(%rdx), %rsi
	addq	%rax, %rsi
	movq	%rsi, -48(%rsp)                 # 8-byte Spill
	movq	144(%rdx), %rsi
	addq	%rdi, %rsi
	movq	%rsi, 80(%rsp)                  # 8-byte Spill
	movq	152(%rdx), %rbx
	addq	%rax, %rbx
	movq	160(%rdx), %rsi
	addq	%r8, %rsi
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	168(%rdx), %rsi
	addq	%r8, %rsi
	movq	%rsi, -40(%rsp)                 # 8-byte Spill
	addq	176(%rdx), %r8
	movq	184(%rdx), %rsi
	addq	%r13, %rsi
	movq	%rsi, -32(%rsp)                 # 8-byte Spill
	movq	192(%rdx), %rsi
	addq	%rdi, %rsi
	addq	200(%rdx), %rax
	addq	208(%rdx), %rdi
	addq	216(%rdx), %r13
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 8(%rsp)                     # 8-byte Folded Reload
	movq	%r13, -8(%rsp)                  # 8-byte Spill
	movq	%rdi, -16(%rsp)                 # 8-byte Spill
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	8(%rsp)                         # 8-byte Folded Spill
	movq	$-1, 56(%rsp)                   # 8-byte Folded Spill
	movq	$-2, 64(%rsp)                   # 8-byte Folded Spill
	movq	%r11, -104(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %r13                # 8-byte Reload
	movq	%r14, %rdi
	movq	-120(%rsp), %r11                # 8-byte Reload
	movq	-112(%rsp), %rax                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r11,%r11), %r14
	shrq	$3, %r11
	xorq	%r14, %r11
	movq	%r11, %rdx
	movq	-104(%rsp), %r11                # 8-byte Reload
	addq	%r11, %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	leaq	(,%r11,4), %rdx
	shrq	$4, %r11
	xorq	%rdx, %r11
	movq	72(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %r11
	movq	%r11, 200(%rsp)                 # 8-byte Spill
	leaq	(,%rdx,8), %r11
	shrq	$5, %rdx
	xorq	%r11, %rdx
	movq	-72(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rdx
	movq	%rdx, 192(%rsp)                 # 8-byte Spill
	movq	%r11, %rdx
	shlq	$4, %rdx
	shrq	$6, %r11
	xorq	%rdx, %r11
	movq	%r11, %rdx
	movq	-80(%rsp), %r11                 # 8-byte Reload
	addq	%r11, %rdx
	movq	%rdx, 184(%rsp)                 # 8-byte Spill
	movq	%r11, %rdx
	shlq	$5, %rdx
	shrq	$7, %r11
	xorq	%rdx, %r11
	movq	%r11, %rdx
	addq	%rax, %rdx
	movq	%rdx, 176(%rsp)                 # 8-byte Spill
	leaq	(%rax,%rax), %rdx
	shrq	$8, %rax
	xorq	%rdx, %rax
	addq	%rdi, %rax
	leaq	(,%rdi,4), %rdx
	shrq	$9, %rdi
	xorq	%rdx, %rdi
	addq	%r9, %rdi
	movq	%rdi, 168(%rsp)                 # 8-byte Spill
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
	movq	-88(%rsp), %rdx                 # 8-byte Reload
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
	movq	-64(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rcx
	leaq	(%rdx,%rdx), %rdi
	shrq	$4, %rdx
	xorq	%rdi, %rdx
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	leaq	(,%rdi,4), %rdx
	shrq	$5, %rdi
	xorq	%rdx, %rdi
	movq	-48(%rsp), %r14                 # 8-byte Reload
	addq	%r14, %rdi
	movq	%rdi, 144(%rsp)                 # 8-byte Spill
	leaq	(,%r14,8), %rdx
	shrq	$6, %r14
	xorq	%rdx, %r14
	movq	80(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %r14
	movq	%rdx, %rdi
	shlq	$4, %rdi
	shrq	$7, %rdx
	xorq	%rdi, %rdx
	addq	%rbx, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	%rbx, %rdx
	shlq	$5, %rdx
	shrq	$8, %rbx
	xorq	%rdx, %rbx
	addq	%r13, %rbx
	leaq	(,%r13,2), %rdx
	shrq	$9, %r13
	xorq	%rdx, %r13
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %r13
	leaq	(,%rdx,4), %rdi
	shrq	$3, %rdx
	xorq	%rdi, %rdx
	addq	%r8, %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	leaq	(,%r8,8), %rdx
	shrq	$4, %r8
	xorq	%rdx, %r8
	movq	-32(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %r8
	movq	%rdx, %rdi
	shlq	$4, %rdi
	shrq	$5, %rdx
	xorq	%rdi, %rdx
	addq	%rsi, %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	%rsi, %rdx
	shlq	$5, %rdx
	shrq	$6, %rsi
	xorq	%rdx, %rsi
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 32(%rsp)                  # 8-byte Spill
	leaq	(%rdx,%rdx), %rsi
	shrq	$7, %rdx
	xorq	%rsi, %rdx
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	leaq	(,%rsi,4), %rdx
	shrq	$8, %rsi
	xorq	%rdx, %rsi
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 16(%rsp)                  # 8-byte Spill
	leaq	(,%rdx,8), %rsi
	shrq	$9, %rdx
	xorq	%rsi, %rdx
	movq	-120(%rsp), %rsi                # 8-byte Reload
	movq	%rdx, (%rsp)                    # 8-byte Spill
	leaq	(%rsi,%rdx), %rdi
	movq	64(%rsp), %rdx                  # 8-byte Reload
	leaq	2(%rdx,%rdi), %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rdi                  # 8-byte Reload
	leaq	1(%rdi,%rsi), %r11
	movq	200(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rdi,%rsi), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	192(%rsp), %rsi                 # 8-byte Reload
	movq	%rdi, %rdx
	leaq	1(%rdi,%rsi), %rdi
	movq	%rdi, 72(%rsp)                  # 8-byte Spill
	movq	184(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rdx,%rsi), %rsi
	movq	%rsi, -72(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rdx,%rsi), %rsi
	movq	%rsi, -80(%rsp)                 # 8-byte Spill
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rax), %rax
	movq	168(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rdx,%rsi), %rdi
	movq	%r9, 128(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r9), %r9
	movq	%r12, 232(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r12), %r12
	movq	%rbp, 224(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbp), %rbp
	movq	%r10, 120(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r10), %r10
	movq	160(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rdx,%rsi), %rsi
	movq	%rsi, -88(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rdx,%rsi), %rsi
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	movq	%r15, 216(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r15), %r15
	movq	%rcx, 112(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rcx), %rcx
	movq	-128(%rsp), %rsi                # 8-byte Reload
	leaq	1(%rdx,%rsi), %rsi
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rdx,%rsi), %rsi
	movq	%rsi, -56(%rsp)                 # 8-byte Spill
	movq	%r14, 208(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r14), %r14
	movq	%r14, -48(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %r14                # 8-byte Reload
	leaq	1(%rdx,%r14), %r14
	movq	%r14, 80(%rsp)                  # 8-byte Spill
	movq	%rbx, 104(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbx), %rbx
	movq	%r13, 96(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r13), %r13
	movq	48(%rsp), %rsi                  # 8-byte Reload
	leaq	1(%rdx,%rsi), %r14
	movq	%r14, -40(%rsp)                 # 8-byte Spill
	movq	%r8, 88(%rsp)                   # 8-byte Spill
	leaq	1(%rdx,%r8), %r8
	movq	40(%rsp), %rsi                  # 8-byte Reload
	leaq	1(%rdx,%rsi), %r14
	movq	%r14, -32(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rsi                  # 8-byte Reload
	leaq	1(%rdx,%rsi), %rsi
	movq	24(%rsp), %r14                  # 8-byte Reload
	leaq	1(%rdx,%r14), %r14
	movq	%r14, -24(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %r14                  # 8-byte Reload
	leaq	1(%rdx,%r14), %r14
	movq	%r14, -16(%rsp)                 # 8-byte Spill
	movq	8(%rsp), %r14                   # 8-byte Reload
	addq	%rdx, %r14
	incq	%r14
	incq	%rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	addq	$2, 64(%rsp)                    # 8-byte Folded Spill
	cmpq	$-1, %r14
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	(%rsp), %rax                    # 8-byte Reload
	addq	64(%rsp), %rax                  # 8-byte Folded Reload
	movq	%rax, %r11
	movq	56(%rsp), %rax                  # 8-byte Reload
	addq	%rax, 16(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 24(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 32(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 88(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 96(%rsp)                  # 8-byte Folded Spill
	addq	%rax, 104(%rsp)                 # 8-byte Folded Spill
	addq	%rax, -112(%rsp)                # 8-byte Folded Spill
	movq	208(%rsp), %rdi                 # 8-byte Reload
	addq	%rax, %rdi
	movq	144(%rsp), %rbx                 # 8-byte Reload
	addq	%rax, %rbx
	addq	%rax, -128(%rsp)                # 8-byte Folded Spill
	addq	%rax, 112(%rsp)                 # 8-byte Folded Spill
	movq	216(%rsp), %r15                 # 8-byte Reload
	addq	%rax, %r15
	movq	152(%rsp), %rsi                 # 8-byte Reload
	addq	%rax, %rsi
	movq	160(%rsp), %r13                 # 8-byte Reload
	addq	%rax, %r13
	addq	%rax, 120(%rsp)                 # 8-byte Folded Spill
	movq	224(%rsp), %rbp                 # 8-byte Reload
	addq	%rax, %rbp
	movq	232(%rsp), %r12                 # 8-byte Reload
	addq	%rax, %r12
	addq	%rax, 128(%rsp)                 # 8-byte Folded Spill
	movq	168(%rsp), %r14                 # 8-byte Reload
	addq	%rax, %r14
	addq	%rax, 136(%rsp)                 # 8-byte Folded Spill
	movq	176(%rsp), %r8                  # 8-byte Reload
	addq	%rax, %r8
	movq	184(%rsp), %r9                  # 8-byte Reload
	addq	%rax, %r9
	movq	192(%rsp), %rdx                 # 8-byte Reload
	addq	%rax, %rdx
	movq	200(%rsp), %rcx                 # 8-byte Reload
	addq	%rax, %rcx
	movq	-120(%rsp), %r10                # 8-byte Reload
	addq	%r10, %rax
	addq	%r10, %r11
	movq	%r11, (%rsp)                    # 8-byte Spill
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	%rdx, %rax
	movq	%r9, -72(%rsp)                  # 8-byte Spill
	movq	%r8, -80(%rsp)                  # 8-byte Spill
	movq	136(%rsp), %r11                 # 8-byte Reload
	movq	128(%rsp), %r9                  # 8-byte Reload
	movq	120(%rsp), %r10                 # 8-byte Reload
	movq	%r13, -88(%rsp)                 # 8-byte Spill
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rcx                 # 8-byte Reload
	movq	-128(%rsp), %rdx                # 8-byte Reload
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	%rbx, -56(%rsp)                 # 8-byte Spill
	movq	%rdi, -48(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rdi                # 8-byte Reload
	movq	104(%rsp), %rbx                 # 8-byte Reload
	movq	96(%rsp), %rsi                  # 8-byte Reload
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	48(%rsp), %rsi                  # 8-byte Reload
	movq	%rsi, -40(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %r8                   # 8-byte Reload
	movq	40(%rsp), %rsi                  # 8-byte Reload
	movq	%rsi, -32(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rsi                  # 8-byte Reload
	movq	24(%rsp), %r13                  # 8-byte Reload
	movq	%r13, -24(%rsp)                 # 8-byte Spill
	movq	16(%rsp), %r13                  # 8-byte Reload
	movq	%r13, -16(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rdx                    # 8-byte Reload
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	-104(%rsp), %rdx                # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	80(%rsp), %rdi                  # 8-byte Reload
	movq	%r11, %rdx
	movq	-112(%rsp), %r11                # 8-byte Reload
	movq	72(%rsp), %rax                  # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	movq	-120(%rsp), %r13                # 8-byte Reload
	leaq	(%r13,%r13,2), %r13
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%r13, %rdx
	leaq	(,%rax,8), %r13
	subq	%rax, %r13
	xorq	%rdx, %r13
	movq	-80(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,4), %rdx
	leaq	(%rax,%rdx,2), %rdx
	movq	-72(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	xorq	%rax, %rdx
	xorq	%r13, %rdx
	leaq	(%r11,%r11,2), %rax
	leaq	(%r11,%rax,4), %rax
	leaq	(%r14,%r14,4), %r11
	leaq	(%r11,%r11,2), %r11
	xorq	%rax, %r11
	movq	%r9, %r14
	shlq	$4, %r14
	addq	%r9, %r14
	xorq	%r11, %r14
	xorq	%rdx, %r14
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
	xorq	%r14, %rax
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%rdx,%rdx,4), %r9
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%r9, %rdx
	leaq	(%r15,%r15,8), %r9
	leaq	(%r9,%r9,2), %r9
	addq	%r15, %r15
	addq	%r9, %r15
	xorq	%rdx, %r15
	movq	%rcx, %rdx
	shlq	$5, %rdx
	subq	%rcx, %rdx
	xorq	%r15, %rdx
	movq	-64(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, %r9
	shlq	$5, %r9
	addq	%rcx, %r9
	xorq	%rdx, %r9
	xorq	%rax, %r9
	movq	-48(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rax,%rcx,4), %rax
	imulq	$35, -56(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$39, %rdi, %rcx
	xorq	%rax, %rcx
	leaq	(%rbx,%rbx,4), %rax
	leaq	(%rbx,%rax,8), %rax
	xorq	%rcx, %rax
	imulq	$43, -128(%rsp), %rcx           # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%r9, %rcx
	movq	-40(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, %r8, %rdx
	xorq	%rax, %rdx
	imulq	$49, -32(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$51, %rsi, %rdx
	xorq	%rax, %rdx
	imulq	$53, -24(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$55, -16(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	xorq	%rcx, %rdx
	imulq	$57, -8(%rsp), %rax             # 8-byte Folded Reload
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
