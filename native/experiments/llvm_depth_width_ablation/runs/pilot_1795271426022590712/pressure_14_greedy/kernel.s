	.file	"pressure_14.c"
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
	subq	$32, %rsp
	.cfi_def_cfa_offset 88
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rsi, %r10
	movq	%rdi, %r9
	leaq	(%rsi,%rsi,8), %rcx
	movq	(%rdx), %r13
	addq	%rcx, %r13
	movq	%rsi, %rbp
	shlq	$4, %rbp
	addq	%rsi, %rbp
	movq	8(%rdx), %rax
	addq	%rbp, %rax
	movq	16(%rdx), %rbx
	addq	%rcx, %rbx
	leaq	(%rsi,%rsi,2), %r8
	movq	24(%rdx), %r11
	addq	%r8, %r11
	movq	32(%rdx), %r12
	addq	%rbp, %r12
	movq	40(%rdx), %r15
	addq	%rbp, %r15
	movq	48(%rdx), %r14
	addq	%rbp, %r14
	movq	56(%rdx), %rsi
	addq	%rbp, %rsi
	movq	%rsi, -120(%rsp)                # 8-byte Spill
	leaq	(%r10,%r10,4), %rsi
	addq	64(%rdx), %rsi
	movq	72(%rdx), %rdi
	addq	%r8, %rdi
	movq	80(%rdx), %r10
	addq	%r8, %r10
	addq	88(%rdx), %rcx
	addq	96(%rdx), %r8
	addq	104(%rdx), %rbp
	lock		orl	$0, -64(%rsp)
	movq	%r9, -104(%rsp)                 # 8-byte Spill
	testq	%r9, %r9
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	-104(%rsp)                      # 8-byte Folded Spill
	movq	$-1, -112(%rsp)                 # 8-byte Folded Spill
	movq	$-2, -128(%rsp)                 # 8-byte Folded Spill
	movq	%rbp, -88(%rsp)                 # 8-byte Spill
	movq	-120(%rsp), %r9                 # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(,%r13,2), %rbp
	shrq	$3, %r13
	xorq	%rbp, %r13
	addq	%rax, %r13
	movq	%r13, -120(%rsp)                # 8-byte Spill
	leaq	(,%rax,4), %r13
	shrq	$4, %rax
	xorq	%r13, %rax
	addq	%rbx, %rax
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	leaq	(,%rbx,8), %rax
	shrq	$5, %rbx
	xorq	%rax, %rbx
	addq	%r11, %rbx
	movq	%r11, %rax
	shlq	$4, %rax
	shrq	$6, %r11
	xorq	%rax, %r11
	addq	%r12, %r11
	movq	%r12, %rax
	shlq	$5, %rax
	shrq	$7, %r12
	xorq	%rax, %r12
	addq	%r15, %r12
	leaq	(%r15,%r15), %rax
	shrq	$8, %r15
	xorq	%rax, %r15
	addq	%r14, %r15
	leaq	(,%r14,4), %rax
	shrq	$9, %r14
	xorq	%rax, %r14
	addq	%r9, %r14
	movq	%r14, -96(%rsp)                 # 8-byte Spill
	leaq	(,%r9,8), %rax
	shrq	$3, %r9
	xorq	%rax, %r9
	addq	%rsi, %r9
	movq	%rsi, %rax
	shlq	$4, %rax
	shrq	$4, %rsi
	xorq	%rax, %rsi
	addq	%rdi, %rsi
	movq	%rdi, %rax
	shlq	$5, %rax
	shrq	$5, %rdi
	xorq	%rax, %rdi
	addq	%r10, %rdi
	leaq	(%r10,%r10), %rax
	shrq	$6, %r10
	xorq	%rax, %r10
	addq	%rcx, %r10
	leaq	(,%rcx,4), %rax
	shrq	$7, %rcx
	xorq	%rax, %rcx
	addq	%r8, %rcx
	leaq	(,%r8,8), %rax
	shrq	$8, %r8
	xorq	%rax, %r8
	movq	%r8, %rdx
	movq	-88(%rsp), %rbp                 # 8-byte Reload
	addq	%rbp, %rdx
	movq	%rbp, %rax
	shlq	$4, %rax
	shrq	$9, %rbp
	xorq	%rax, %rbp
	movq	-120(%rsp), %r8                 # 8-byte Reload
	movq	%rbp, -72(%rsp)                 # 8-byte Spill
	leaq	(%r8,%rbp), %rax
	movq	-128(%rsp), %r14                # 8-byte Reload
	leaq	2(%r14,%rax), %rax
	movq	%rax, -88(%rsp)                 # 8-byte Spill
	movq	-112(%rsp), %rbp                # 8-byte Reload
	leaq	1(%rbp,%r8), %r13
	movq	-80(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rbp,%rax), %rax
	movq	%rbx, 8(%rsp)                   # 8-byte Spill
	leaq	1(%rbp,%rbx), %rbx
	movq	%r11, (%rsp)                    # 8-byte Spill
	leaq	1(%rbp,%r11), %r11
	movq	%r12, -8(%rsp)                  # 8-byte Spill
	leaq	1(%rbp,%r12), %r12
	movq	%r15, -16(%rsp)                 # 8-byte Spill
	leaq	1(%rbp,%r15), %r15
	movq	-96(%rsp), %r8                  # 8-byte Reload
	leaq	1(%rbp,%r8), %r8
	movq	%r8, 24(%rsp)                   # 8-byte Spill
	movq	%r9, -24(%rsp)                  # 8-byte Spill
	leaq	1(%rbp,%r9), %r9
	movq	%rsi, -32(%rsp)                 # 8-byte Spill
	leaq	1(%rbp,%rsi), %rsi
	movq	%rsi, 16(%rsp)                  # 8-byte Spill
	movq	%rdi, -40(%rsp)                 # 8-byte Spill
	leaq	1(%rbp,%rdi), %rdi
	movq	%r10, -48(%rsp)                 # 8-byte Spill
	leaq	1(%rbp,%r10), %r10
	movq	%rcx, -56(%rsp)                 # 8-byte Spill
	leaq	1(%rbp,%rcx), %rcx
	movq	%rdx, -64(%rsp)                 # 8-byte Spill
	leaq	1(%rbp,%rdx), %r8
	movq	-104(%rsp), %rsi                # 8-byte Reload
	leaq	(%rsi,%rbp), %rdx
	incq	%rdx
	movq	16(%rsp), %rsi                  # 8-byte Reload
	incq	%rbp
	movq	%rbp, -112(%rsp)                # 8-byte Spill
	addq	$2, %r14
	movq	%r14, -128(%rsp)                # 8-byte Spill
	movq	24(%rsp), %r14                  # 8-byte Reload
	cmpq	$-1, %rdx
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-72(%rsp), %rbp                 # 8-byte Reload
	addq	-128(%rsp), %rbp                # 8-byte Folded Reload
	movq	-64(%rsp), %r15                 # 8-byte Reload
	movq	-112(%rsp), %r13                # 8-byte Reload
	addq	%r13, %r15
	movq	-56(%rsp), %r8                  # 8-byte Reload
	addq	%r13, %r8
	movq	-48(%rsp), %r10                 # 8-byte Reload
	addq	%r13, %r10
	movq	-40(%rsp), %r9                  # 8-byte Reload
	addq	%r13, %r9
	movq	-32(%rsp), %rsi                 # 8-byte Reload
	addq	%r13, %rsi
	movq	-24(%rsp), %rdi                 # 8-byte Reload
	addq	%r13, %rdi
	movq	-96(%rsp), %r14                 # 8-byte Reload
	addq	%r13, %r14
	movq	-16(%rsp), %rdx                 # 8-byte Reload
	addq	%r13, %rdx
	movq	-8(%rsp), %r12                  # 8-byte Reload
	addq	%r13, %r12
	movq	(%rsp), %r11                    # 8-byte Reload
	addq	%r13, %r11
	movq	8(%rsp), %rbx                   # 8-byte Reload
	addq	%r13, %rbx
	movq	-80(%rsp), %rcx                 # 8-byte Reload
	addq	%r13, %rcx
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	%rax, %r13
	addq	%rax, %rbp
	movq	%rcx, %rax
	movq	%r8, -128(%rsp)                 # 8-byte Spill
	movq	%r15, %r8
	movq	%rdx, %r15
	jmp	.LBB0_3
