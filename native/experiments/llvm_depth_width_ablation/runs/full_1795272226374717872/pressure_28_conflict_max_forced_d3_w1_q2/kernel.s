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
	leaq	(%rsi,%rsi,8), %r9
	movq	(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -120(%rsp)                # 8-byte Spill
	movq	8(%rdx), %rax
	addq	%r9, %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,2), %r8
	movq	16(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	24(%rdx), %rbp
	addq	%rax, %rbp
	movq	%rax, %rdi
	movq	%rax, -128(%rsp)                # 8-byte Spill
	movq	32(%rdx), %rax
	addq	%r8, %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%rsi,4), %r15
	movq	40(%rdx), %r12
	addq	%r15, %r12
	movq	48(%rdx), %rcx
	addq	%r9, %rcx
	movq	56(%rdx), %r14
	movq	%r8, %rax
	movq	%r8, -104(%rsp)                 # 8-byte Spill
	addq	%r8, %r14
	movq	64(%rdx), %rbx
	addq	%r9, %rbx
	movq	%r9, %r13
	movq	%r9, -112(%rsp)                 # 8-byte Spill
	movq	72(%rdx), %r11
	addq	%r8, %r11
	movq	80(%rdx), %r10
	addq	%rdi, %r10
	movq	88(%rdx), %r8
	addq	%r15, %r8
	movq	96(%rdx), %rdi
	addq	%r15, %rdi
	movq	104(%rdx), %rsi
	addq	%rax, %rsi
	movq	112(%rdx), %r9
	addq	%rax, %r9
	movq	120(%rdx), %rax
	addq	%r15, %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	128(%rdx), %rax
	addq	%r13, %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	136(%rdx), %rax
	addq	%r13, %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	144(%rdx), %rax
	addq	-128(%rsp), %rax                # 8-byte Folded Reload
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	152(%rdx), %rax
	addq	%r13, %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	160(%rdx), %rax
	addq	%r15, %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	168(%rdx), %rax
	addq	%r15, %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	addq	176(%rdx), %r15
	movq	%r15, -16(%rsp)                 # 8-byte Spill
	movq	184(%rdx), %rax
	movq	-104(%rsp), %r15                # 8-byte Reload
	addq	%r15, %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	192(%rdx), %rax
	movq	-128(%rsp), %r13                # 8-byte Reload
	addq	%r13, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	200(%rdx), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	addq	208(%rdx), %r13
	addq	216(%rdx), %r15
	movq	%r15, -104(%rsp)                # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 16(%rsp)                    # 8-byte Folded Reload
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	16(%rsp)                        # 8-byte Folded Spill
	movq	$-1, -128(%rsp)                 # 8-byte Folded Spill
	movq	$-2, 120(%rsp)                  # 8-byte Folded Spill
	movq	%rcx, %rdx
	movq	-120(%rsp), %r15                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r15,%r15), %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	shrq	$3, %r15
	xorq	-96(%rsp), %r15                 # 8-byte Folded Reload
	movq	%r15, %rcx
	movq	-80(%rsp), %r15                 # 8-byte Reload
	addq	%r15, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	leaq	(,%r15,4), %rax
	shrq	$4, %r15
	xorq	%rax, %r15
	movq	128(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r15
	movq	%r15, 176(%rsp)                 # 8-byte Spill
	leaq	(,%rax,8), %rcx
	shrq	$5, %rax
	xorq	%rcx, %rax
	addq	%rbp, %rax
	movq	%rax, 168(%rsp)                 # 8-byte Spill
	movq	%rbp, %rax
	shlq	$4, %rax
	shrq	$6, %rbp
	xorq	%rax, %rbp
	movq	-88(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rbp
	movq	%rax, %rcx
	shlq	$5, %rcx
	shrq	$7, %rax
	xorq	%rcx, %rax
	addq	%r12, %rax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	leaq	(%r12,%r12), %rax
	shrq	$8, %r12
	xorq	%rax, %r12
	addq	%rdx, %r12
	leaq	(,%rdx,4), %rax
	shrq	$9, %rdx
	xorq	%rax, %rdx
	addq	%r14, %rdx
	movq	%rdx, 152(%rsp)                 # 8-byte Spill
	leaq	(,%r14,8), %rax
	shrq	$3, %r14
	xorq	%rax, %r14
	addq	%rbx, %r14
	movq	%rbx, %rax
	shlq	$4, %rax
	shrq	$4, %rbx
	xorq	%rax, %rbx
	addq	%r11, %rbx
	movq	%r11, %rax
	shlq	$5, %rax
	shrq	$5, %r11
	xorq	%rax, %r11
	addq	%r10, %r11
	leaq	(%r10,%r10), %rax
	shrq	$6, %r10
	xorq	%rax, %r10
	addq	%r8, %r10
	leaq	(,%r8,4), %rax
	shrq	$7, %r8
	xorq	%rax, %r8
	addq	%rdi, %r8
	leaq	(,%rdi,8), %rax
	shrq	$8, %rdi
	xorq	%rax, %rdi
	addq	%rsi, %rdi
	movq	%rsi, %rax
	shlq	$4, %rax
	shrq	$9, %rsi
	xorq	%rax, %rsi
	addq	%r9, %rsi
	movq	%rsi, 144(%rsp)                 # 8-byte Spill
	movq	%r9, %rax
	shlq	$5, %rax
	shrq	$3, %r9
	xorq	%rax, %r9
	movq	-72(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r9
	movq	%r9, 112(%rsp)                  # 8-byte Spill
	leaq	(%rax,%rax), %rcx
	shrq	$4, %rax
	xorq	%rcx, %rax
	movq	-56(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	leaq	(,%rcx,4), %rax
	shrq	$5, %rcx
	xorq	%rax, %rcx
	movq	-48(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	leaq	(,%rax,8), %rcx
	shrq	$6, %rax
	xorq	%rcx, %rax
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	%rcx, %rax
	shlq	$4, %rax
	shrq	$7, %rcx
	xorq	%rax, %rcx
	movq	-64(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	movq	%rax, %rcx
	shlq	$5, %rcx
	shrq	$8, %rax
	xorq	%rcx, %rax
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rcx), %rax
	shrq	$9, %rcx
	xorq	%rax, %rcx
	movq	-24(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 72(%rsp)                  # 8-byte Spill
	leaq	(,%rax,4), %rcx
	shrq	$3, %rax
	xorq	%rcx, %rax
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	leaq	(,%rcx,8), %rax
	shrq	$4, %rcx
	xorq	%rax, %rcx
	movq	-8(%rsp), %rax                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 56(%rsp)                  # 8-byte Spill
	movq	%rax, %rcx
	shlq	$4, %rcx
	shrq	$5, %rax
	xorq	%rcx, %rax
	movq	(%rsp), %rcx                    # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	movq	%rcx, %rax
	shlq	$5, %rax
	shrq	$6, %rcx
	xorq	%rax, %rcx
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 40(%rsp)                  # 8-byte Spill
	leaq	(%rax,%rax), %rcx
	shrq	$7, %rax
	xorq	%rcx, %rax
	addq	%r13, %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	leaq	(,%r13,4), %rax
	shrq	$8, %r13
	xorq	%rax, %r13
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	%rax, %r13
	movq	%r13, 24(%rsp)                  # 8-byte Spill
	leaq	(,%rax,8), %rcx
	shrq	$9, %rax
	xorq	%rcx, %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	leaq	(%rcx,%rax), %rdx
	movq	120(%rsp), %rax                 # 8-byte Reload
	leaq	2(%rax,%rdx), %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	-128(%rsp), %rsi                # 8-byte Reload
	leaq	1(%rsi,%rcx), %r15
	movq	176(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	%rbp, 232(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rbp), %rbp
	movq	160(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	%r12, 224(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r12), %r12
	movq	152(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rdx
	movq	%r14, 216(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r14), %r14
	movq	%rbx, 208(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rbx), %rbx
	movq	%r11, 200(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r11), %r11
	movq	%r10, 192(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r10), %r10
	movq	%r8, 184(%rsp)                  # 8-byte Spill
	leaq	1(%rsi,%r8), %r8
	movq	%rdi, 136(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rdi), %rdi
	movq	%rsi, %r9
	movq	144(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rsi,%rax), %rsi
	movq	%r9, %r13
	movq	112(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r9,%rax), %r9
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	%r13, -128(%rsp)                # 8-byte Spill
	leaq	1(%r13,%rax), %rax
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -16(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -8(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	32(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	-128(%rsp), %r13                # 8-byte Reload
	leaq	1(%r13,%rax), %r13
	movq	16(%rsp), %rax                  # 8-byte Reload
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rcx, %rax
	incq	%rax
	movq	-128(%rsp), %rcx                # 8-byte Reload
	incq	%rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	addq	$2, 120(%rsp)                   # 8-byte Folded Spill
	cmpq	$-1, %rax
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	8(%rsp), %rax                   # 8-byte Reload
	addq	120(%rsp), %rax                 # 8-byte Folded Reload
	movq	-128(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, 24(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 32(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 56(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 64(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 72(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 80(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 88(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 96(%rsp)                  # 8-byte Folded Spill
	addq	%rdx, 104(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, -96(%rsp)                 # 8-byte Folded Spill
	addq	%rdx, 112(%rsp)                 # 8-byte Folded Spill
	movq	144(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	addq	%rdx, 136(%rsp)                 # 8-byte Folded Spill
	movq	184(%rsp), %r9                  # 8-byte Reload
	addq	%rdx, %r9
	movq	192(%rsp), %r10                 # 8-byte Reload
	addq	%rdx, %r10
	movq	200(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	movq	208(%rsp), %rbx                 # 8-byte Reload
	addq	%rdx, %rbx
	movq	216(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	movq	152(%rsp), %rdi                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	224(%rsp), %r13                 # 8-byte Reload
	addq	%rdx, %r13
	movq	160(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	movq	232(%rsp), %rbp                 # 8-byte Reload
	addq	%rdx, %rbp
	movq	168(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	176(%rsp), %rcx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	-120(%rsp), %r8                 # 8-byte Reload
	addq	%r8, %rdx
	addq	%r8, %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	%rcx, -80(%rsp)                 # 8-byte Spill
	movq	%rsi, %rdx
	movq	%r12, -88(%rsp)                 # 8-byte Spill
	movq	%r13, %r12
	movq	%rdi, %rcx
	movq	%r9, %r8
	movq	136(%rsp), %rdi                 # 8-byte Reload
	movq	%r15, %rsi
	movq	112(%rsp), %r9                  # 8-byte Reload
	movq	-96(%rsp), %rax                 # 8-byte Reload
	movq	%rax, -72(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -48(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rax                  # 8-byte Reload
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	-88(%rsp), %rax                 # 8-byte Reload
	movq	64(%rsp), %r15                  # 8-byte Reload
	movq	%r15, -24(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %r15                  # 8-byte Reload
	movq	%r15, -16(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %r15                  # 8-byte Reload
	movq	%r15, -8(%rsp)                  # 8-byte Spill
	movq	-120(%rsp), %r15                # 8-byte Reload
	movq	40(%rsp), %r13                  # 8-byte Reload
	movq	%r13, (%rsp)                    # 8-byte Spill
	movq	32(%rsp), %r13                  # 8-byte Reload
	movq	%r13, -112(%rsp)                # 8-byte Spill
	movq	24(%rsp), %r13                  # 8-byte Reload
	movq	%r13, -128(%rsp)                # 8-byte Spill
	movq	8(%rsp), %r13                   # 8-byte Reload
	movq	%r13, -104(%rsp)                # 8-byte Spill
	jmp	.LBB0_3
.LBB0_1:
	movq	%r13, -128(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %r15                # 8-byte Reload
	movq	128(%rsp), %rdx                 # 8-byte Reload
	movq	-88(%rsp), %rax                 # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%r15,%r15,2), %r13
	movq	-80(%rsp), %r15                 # 8-byte Reload
	leaq	(%r15,%r15,4), %r15
	xorq	%r13, %r15
	leaq	(,%rdx,8), %r13
	subq	%rdx, %r13
	xorq	%r15, %r13
	leaq	(%rax,%rax,4), %rdx
	leaq	(%rax,%rdx,2), %rax
	leaq	(,%rbp,8), %rdx
	addq	%rbp, %rdx
	xorq	%rdx, %rax
	xorq	%r13, %rax
	leaq	(%r12,%r12,2), %rdx
	leaq	(%r12,%rdx,4), %rdx
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	xorq	%rdx, %rcx
	movq	%r14, %rdx
	shlq	$4, %rdx
	addq	%r14, %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	leaq	(%rbx,%rbx,8), %rax
	leaq	(%rbx,%rax,2), %rax
	leaq	(%r11,%r11,4), %rcx
	leaq	(%r11,%rcx,4), %rcx
	xorq	%rax, %rcx
	leaq	(%r10,%r10,2), %rax
	shlq	$3, %rax
	subq	%r10, %rax
	xorq	%rcx, %rax
	xorq	%rdx, %rax
	leaq	(%r8,%r8,4), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rdi,%rdi,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	leaq	(%rsi,%rsi,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%rsi, %rsi
	addq	%rcx, %rsi
	xorq	%rdx, %rsi
	movq	%r9, %rcx
	shlq	$5, %rcx
	subq	%r9, %rcx
	xorq	%rsi, %rcx
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, %rsi
	shlq	$5, %rsi
	addq	%rdx, %rsi
	xorq	%rcx, %rsi
	xorq	%rax, %rsi
	movq	-48(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rax,%rcx,4), %rax
	imulq	$35, -56(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$39, -40(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	movq	-64(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,4), %rdx
	leaq	(%rax,%rdx,8), %rax
	xorq	%rcx, %rax
	imulq	$43, -32(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%rsi, %rcx
	movq	-24(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, -16(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rax, %rdx
	imulq	$49, -8(%rsp), %rax             # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$51, (%rsp), %rdx               # 8-byte Folded Reload
	xorq	%rax, %rdx
	imulq	$53, -112(%rsp), %rax           # 8-byte Folded Reload
	xorq	%rdx, %rax
	imulq	$55, -128(%rsp), %rdx           # 8-byte Folded Reload
	xorq	%rax, %rdx
	xorq	%rcx, %rdx
	imulq	$57, -104(%rsp), %rax           # 8-byte Folded Reload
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
