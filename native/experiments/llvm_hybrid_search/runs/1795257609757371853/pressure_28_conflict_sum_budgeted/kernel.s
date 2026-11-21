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
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rdi
	movq	(%rdx), %rax
	addq	%rdi, %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	8(%rdx), %rax
	addq	%rdi, %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rcx
	movq	16(%rdx), %r15
	addq	%rcx, %r15
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	24(%rdx), %r8
	addq	%rax, %r8
	movq	%r8, -128(%rsp)                 # 8-byte Spill
	movq	%rax, %r8
	movq	32(%rdx), %rbp
	addq	%rcx, %rbp
	leaq	(%rsi,%rsi,4), %rsi
	movq	40(%rdx), %r13
	addq	%rsi, %r13
	movq	48(%rdx), %rax
	addq	%rdi, %rax
	movq	%rax, 120(%rsp)                 # 8-byte Spill
	movq	56(%rdx), %r11
	addq	%rcx, %r11
	movq	64(%rdx), %rax
	addq	%rdi, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	72(%rdx), %r9
	addq	%rcx, %r9
	movq	80(%rdx), %r14
	addq	%r8, %r14
	movq	88(%rdx), %rbx
	addq	%rsi, %rbx
	movq	96(%rdx), %r12
	addq	%rsi, %r12
	movq	104(%rdx), %rax
	addq	%rcx, %rax
	movq	112(%rdx), %r10
	addq	%rcx, %r10
	movq	%r10, 128(%rsp)                 # 8-byte Spill
	movq	120(%rdx), %r10
	addq	%rsi, %r10
	movq	%r10, -80(%rsp)                 # 8-byte Spill
	movq	128(%rdx), %r10
	addq	%rdi, %r10
	movq	%r10, -40(%rsp)                 # 8-byte Spill
	movq	136(%rdx), %r10
	addq	%rdi, %r10
	movq	%r10, -32(%rsp)                 # 8-byte Spill
	movq	144(%rdx), %r10
	addq	%r8, %r10
	movq	%r10, -24(%rsp)                 # 8-byte Spill
	movq	152(%rdx), %r10
	addq	%rdi, %r10
	movq	%r10, -120(%rsp)                # 8-byte Spill
	movq	160(%rdx), %r10
	addq	%rsi, %r10
	movq	%r10, -72(%rsp)                 # 8-byte Spill
	movq	168(%rdx), %r10
	addq	%rsi, %r10
	movq	%r10, -48(%rsp)                 # 8-byte Spill
	addq	176(%rdx), %rsi
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	movq	184(%rdx), %rsi
	addq	%rcx, %rsi
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	movq	192(%rdx), %rsi
	addq	%r8, %rsi
	movq	%rsi, -8(%rsp)                  # 8-byte Spill
	addq	200(%rdx), %rdi
	movq	%rdi, (%rsp)                    # 8-byte Spill
	addq	208(%rdx), %r8
	movq	%r8, 8(%rsp)                    # 8-byte Spill
	addq	216(%rdx), %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	lock		orl	$0, -64(%rsp)
	cmpq	$0, 24(%rsp)                    # 8-byte Folded Reload
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	24(%rsp)                        # 8-byte Folded Spill
	movq	$-1, 112(%rsp)                  # 8-byte Folded Spill
	movq	$-2, -88(%rsp)                  # 8-byte Folded Spill
	movq	-128(%rsp), %rdi                # 8-byte Reload
	movq	%r15, %rsi
	movq	-104(%rsp), %r15                # 8-byte Reload
	movq	%r9, %r8
	movq	%r14, %r9
	movq	%r11, 152(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %r11                 # 8-byte Reload
	movq	%rax, %r10
	movq	%r12, %rdx
	movq	%r13, 144(%rsp)                 # 8-byte Spill
	movq	%rbp, %r14
	movq	-64(%rsp), %r12                 # 8-byte Reload
	movq	-112(%rsp), %rcx                # 8-byte Reload
	movq	-72(%rsp), %rbp                 # 8-byte Reload
	movq	-120(%rsp), %rax                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%rcx,%rcx), %r13
	shrq	$3, %rcx
	xorq	%r13, %rcx
	addq	%r15, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	leaq	(,%r15,4), %rcx
	shrq	$4, %r15
	xorq	%rcx, %r15
	addq	%rsi, %r15
	movq	%r15, -112(%rsp)                # 8-byte Spill
	leaq	(,%rsi,8), %rcx
	shrq	$5, %rsi
	xorq	%rcx, %rsi
	addq	%rdi, %rsi
	movq	%rsi, -128(%rsp)                # 8-byte Spill
	movq	%rdi, %rcx
	shlq	$4, %rcx
	shrq	$6, %rdi
	xorq	%rcx, %rdi
	addq	%r14, %rdi
	movq	%rdi, 200(%rsp)                 # 8-byte Spill
	movq	%r14, %rcx
	shlq	$5, %rcx
	shrq	$7, %r14
	xorq	%rcx, %r14
	movq	144(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %r14
	movq	%r14, 192(%rsp)                 # 8-byte Spill
	leaq	(%rcx,%rcx), %rsi
	shrq	$8, %rcx
	xorq	%rsi, %rcx
	movq	120(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rcx
	movq	%rcx, 184(%rsp)                 # 8-byte Spill
	leaq	(,%rsi,4), %rcx
	shrq	$9, %rsi
	xorq	%rcx, %rsi
	movq	%rsi, %rcx
	movq	152(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rcx
	movq	%rcx, 168(%rsp)                 # 8-byte Spill
	leaq	(,%rsi,8), %rcx
	shrq	$3, %rsi
	xorq	%rcx, %rsi
	movq	%rsi, %rcx
	addq	%r11, %rcx
	movq	%rcx, 176(%rsp)                 # 8-byte Spill
	movq	%r11, %rcx
	shlq	$4, %rcx
	shrq	$4, %r11
	xorq	%rcx, %r11
	addq	%r8, %r11
	movq	%r11, 160(%rsp)                 # 8-byte Spill
	movq	%r8, %rcx
	shlq	$5, %rcx
	shrq	$5, %r8
	xorq	%rcx, %r8
	addq	%r9, %r8
	leaq	(%r9,%r9), %rcx
	shrq	$6, %r9
	xorq	%rcx, %r9
	addq	%rbx, %r9
	leaq	(,%rbx,4), %rcx
	shrq	$7, %rbx
	xorq	%rcx, %rbx
	addq	%rdx, %rbx
	leaq	(,%rdx,8), %rcx
	shrq	$8, %rdx
	xorq	%rcx, %rdx
	addq	%r10, %rdx
	movq	%r10, %rcx
	shlq	$4, %rcx
	shrq	$9, %r10
	xorq	%rcx, %r10
	movq	128(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %r10
	movq	%rcx, %rsi
	shlq	$5, %rsi
	shrq	$3, %rcx
	xorq	%rsi, %rcx
	movq	-80(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi), %rcx
	shrq	$4, %rsi
	xorq	%rcx, %rsi
	movq	-40(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rsi
	movq	%rsi, -96(%rsp)                 # 8-byte Spill
	leaq	(,%rcx,4), %rsi
	shrq	$5, %rcx
	xorq	%rsi, %rcx
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rcx
	movq	%rcx, 104(%rsp)                 # 8-byte Spill
	leaq	(,%rsi,8), %rcx
	shrq	$6, %rsi
	xorq	%rcx, %rsi
	movq	-24(%rsp), %rcx                 # 8-byte Reload
	addq	%rcx, %rsi
	movq	%rsi, 96(%rsp)                  # 8-byte Spill
	movq	%rcx, %rsi
	shlq	$4, %rsi
	shrq	$7, %rcx
	xorq	%rsi, %rcx
	addq	%rax, %rcx
	movq	%rcx, 88(%rsp)                  # 8-byte Spill
	movq	%rax, %rcx
	shlq	$5, %rcx
	shrq	$8, %rax
	xorq	%rcx, %rax
	addq	%rbp, %rax
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	leaq	(,%rbp,2), %rax
	shrq	$9, %rbp
	xorq	%rax, %rbp
	movq	-48(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %rbp
	leaq	(,%r13,4), %rax
	shrq	$3, %r13
	xorq	%rax, %r13
	addq	%r12, %r13
	movq	%r13, 72(%rsp)                  # 8-byte Spill
	leaq	(,%r12,8), %rax
	shrq	$4, %r12
	xorq	%rax, %r12
	movq	-16(%rsp), %rax                 # 8-byte Reload
	addq	%rax, %r12
	movq	%r12, 64(%rsp)                  # 8-byte Spill
	movq	%rax, %rcx
	shlq	$4, %rcx
	shrq	$5, %rax
	xorq	%rcx, %rax
	movq	-8(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movq	%rcx, %rax
	shlq	$5, %rax
	shrq	$6, %rcx
	xorq	%rax, %rcx
	movq	(%rsp), %rax                    # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 48(%rsp)                  # 8-byte Spill
	leaq	(%rax,%rax), %rcx
	shrq	$7, %rax
	xorq	%rcx, %rax
	movq	8(%rsp), %rcx                   # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	leaq	(,%rcx,4), %rax
	shrq	$8, %rcx
	xorq	%rax, %rcx
	movq	16(%rsp), %rax                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	leaq	(,%rax,8), %rcx
	shrq	$9, %rax
	xorq	%rcx, %rax
	movq	-104(%rsp), %rsi                # 8-byte Reload
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	addq	%rsi, %rax
	movq	-88(%rsp), %rcx                 # 8-byte Reload
	leaq	2(%rcx,%rax), %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	112(%rsp), %r13                 # 8-byte Reload
	leaq	1(%r13,%rsi), %rcx
	movq	-112(%rsp), %rax                # 8-byte Reload
	leaq	1(%r13,%rax), %r15
	movq	-128(%rsp), %rax                # 8-byte Reload
	leaq	1(%r13,%rax), %rsi
	movq	200(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %rdi
	movq	192(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %r14
	movq	184(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %r11
	movq	%r11, 144(%rsp)                 # 8-byte Spill
	movq	168(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %r11
	movq	%r11, 120(%rsp)                 # 8-byte Spill
	movq	176(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %r11
	movq	%r11, 152(%rsp)                 # 8-byte Spill
	movq	160(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %r11
	movq	%r8, 240(%rsp)                  # 8-byte Spill
	leaq	1(%r13,%r8), %r8
	movq	%r9, 232(%rsp)                  # 8-byte Spill
	leaq	1(%r13,%r9), %r9
	movq	%rbx, 224(%rsp)                 # 8-byte Spill
	leaq	1(%r13,%rbx), %rbx
	movq	%rdx, 216(%rsp)                 # 8-byte Spill
	leaq	1(%r13,%rdx), %rdx
	movq	%r10, 208(%rsp)                 # 8-byte Spill
	leaq	1(%r13,%r10), %r10
	movq	-120(%rsp), %rax                # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	movq	-96(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rax                 # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	movq	96(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -32(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rax, -24(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rax                  # 8-byte Reload
	leaq	1(%r13,%rax), %rax
	movq	%rbp, 136(%rsp)                 # 8-byte Spill
	leaq	1(%r13,%rbp), %r12
	movq	%r12, -72(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %r12                  # 8-byte Reload
	leaq	1(%r13,%r12), %r12
	movq	%r12, -48(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %r12                  # 8-byte Reload
	leaq	1(%r13,%r12), %r12
	movq	%r12, -64(%rsp)                 # 8-byte Spill
	movq	56(%rsp), %r12                  # 8-byte Reload
	leaq	1(%r13,%r12), %r12
	movq	%r12, -16(%rsp)                 # 8-byte Spill
	movq	48(%rsp), %r12                  # 8-byte Reload
	leaq	1(%r13,%r12), %r12
	movq	%r12, -8(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %r12                  # 8-byte Reload
	leaq	1(%r13,%r12), %r12
	movq	%r12, (%rsp)                    # 8-byte Spill
	movq	32(%rsp), %r12                  # 8-byte Reload
	leaq	1(%r13,%r12), %r12
	movq	%r12, 8(%rsp)                   # 8-byte Spill
	movq	24(%rsp), %r12                  # 8-byte Reload
	leaq	(%r12,%r13), %rbp
	incq	%rbp
	movq	-64(%rsp), %r12                 # 8-byte Reload
	incq	%r13
	movq	%r13, 112(%rsp)                 # 8-byte Spill
	addq	$2, -88(%rsp)                   # 8-byte Folded Spill
	cmpq	$-1, %rbp
	movq	-72(%rsp), %rbp                 # 8-byte Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-56(%rsp), %rax                 # 8-byte Reload
	addq	-88(%rsp), %rax                 # 8-byte Folded Reload
	movq	%rax, -56(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, 32(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 40(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 48(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 56(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 64(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 72(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 136(%rsp)                 # 8-byte Folded Spill
	addq	%rdi, 80(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 88(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 96(%rsp)                  # 8-byte Folded Spill
	addq	%rdi, 104(%rsp)                 # 8-byte Folded Spill
	addq	%rdi, -96(%rsp)                 # 8-byte Folded Spill
	addq	%rdi, -120(%rsp)                # 8-byte Folded Spill
	movq	208(%rsp), %r13                 # 8-byte Reload
	addq	%rdi, %r13
	movq	216(%rsp), %rcx                 # 8-byte Reload
	addq	%rdi, %rcx
	movq	224(%rsp), %r8                  # 8-byte Reload
	addq	%rdi, %r8
	movq	232(%rsp), %rsi                 # 8-byte Reload
	addq	%rdi, %rsi
	movq	240(%rsp), %r9                  # 8-byte Reload
	addq	%rdi, %r9
	movq	160(%rsp), %r10                 # 8-byte Reload
	addq	%rdi, %r10
	movq	176(%rsp), %r11                 # 8-byte Reload
	addq	%rdi, %r11
	movq	168(%rsp), %rbx                 # 8-byte Reload
	addq	%rdi, %rbx
	movq	184(%rsp), %rbp                 # 8-byte Reload
	addq	%rdi, %rbp
	movq	192(%rsp), %rdx                 # 8-byte Reload
	addq	%rdi, %rdx
	movq	200(%rsp), %r15                 # 8-byte Reload
	addq	%rdi, %r15
	movq	-128(%rsp), %r14                # 8-byte Reload
	addq	%rdi, %r14
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%rdi, %rax
	movq	-104(%rsp), %r12                # 8-byte Reload
	addq	%r12, %rdi
	addq	%r12, -56(%rsp)                 # 8-byte Folded Spill
	movq	%rdi, -112(%rsp)                # 8-byte Spill
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	%r14, -80(%rsp)                 # 8-byte Spill
	movq	%r15, -128(%rsp)                # 8-byte Spill
	movq	%rdx, %r14
	movq	%rbp, %r15
	movq	%rbx, %rdi
	movq	%r8, %rbx
	movq	%rcx, -88(%rsp)                 # 8-byte Spill
	movq	%r13, %rax
	movq	-120(%rsp), %r12                # 8-byte Reload
	movq	-96(%rsp), %rcx                 # 8-byte Reload
	movq	104(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, -40(%rsp)                 # 8-byte Spill
	movq	96(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -32(%rsp)                 # 8-byte Spill
	movq	88(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -24(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -120(%rsp)                # 8-byte Spill
	movq	136(%rsp), %rdx                 # 8-byte Reload
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	movq	72(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -48(%rsp)                 # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	movq	%r14, %rbp
	movq	56(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -16(%rsp)                 # 8-byte Spill
	movq	%r15, %r13
	movq	48(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	%rsi, %r14
	movq	40(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, (%rsp)                    # 8-byte Spill
	movq	-80(%rsp), %r15                 # 8-byte Reload
	movq	32(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	%rcx, %rdx
	movq	%r12, %rcx
	movq	-128(%rsp), %rsi                # 8-byte Reload
	movq	-56(%rsp), %r12                 # 8-byte Reload
	movq	%r12, 16(%rsp)                  # 8-byte Spill
	jmp	.LBB0_3
.LBB0_1:
	movq	-80(%rsp), %rdx                 # 8-byte Reload
	movq	128(%rsp), %rcx                 # 8-byte Reload
	movq	%r12, -88(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rsi                # 8-byte Reload
	movq	120(%rsp), %rdi                 # 8-byte Reload
	movq	-96(%rsp), %r10                 # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	movq	-112(%rsp), %r12                # 8-byte Reload
	leaq	(%r12,%r12,2), %r8
	movq	-104(%rsp), %r12                # 8-byte Reload
	leaq	(%r12,%r12,4), %r12
	xorq	%r8, %r12
	leaq	(,%r15,8), %r8
	subq	%r15, %r8
	xorq	%r12, %r8
	leaq	(,%rbp,4), %r15
	addq	%rbp, %r15
	leaq	(,%r15,2), %r15
	addq	%rbp, %r15
	leaq	(%rsi,%rsi,8), %rsi
	xorq	%rsi, %r15
	xorq	%r8, %r15
	leaq	(,%r13,2), %rsi
	addq	%r13, %rsi
	leaq	(,%rsi,4), %rsi
	addq	%r13, %rsi
	leaq	(%rdi,%rdi,4), %rdi
	leaq	(%rdi,%rdi,2), %rdi
	xorq	%rsi, %rdi
	movq	%r11, %r8
	shlq	$4, %r8
	addq	%r11, %r8
	xorq	%rdi, %r8
	xorq	%r15, %r8
	leaq	(%r10,%r10,8), %rsi
	leaq	(%r10,%rsi,2), %rsi
	leaq	(%r9,%r9,4), %rdi
	leaq	(%r9,%rdi,4), %rdi
	xorq	%rsi, %rdi
	leaq	(%r14,%r14,2), %rsi
	shlq	$3, %rsi
	subq	%r14, %rsi
	xorq	%rdi, %rsi
	xorq	%r8, %rsi
	leaq	(%rbx,%rbx,4), %rdi
	leaq	(%rdi,%rdi,4), %r8
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	leaq	(%rdi,%rdi,8), %rdi
	leaq	(%rdi,%rdi,2), %rdi
	xorq	%r8, %rdi
	leaq	(%rax,%rax,8), %r8
	leaq	(%r8,%r8,2), %r8
	addq	%rax, %rax
	addq	%r8, %rax
	xorq	%rdi, %rax
	movq	%rcx, %rdi
	shlq	$5, %rdi
	subq	%rcx, %rdi
	xorq	%rax, %rdi
	movq	%rdx, %rax
	shlq	$5, %rax
	addq	%rdx, %rax
	xorq	%rdi, %rax
	xorq	%rsi, %rax
	movq	-32(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rdx
	leaq	(%rcx,%rdx,4), %rcx
	imulq	$35, -40(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rdx, %rcx
	imulq	$39, -24(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rcx, %rdx
	movq	-120(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rsi
	leaq	(%rcx,%rsi,8), %rcx
	xorq	%rdx, %rcx
	imulq	$43, -72(%rsp), %rdx            # 8-byte Folded Reload
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	movq	-48(%rsp), %rax                 # 8-byte Reload
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,4), %rax
	imulq	$47, -64(%rsp), %rcx            # 8-byte Folded Reload
	xorq	%rax, %rcx
	imulq	$49, -16(%rsp), %rax            # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$51, -8(%rsp), %rcx             # 8-byte Folded Reload
	xorq	%rax, %rcx
	imulq	$53, (%rsp), %rax               # 8-byte Folded Reload
	xorq	%rcx, %rax
	imulq	$55, 8(%rsp), %rcx              # 8-byte Folded Reload
	xorq	%rax, %rcx
	xorq	%rdx, %rcx
	imulq	$57, 16(%rsp), %rax             # 8-byte Folded Reload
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