.LBB0_1:
	movq	%rdi, %r9
	movq	-120(%rsp), %rdi                # 8-byte Reload
	movq	%rcx, -128(%rsp)                # 8-byte Spill
.LBB0_3:                                # %for.cond.cleanup
	leaq	(,%r13,2), %rcx
	addq	%r13, %rcx
	leaq	(%rax,%rax,4), %rax
	xorq	%rcx, %rax
	leaq	(,%rbx,8), %rcx
	subq	%rbx, %rcx
	leaq	(%r11,%r11,8), %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	leaq	(%r12,%r12,4), %rax
	leaq	(%r12,%rax,2), %rax
	leaq	(%r15,%r15,2), %rcx
	leaq	(%r15,%rcx,4), %rcx
	xorq	%rax, %rcx
	xorq	%rdx, %rcx
	leaq	(%r14,%r14,4), %rax
	leaq	(%rax,%rax,2), %rax
	movq	%rdi, %rdx
	shlq	$4, %rdx
	addq	%rdi, %rdx
	xorq	%rax, %rdx
	leaq	(%rsi,%rsi,8), %rax
	leaq	(%rsi,%rax,2), %rax
	xorq	%rdx, %rax
	xorq	%rcx, %rax
	leaq	(%r9,%r9,4), %rcx
	leaq	(%r9,%rcx,4), %rcx
	leaq	(%r10,%r10,2), %rdx
	shlq	$3, %rdx
	subq	%r10, %rdx
	xorq	%rcx, %rdx
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	xorq	%rdx, %rcx
	leaq	(%r8,%r8,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rax, %rdx
	leaq	(,%rbp,8), %rax
	addq	%rbp, %rax
	leaq	(%rax,%rax,2), %rax
	addq	%rbp, %rbp
	addq	%rax, %rbp
	xorq	%rdx, %rbp
	movq	%rbp, %rax
	addq	$32, %rsp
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
