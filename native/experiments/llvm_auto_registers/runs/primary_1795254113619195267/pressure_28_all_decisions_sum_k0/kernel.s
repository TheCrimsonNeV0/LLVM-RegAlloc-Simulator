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
	movq	%rdi, %r9
	leaq	(%rsi,%rsi,8), %rcx
	movq	(%rdx), %rax
	addq	%rcx, %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	8(%rdx), %rax
	addq	%rcx, %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %r8
	movq	16(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	%rsi, %rdi
	shlq	$4, %rdi
	addq	%rsi, %rdi
	movq	24(%rdx), %rax
	addq	%rdi, %rax
	movq	32(%rdx), %r10
	addq	%r8, %r10
	movq	%r10, -88(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,4), %r10
	movq	%rcx, %rsi
	movq	40(%rdx), %rcx
	addq	%r10, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	48(%rdx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, -40(%rsp)                 # 8-byte Spill
	movq	56(%rdx), %rcx
	addq	%r8, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	64(%rdx), %rcx
	addq	%rsi, %rcx
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	72(%rdx), %rcx
	addq	%r8, %rcx
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	movq	80(%rdx), %rcx
	addq	%rdi, %rcx
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	movq	88(%rdx), %rcx
	addq	%r10, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	96(%rdx), %rcx
	addq	%r10, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	movq	104(%rdx), %rcx
	addq	%r8, %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	movq	112(%rdx), %rcx
	addq	%r8, %rcx
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	movq	120(%rdx), %rbp
	addq	%r10, %rbp
	movq	128(%rdx), %r13
	addq	%rsi, %r13
	movq	136(%rdx), %r12
	addq	%rsi, %r12
	movq	144(%rdx), %r15
	addq	%rdi, %r15
	movq	152(%rdx), %r14
	addq	%rsi, %r14
	movq	160(%rdx), %rcx
	addq	%r10, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	movq	168(%rdx), %rcx
	addq	%r10, %rcx
	addq	176(%rdx), %r10
	movq	184(%rdx), %r11
	addq	%r8, %r11
	movq	%r11, %rbx
	movq	192(%rdx), %r11
	addq	%rdi, %r11
	addq	200(%rdx), %rsi
	movq	%rsi, 8(%rsp)                   # 8-byte Spill
	addq	208(%rdx), %rdi
	addq	216(%rdx), %r8
	lock		orl	$0, -64(%rsp)
	movq	%r9, 112(%rsp)                  # 8-byte Spill
	testq	%r9, %r9
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	movq	%rbx, 16(%rsp)                  # 8-byte Spill
	movq	%r14, (%rsp)                    # 8-byte Spill
	movq	%r12, -8(%rsp)                  # 8-byte Spill
	movq	%r13, -16(%rsp)                 # 8-byte Spill
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	112(%rsp)                       # 8-byte Folded Spill
	movq	$-1, 88(%rsp)                   # 8-byte Folded Spill
	movq	$-2, -48(%rsp)                  # 8-byte Folded Spill
	movq	%r8, 152(%rsp)                  # 8-byte Spill
	movq	%r10, 136(%rsp)                 # 8-byte Spill
	movq	%r11, 144(%rsp)                 # 8-byte Spill
	movq	%rcx, 128(%rsp)                 # 8-byte Spill
	movq	%r15, %rsi
	movq	%rbp, 120(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %r10                # 8-byte Reload
	movq	-56(%rsp), %rdi                 # 8-byte Reload
	movq	-64(%rsp), %rbx                 # 8-byte Reload
	movq	-72(%rsp), %r14                 # 8-byte Reload
	movq	-128(%rsp), %r15                # 8-byte Reload
	movq	-40(%rsp), %r12                 # 8-byte Reload
	movq	-80(%rsp), %r13                 # 8-byte Reload
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	movq	%rax, %rbp
	movq	-96(%rsp), %r8                  # 8-byte Reload
	movq	-104(%rsp), %r9                 # 8-byte Reload
	movq	-112(%rsp), %r11                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r9,%r9), %rcx
	shrq	$3, %r9
	xorq	%rcx, %r9
	addq	%r11, %r9
	leaq	(,%r11,4), %rax
	shrq	$4, %r11
	xorq	%rax, %r11
	addq	%r8, %r11
	leaq	(,%r8,8), %rax
	shrq	$5, %r8
	xorq	%rax, %r8
	addq	%rbp, %r8
	movq	%rbp, %rax
	shlq	$4, %rax
	shrq	$6, %rbp
	xorq	%rax, %rbp
	addq	%rdx, %rbp
	movq	%rdx, %rax
	shlq	$5, %rax
	shrq	$7, %rdx
	xorq	%rax, %rdx
	addq	%r13, %rdx
	leaq	(,%r13,2), %rax
	shrq	$8, %r13
	xorq	%rax, %r13
	addq	%r12, %r13
	leaq	(,%r12,4), %rax
	shrq	$9, %r12
	xorq	%rax, %r12
	addq	%r15, %r12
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
	addq	%rdi, %rbx
	leaq	(%rdi,%rdi), %rax
	shrq	$6, %rdi
	xorq	%rax, %rdi
	addq	%r10, %rdi
	leaq	(,%r10,4), %rax
	shrq	$7, %r10
	xorq	%rax, %r10
	movq	32(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %r10
	leaq	(,%rcx,8), %rax
	shrq	$8, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	96(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	%rcx, %rax
	shlq	$4, %rax
	shrq	$9, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	104(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	%rcx, %rax
	shlq	$5, %rax
	shrq	$3, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	120(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	leaq	(%rcx,%rcx), %rax
	shrq	$4, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	leaq	(,%rcx,4), %rax
	shrq	$5, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	-8(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	leaq	(,%rcx,8), %rax
	shrq	$6, %rcx
	xorq	%rax, %rcx
	addq	%rsi, %rcx
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	%rsi, %rax
	shlq	$4, %rax
	shrq	$7, %rsi
	xorq	%rax, %rsi
	movq	(%rsp), %rcx                    # 8-byte Reload
	addq	%rcx, %rsi
	movq	%rsi, -88(%rsp)                 # 8-byte Spill
	movq	%rcx, %rax
	shlq	$5, %rax
	shrq	$8, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	40(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	leaq	(%rcx,%rcx), %rax
	shrq	$9, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	128(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	leaq	(,%rcx,4), %rax
	shrq	$3, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	136(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	leaq	(,%rcx,8), %rax
	shrq	$4, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	16(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	movq	%rcx, %rax
	shlq	$4, %rax
	shrq	$5, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	144(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	movq	%rcx, %rax
	shlq	$5, %rax
	shrq	$6, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	8(%rsp), %rcx                   # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rcx), %rax
	shrq	$7, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	24(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	leaq	(,%rcx,4), %rax
	shrq	$8, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rax
	movq	152(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	leaq	(,%rcx,8), %rax
	shrq	$9, %rcx
	xorq	%rax, %rcx
	movq	%rcx, -32(%rsp)                 # 8-byte Spill
	leaq	(%r9,%rcx), %rax
	movq	-48(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	addq	$2, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	movq	%r9, -40(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	leaq	1(%rax,%r9), %r9
	movq	%r11, 240(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r11), %r11
	movq	%r8, 232(%rsp)                  # 8-byte Spill
	leaq	1(%rax,%r8), %r8
	movq	%rbp, 224(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%rbp), %rbp
	movq	%rdx, 216(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%rdx), %rdx
	movq	%r13, 208(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r13), %r13
	movq	%r12, 200(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r12), %r12
	movq	%r15, 192(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r15), %r15
	movq	%r14, 184(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r14), %r14
	movq	%rbx, 176(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%rbx), %rbx
	movq	%rdi, 168(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%rdi), %rdi
	movq	%r10, 160(%rsp)                 # 8-byte Spill
	leaq	1(%rax,%r10), %r10
	movq	-120(%rsp), %rsi                # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 32(%rsp)                  # 8-byte Spill
	movq	-128(%rsp), %rsi                # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 96(%rsp)                  # 8-byte Spill
	movq	-56(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 104(%rsp)                 # 8-byte Spill
	movq	-64(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 120(%rsp)                 # 8-byte Spill
	movq	-72(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, -8(%rsp)                  # 8-byte Spill
	movq	-88(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, -24(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, (%rsp)                    # 8-byte Spill
	movq	-104(%rsp), %rsi                # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	movq	-112(%rsp), %rsi                # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 128(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rsi                  # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 136(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rsi                  # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 16(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rsi                  # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 144(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rsi                  # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 8(%rsp)                   # 8-byte Spill
	movq	48(%rsp), %rsi                  # 8-byte Reload
	leaq	1(%rax,%rsi), %rsi
	movq	%rsi, 24(%rsp)                  # 8-byte Spill
	movq	112(%rsp), %rsi                 # 8-byte Reload
	addq	%rax, %rsi
	incq	%rsi
	incq	%rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	addq	$2, %rcx
	movq	%rcx, -48(%rsp)                 # 8-byte Spill
	cmpq	$-1, %rsi
	movq	-24(%rsp), %rsi                 # 8-byte Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-32(%rsp), %rax                 # 8-byte Reload
	addq	-48(%rsp), %rax                 # 8-byte Folded Reload
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 56(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 64(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 72(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 80(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, -112(%rsp)                # 8-byte Folded Spill
	addq	%rdx, -104(%rsp)                # 8-byte Folded Spill
	addq	%rdx, -96(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, -88(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, -80(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, -72(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, -64(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, -56(%rsp)                 # 8-byte Folded Spill
	movq	-128(%rsp), %rbx                # 8-byte Reload
	addq	%rdx, %rbx
	movq	-120(%rsp), %rbp                # 8-byte Reload
	addq	%rdx, %rbp
	movq	160(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	movq	168(%rsp), %r13                 # 8-byte Reload
	addq	%rdx, %r13
	movq	176(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	movq	184(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	movq	192(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	movq	200(%rsp), %r10                 # 8-byte Reload
	addq	%rdx, %r10
	movq	208(%rsp), %r9                  # 8-byte Reload
	addq	%rdx, %r9
	movq	216(%rsp), %r8                  # 8-byte Reload
	addq	%rdx, %r8
	movq	224(%rsp), %rdi                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	232(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	240(%rsp), %rcx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	-40(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rdx
	addq	%rax, -32(%rsp)                 # 8-byte Folded Spill
	movq	%rdx, %rax
	movq	%rsi, %rdx
	movq	%rdi, -48(%rsp)                 # 8-byte Spill
	movq	%r8, %rdi
	movq	%r9, %rsi
	movq	%r10, -40(%rsp)                 # 8-byte Spill
	movq	%r11, -128(%rsp)                # 8-byte Spill
	movq	%r15, -120(%rsp)                # 8-byte Spill
	movq	%rbp, 32(%rsp)                  # 8-byte Spill
	movq	%rbx, %r15
	movq	-56(%rsp), %rbp                 # 8-byte Reload
	movq	-64(%rsp), %rbx                 # 8-byte Reload
	movq	-72(%rsp), %r8                  # 8-byte Reload
	movq	%r8, -16(%rsp)                  # 8-byte Spill
	movq	-80(%rsp), %r8                  # 8-byte Reload
	movq	%r8, -8(%rsp)                   # 8-byte Spill
	movq	-88(%rsp), %r8                  # 8-byte Reload
	movq	%r8, -24(%rsp)                  # 8-byte Spill
	movq	-96(%rsp), %r8                  # 8-byte Reload
	movq	%r8, (%rsp)                     # 8-byte Spill
	movq	-104(%rsp), %r8                 # 8-byte Reload
	movq	%r8, 40(%rsp)                   # 8-byte Spill
	movq	-112(%rsp), %r8                 # 8-byte Reload
	movq	80(%rsp), %r10                  # 8-byte Reload
	movq	72(%rsp), %r9                   # 8-byte Reload
	movq	%r9, 16(%rsp)                   # 8-byte Spill
	movq	64(%rsp), %r9                   # 8-byte Reload
	movq	56(%rsp), %r11                  # 8-byte Reload
	movq	%r11, 8(%rsp)                   # 8-byte Spill
	movq	48(%rsp), %r11                  # 8-byte Reload
	movq	%r11, 24(%rsp)                  # 8-byte Spill
	movq	%r9, %r11
	movq	%r8, %r9
	movq	-32(%rsp), %r8                  # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	%rcx, %r9
	movq	%r15, -24(%rsp)                 # 8-byte Spill
	movq	%rbp, %rbx
	movq	104(%rsp), %rbp                 # 8-byte Reload
	movq	96(%rsp), %r15                  # 8-byte Reload
	movq	-56(%rsp), %r13                 # 8-byte Reload
	movq	-64(%rsp), %r14                 # 8-byte Reload
	movq	-72(%rsp), %r12                 # 8-byte Reload
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rdx                 # 8-byte Reload
	movq	-104(%rsp), %rax                # 8-byte Reload
	movq	-112(%rsp), %rcx                # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%rax,%rax,2), %rax
	leaq	(%rcx,%rcx,4), %rcx
	xorq	%rax, %rcx
	leaq	(,%rdx,8), %rax
	subq	%rdx, %rax
	xorq	%rcx, %rax
	leaq	(%rdi,%rdi,4), %rcx
	leaq	(%rdi,%rcx,2), %rcx
	movq	-48(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rdx
	xorq	%rdx, %rcx
	xorq	%rax, %rcx
	leaq	(%rsi,%rsi,2), %rax
	leaq	(%rsi,%rax,4), %rax
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rax, %rdx
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	%rax, %rdi
	shlq	$4, %rdi
	addq	%rax, %rdi
	xorq	%rdx, %rdi
	xorq	%rcx, %rdi
	leaq	(%r12,%r12,8), %rax
	leaq	(%r12,%rax,2), %rax
	leaq	(%r14,%r14,4), %rcx
	leaq	(%r14,%rcx,4), %rcx
	xorq	%rax, %rcx
	leaq	(,%r13,2), %rax
	addq	%r13, %rax
	shlq	$3, %rax
	subq	%r13, %rax
	xorq	%rcx, %rax
	xorq	%rdi, %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	leaq	(%r15,%r15,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%r15, %r15
	addq	%rcx, %r15
	xorq	%rdx, %r15
	movq	%rbp, %rcx
	shlq	$5, %rcx
	subq	%rbp, %rcx
	xorq	%r15, %rcx
	movq	%rbx, %rdx
	shlq	$5, %rdx
	addq	%rbx, %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	movq	-8(%rsp), %rbx                  # 8-byte Reload
	leaq	(%rbx,%rbx,8), %rax
	leaq	(%rbx,%rax,4), %rax
	imulq	$35, -16(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$39, -24(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	movq	(%rsp), %rsi                    # 8-byte Reload
	leaq	(%rsi,%rsi,4), %rax
	leaq	(%rsi,%rax,8), %rax
	xorq	%rcx, %rax
	imulq	$43, 40(%rsp), %rcx             # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%rdx, %rcx
	leaq	(%r9,%r9,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, %r10, %rdx
	xorq	%rax, %rdx
	imulq	$49, 16(%rsp), %rax             # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$51, %r11, %rdx
	xorq	%rax, %rdx
	imulq	$53, 8(%rsp), %rax              # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$55, 24(%rsp), %rdx             # 8-byte Folded Reload
	xorq	%rax, %rdx
	xorq	%rcx, %rdx
	imulq	$57, %r8, %rax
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
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
