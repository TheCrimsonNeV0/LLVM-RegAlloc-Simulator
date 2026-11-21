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
	leaq	(%rsi,%rsi,8), %r10
	movq	(%rdx), %rax
	addq	%r10, %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	8(%rdx), %rax
	addq	%r10, %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %r9
	movq	16(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	%rsi, %rdi
	shlq	$4, %rdi
	addq	%rsi, %rdi
	movq	24(%rdx), %rax
	addq	%rdi, %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	32(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,4), %r8
	movq	40(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	48(%rdx), %rbp
	addq	%r10, %rbp
	movq	56(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	64(%rdx), %rax
	addq	%r10, %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	72(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	80(%rdx), %rax
	addq	%rdi, %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	88(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	96(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	104(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	112(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	120(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	128(%rdx), %r12
	addq	%r10, %r12
	movq	136(%rdx), %rax
	addq	%r10, %rax
	movq	144(%rdx), %r13
	addq	%rdi, %r13
	movq	152(%rdx), %rcx
	addq	%r10, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	160(%rdx), %r15
	addq	%r8, %r15
	movq	168(%rdx), %r14
	addq	%r8, %r14
	addq	176(%rdx), %r8
	movq	184(%rdx), %rbx
	addq	%r9, %rbx
	movq	192(%rdx), %r11
	addq	%rdi, %r11
	addq	200(%rdx), %r10
	addq	208(%rdx), %rdi
	addq	216(%rdx), %r9
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 8(%rsp)                     # 8-byte Folded Reload
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	8(%rsp)                         # 8-byte Folded Spill
	movq	$-1, %rcx
	movq	$-2, 32(%rsp)                   # 8-byte Folded Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	-112(%rsp), %rdx                # 8-byte Reload
	leaq	(%rdx,%rdx), %rsi
	shrq	$3, %rdx
	xorq	%rsi, %rdx
	movq	%rdx, %rsi
	movq	-104(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 232(%rsp)                 # 8-byte Spill
	leaq	(,%rdx,4), %rsi
	shrq	$4, %rdx
	xorq	%rsi, %rdx
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 224(%rsp)                 # 8-byte Spill
	leaq	(,%rsi,8), %rdx
	shrq	$5, %rsi
	xorq	%rdx, %rsi
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 216(%rsp)                 # 8-byte Spill
	movq	%rdx, %rsi
	shlq	$4, %rsi
	shrq	$6, %rdx
	xorq	%rsi, %rdx
	movq	-88(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 168(%rsp)                 # 8-byte Spill
	movq	%rsi, %rdx
	shlq	$5, %rdx
	shrq	$7, %rsi
	xorq	%rdx, %rsi
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 24(%rsp)                  # 8-byte Spill
	leaq	(%rdx,%rdx), %rsi
	shrq	$8, %rdx
	xorq	%rsi, %rdx
	addq	%rbp, %rdx
	movq	%rdx, 208(%rsp)                 # 8-byte Spill
	leaq	(,%rbp,4), %rdx
	shrq	$9, %rbp
	xorq	%rdx, %rbp
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rbp
	leaq	(,%rdx,8), %rsi
	shrq	$3, %rdx
	xorq	%rsi, %rdx
	movq	-64(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	%rsi, %rdx
	shlq	$4, %rdx
	shrq	$4, %rsi
	xorq	%rdx, %rsi
	movq	-56(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 200(%rsp)                 # 8-byte Spill
	movq	%rdx, %rsi
	shlq	$5, %rsi
	shrq	$5, %rdx
	xorq	%rsi, %rdx
	movq	-48(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 192(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi), %rdx
	shrq	$6, %rsi
	xorq	%rdx, %rsi
	movq	-40(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 184(%rsp)                 # 8-byte Spill
	leaq	(,%rdx,4), %rsi
	shrq	$7, %rdx
	xorq	%rsi, %rdx
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 176(%rsp)                 # 8-byte Spill
	leaq	(,%rsi,8), %rdx
	shrq	$8, %rsi
	xorq	%rdx, %rsi
	movq	-24(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 160(%rsp)                 # 8-byte Spill
	movq	%rdx, %rsi
	shlq	$4, %rsi
	shrq	$9, %rdx
	xorq	%rsi, %rdx
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 152(%rsp)                 # 8-byte Spill
	movq	%rsi, %rdx
	shlq	$5, %rdx
	shrq	$3, %rsi
	xorq	%rdx, %rsi
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 144(%rsp)                 # 8-byte Spill
	leaq	(%rdx,%rdx), %rsi
	shrq	$4, %rdx
	xorq	%rsi, %rdx
	addq	%r12, %rdx
	movq	%rdx, 136(%rsp)                 # 8-byte Spill
	leaq	(,%r12,4), %rdx
	shrq	$5, %r12
	xorq	%rdx, %r12
	addq	%rax, %r12
	leaq	(,%rax,8), %rdx
	shrq	$6, %rax
	xorq	%rdx, %rax
	addq	%r13, %rax
	movq	%r13, %rdx
	shlq	$4, %rdx
	shrq	$7, %r13
	xorq	%rdx, %r13
	movq	(%rsp), %rdx                    # 8-byte Reload
	addq	%rdx, %r13
	movq	%rdx, %rsi
	shlq	$5, %rsi
	shrq	$8, %rdx
	xorq	%rsi, %rdx
	addq	%r15, %rdx
	movq	%rdx, 128(%rsp)                 # 8-byte Spill
	leaq	(%r15,%r15), %rdx
	shrq	$9, %r15
	xorq	%rdx, %r15
	addq	%r14, %r15
	leaq	(,%r14,4), %rdx
	shrq	$3, %r14
	xorq	%rdx, %r14
	addq	%r8, %r14
	leaq	(,%r8,8), %rdx
	shrq	$4, %r8
	xorq	%rdx, %r8
	addq	%rbx, %r8
	movq	%rbx, %rdx
	shlq	$4, %rdx
	shrq	$5, %rbx
	xorq	%rdx, %rbx
	addq	%r11, %rbx
	movq	%r11, %rdx
	shlq	$5, %rdx
	shrq	$6, %r11
	xorq	%rdx, %r11
	addq	%r10, %r11
	leaq	(%r10,%r10), %rdx
	shrq	$7, %r10
	xorq	%rdx, %r10
	addq	%rdi, %r10
	leaq	(,%rdi,4), %rdx
	shrq	$8, %rdi
	xorq	%rdx, %rdi
	addq	%r9, %rdi
	leaq	(,%r9,8), %rdx
	shrq	$9, %r9
	xorq	%rdx, %r9
	movq	232(%rsp), %rdx                 # 8-byte Reload
	movq	%r9, -128(%rsp)                 # 8-byte Spill
	addq	%rdx, %r9
	movq	32(%rsp), %rsi                  # 8-byte Reload
	leaq	2(%rsi,%r9), %r9
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	224(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	216(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -96(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	24(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	208(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -80(%rsp)                 # 8-byte Spill
	movq	%rbp, 120(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rbp), %rbp
	movq	16(%rsp), %rdx                  # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	200(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	192(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -56(%rsp)                 # 8-byte Spill
	movq	184(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	152(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	144(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	136(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	%r12, 112(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%r12), %r12
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	leaq	1(%rcx,%rax), %rax
	movq	%r13, 96(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r13), %r13
	movq	128(%rsp), %rdx                 # 8-byte Reload
	leaq	1(%rcx,%rdx), %rdx
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	%r15, 88(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r15), %r15
	movq	%r14, 80(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r14), %r14
	movq	%r8, 72(%rsp)                   # 8-byte Spill
	leaq	1(%rcx,%r8), %r8
	movq	%rbx, 64(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%rbx), %rbx
	movq	%r11, 56(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r11), %r11
	movq	%r10, 48(%rsp)                  # 8-byte Spill
	leaq	1(%rcx,%r10), %r10
	movq	%rdi, 40(%rsp)                  # 8-byte Spill
	addq	%rcx, %rdi
	incq	%rdi
	movq	8(%rsp), %rdx                   # 8-byte Reload
	addq	%rcx, %rdx
	incq	%rdx
	incq	%rcx
	addq	$2, %rsi
	movq	%rsi, 32(%rsp)                  # 8-byte Spill
	cmpq	$-1, %rdx
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	32(%rsp), %rax                  # 8-byte Folded Reload
	movq	%rax, -128(%rsp)                # 8-byte Spill
	addq	%rcx, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rcx, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rcx, 56(%rsp)                  # 8-byte Folded Spill
	addq	%rcx, 64(%rsp)                  # 8-byte Folded Spill
	addq	%rcx, 72(%rsp)                  # 8-byte Folded Spill
	addq	%rcx, 80(%rsp)                  # 8-byte Folded Spill
	addq	%rcx, 88(%rsp)                  # 8-byte Folded Spill
	movq	128(%rsp), %r10                 # 8-byte Reload
	addq	%rcx, %r10
	addq	%rcx, 96(%rsp)                  # 8-byte Folded Spill
	addq	%rcx, 104(%rsp)                 # 8-byte Folded Spill
	addq	%rcx, 112(%rsp)                 # 8-byte Folded Spill
	movq	136(%rsp), %rax                 # 8-byte Reload
	addq	%rcx, %rax
	movq	144(%rsp), %r8                  # 8-byte Reload
	addq	%rcx, %r8
	movq	152(%rsp), %r9                  # 8-byte Reload
	addq	%rcx, %r9
	movq	160(%rsp), %r11                 # 8-byte Reload
	addq	%rcx, %r11
	movq	176(%rsp), %r14                 # 8-byte Reload
	addq	%rcx, %r14
	movq	184(%rsp), %r15                 # 8-byte Reload
	addq	%rcx, %r15
	movq	192(%rsp), %r12                 # 8-byte Reload
	addq	%rcx, %r12
	movq	200(%rsp), %r13                 # 8-byte Reload
	addq	%rcx, %r13
	addq	%rcx, 16(%rsp)                  # 8-byte Folded Spill
	addq	%rcx, 120(%rsp)                 # 8-byte Folded Spill
	movq	208(%rsp), %rbp                 # 8-byte Reload
	addq	%rcx, %rbp
	addq	%rcx, 24(%rsp)                  # 8-byte Folded Spill
	movq	168(%rsp), %rsi                 # 8-byte Reload
	addq	%rcx, %rsi
	movq	216(%rsp), %rdi                 # 8-byte Reload
	addq	%rcx, %rdi
	movq	224(%rsp), %rdx                 # 8-byte Reload
	addq	%rcx, %rdx
	movq	232(%rsp), %rbx                 # 8-byte Reload
	addq	%rbx, %rcx
	addq	%rbx, -128(%rsp)                # 8-byte Folded Spill
	movq	%rcx, -112(%rsp)                # 8-byte Spill
	movq	%rdx, -104(%rsp)                # 8-byte Spill
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	%rsi, -120(%rsp)                # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	%rbp, -80(%rsp)                 # 8-byte Spill
	movq	120(%rsp), %rbp                 # 8-byte Reload
	movq	16(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, -72(%rsp)                 # 8-byte Spill
	movq	%r13, -64(%rsp)                 # 8-byte Spill
	movq	%r12, -56(%rsp)                 # 8-byte Spill
	movq	%r15, -48(%rsp)                 # 8-byte Spill
	movq	%r14, -40(%rsp)                 # 8-byte Spill
	movq	%r11, -32(%rsp)                 # 8-byte Spill
	movq	%r9, -24(%rsp)                  # 8-byte Spill
	movq	%r8, -16(%rsp)                  # 8-byte Spill
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	112(%rsp), %r12                 # 8-byte Reload
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	96(%rsp), %r13                  # 8-byte Reload
	movq	%r10, (%rsp)                    # 8-byte Spill
	movq	88(%rsp), %r15                  # 8-byte Reload
	movq	80(%rsp), %r14                  # 8-byte Reload
	movq	72(%rsp), %r8                   # 8-byte Reload
	movq	64(%rsp), %rbx                  # 8-byte Reload
	movq	56(%rsp), %r11                  # 8-byte Reload
	movq	48(%rsp), %r10                  # 8-byte Reload
	movq	40(%rsp), %rdi                  # 8-byte Reload
	movq	-128(%rsp), %r9                 # 8-byte Reload
.LBB0_4:                                # %for.cond.cleanup
	movq	-112(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,2), %rdx
	movq	-104(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rcx
	xorq	%rdx, %rcx
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	leaq	(,%rsi,8), %rdx
	subq	%rsi, %rdx
	xorq	%rcx, %rdx
	movq	-88(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rsi,4), %rcx
	leaq	(%rsi,%rcx,2), %rsi
	movq	-120(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rcx
	xorq	%rcx, %rsi
	xorq	%rdx, %rsi
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rcx
	leaq	(%rdx,%rcx,4), %rdx
	leaq	(,%rbp,4), %rcx
	addq	%rbp, %rcx
	leaq	(%rcx,%rcx,2), %rbp
	xorq	%rdx, %rbp
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rcx
	shlq	$4, %rcx
	addq	%rdx, %rcx
	xorq	%rbp, %rcx
	xorq	%rsi, %rcx
	movq	-64(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rsi,8), %rdx
	leaq	(%rsi,%rdx,2), %rbp
	movq	-56(%rsp), %rsi                 # 8-byte Reload
	leaq	(%rsi,%rsi,4), %rdx
	leaq	(%rsi,%rdx,4), %rsi
	xorq	%rbp, %rsi
	movq	-48(%rsp), %rbp                 # 8-byte Reload
	leaq	(,%rbp,2), %rdx
	addq	%rbp, %rdx
	shlq	$3, %rdx
	subq	%rbp, %rdx
	xorq	%rsi, %rdx
	xorq	%rcx, %rdx
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rcx,%rcx,4), %rbp
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rcx
	leaq	(%rcx,%rcx,2), %rsi
	xorq	%rbp, %rsi
	movq	-24(%rsp), %rbp                 # 8-byte Reload
	leaq	(,%rbp,8), %rcx
	addq	%rbp, %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%rbp, %rbp
	addq	%rcx, %rbp
	xorq	%rsi, %rbp
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	movq	%rsi, %rcx
	shlq	$5, %rcx
	subq	%rsi, %rcx
	xorq	%rbp, %rcx
	movq	-8(%rsp), %rbp                  # 8-byte Reload
	movq	%rbp, %rsi
	shlq	$5, %rsi
	addq	%rbp, %rsi
	xorq	%rcx, %rsi
	xorq	%rdx, %rsi
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rax,%rcx,4), %rcx
	imulq	$35, %r12, %rax
	xorq	%rax, %rcx
	imulq	$39, %r13, %rdx
	xorq	%rcx, %rdx
	movq	(%rsp), %rcx                    # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	leaq	(%rcx,%rax,8), %rax
	xorq	%rdx, %rax
	imulq	$43, %r15, %r15
	xorq	%rax, %r15
	xorq	%rsi, %r15
	leaq	(%r14,%r14,8), %rax
	leaq	(%rax,%rax,4), %rcx
	imulq	$47, %r8, %rax
	xorq	%rcx, %rax
	imulq	$49, %rbx, %rcx
	xorq	%rax, %rcx
	imulq	$51, %r11, %rax
	xorq	%rcx, %rax
	imulq	$53, %r10, %rdx
	xorq	%rax, %rdx
	imulq	$55, %rdi, %rcx
	xorq	%rdx, %rcx
	xorq	%r15, %rcx
	imulq	$57, %r9, %rax
	xorq	%rcx, %rax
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
