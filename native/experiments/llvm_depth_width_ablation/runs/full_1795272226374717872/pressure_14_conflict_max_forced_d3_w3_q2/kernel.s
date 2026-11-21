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
	pushq	%rax
	.cfi_def_cfa_offset 64
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rdx, %r11
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	%rsi, %r9
	movq	%rdi, %r10
	leaq	(%rsi,%rsi,8), %r13
	movq	(%rdx), %r8
	addq	%r13, %r8
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	8(%rdx), %rdx
	addq	%rax, %rdx
	movq	16(%r11), %rcx
	addq	%r13, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rdi
	movq	24(%r11), %rsi
	addq	%rdi, %rsi
	movq	32(%r11), %r12
	addq	%rax, %r12
	movq	40(%r11), %r15
	addq	%rax, %r15
	movq	48(%r11), %r14
	addq	%rax, %r14
	movq	56(%r11), %rbx
	addq	%rax, %rbx
	leaq	(%r9,%r9,4), %r9
	addq	64(%r11), %r9
	movq	72(%r11), %rbp
	addq	%rdi, %rbp
	movq	-128(%rsp), %r11                # 8-byte Reload
	movq	80(%r11), %r11
	addq	%rdi, %r11
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	88(%rax), %r13
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	96(%rax), %rdi
	movq	-128(%rsp), %rax                # 8-byte Reload
	movq	-112(%rsp), %rcx                # 8-byte Reload
	addq	104(%rax), %rcx
	movq	%rcx, %rax
	lock		orl	$0, -64(%rsp)
	movq	%r10, -104(%rsp)                # 8-byte Spill
	testq	%r10, %r10
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	-104(%rsp)                      # 8-byte Folded Spill
	movq	$-1, %r10
	movq	$-2, -128(%rsp)                 # 8-byte Folded Spill
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	-120(%rsp), %rcx                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r8,%r8), %rax
	shrq	$3, %r8
	xorq	%rax, %r8
	addq	%rdx, %r8
	leaq	(,%rdx,4), %rax
	shrq	$4, %rdx
	xorq	%rax, %rdx
	addq	%rcx, %rdx
	leaq	(,%rcx,8), %rax
	shrq	$5, %rcx
	xorq	%rax, %rcx
	addq	%rsi, %rcx
	movq	%rcx, -120(%rsp)                # 8-byte Spill
	movq	%rsi, %rax
	shlq	$4, %rax
	shrq	$6, %rsi
	xorq	%rax, %rsi
	addq	%r12, %rsi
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
	addq	%rbx, %r14
	leaq	(,%rbx,8), %rax
	shrq	$3, %rbx
	xorq	%rax, %rbx
	addq	%r9, %rbx
	movq	%r9, %rax
	shlq	$4, %rax
	shrq	$4, %r9
	xorq	%rax, %r9
	addq	%rbp, %r9
	movq	%rbp, %rax
	shlq	$5, %rax
	shrq	$5, %rbp
	xorq	%rax, %rbp
	addq	%r11, %rbp
	leaq	(%r11,%r11), %rax
	shrq	$6, %r11
	xorq	%rax, %r11
	addq	%r13, %r11
	leaq	(,%r13,4), %rax
	shrq	$7, %r13
	xorq	%rax, %r13
	addq	%rdi, %r13
	leaq	(,%rdi,8), %rax
	shrq	$8, %rdi
	xorq	%rax, %rdi
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rdi
	movq	%rax, %rcx
	shlq	$4, %rcx
	shrq	$9, %rax
	xorq	%rcx, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	addq	%r8, %rax
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	2(%rcx,%rax), %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	movq	%r8, (%rsp)                     # 8-byte Spill
	leaq	1(%r10,%r8), %r8
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	leaq	1(%r10,%rdx), %rdx
	movq	-120(%rsp), %rax                # 8-byte Reload
	leaq	1(%r10,%rax), %rcx
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rsi), %rsi
	movq	%r12, -24(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r12), %r12
	movq	%r15, -32(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r15), %r15
	movq	%r14, -40(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r14), %r14
	movq	%rbx, -48(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rbx), %rbx
	movq	%r9, -56(%rsp)                  # 8-byte Spill
	leaq	1(%r10,%r9), %r9
	movq	%rbp, -64(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rbp), %rbp
	movq	%r11, -72(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r11), %r11
	movq	%r13, -80(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r13), %r13
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	addq	%r10, %rdi
	incq	%rdi
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	%r10, %rax
	incq	%rax
	incq	%r10
	addq	$2, -128(%rsp)                  # 8-byte Folded Spill
	cmpq	$-1, %rax
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-96(%rsp), %rax                 # 8-byte Reload
	addq	-128(%rsp), %rax                # 8-byte Folded Reload
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	addq	%r10, %rdi
	movq	-80(%rsp), %r13                 # 8-byte Reload
	addq	%r10, %r13
	movq	-72(%rsp), %r11                 # 8-byte Reload
	addq	%r10, %r11
	movq	-64(%rsp), %rbp                 # 8-byte Reload
	addq	%r10, %rbp
	movq	-56(%rsp), %r9                  # 8-byte Reload
	addq	%r10, %r9
	movq	-48(%rsp), %rbx                 # 8-byte Reload
	addq	%r10, %rbx
	movq	-40(%rsp), %r14                 # 8-byte Reload
	addq	%r10, %r14
	movq	-32(%rsp), %r15                 # 8-byte Reload
	addq	%r10, %r15
	movq	-24(%rsp), %r12                 # 8-byte Reload
	addq	%r10, %r12
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	addq	%r10, %rsi
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%r10, %rcx
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%r10, %rdx
	movq	(%rsp), %r8                     # 8-byte Reload
	addq	%r8, %r10
	addq	%r8, %rax
	movq	%r10, %r8
	jmp	.LBB0_3
.LBB0_1:
	movq	-120(%rsp), %rcx                # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%r8,%r8,2), %r8
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%r8, %rdx
	leaq	(,%rcx,8), %r8
	subq	%rcx, %r8
	leaq	(%rsi,%rsi,8), %rcx
	xorq	%r8, %rcx
	xorq	%rdx, %rcx
	leaq	(%r12,%r12,4), %rdx
	leaq	(%r12,%rdx,2), %rdx
	leaq	(%r15,%r15,2), %rsi
	leaq	(%r15,%rsi,4), %rsi
	xorq	%rdx, %rsi
	xorq	%rcx, %rsi
	leaq	(%r14,%r14,4), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	movq	%rbx, %rdx
	shlq	$4, %rdx
	addq	%rbx, %rdx
	xorq	%rcx, %rdx
	leaq	(%r9,%r9,8), %rcx
	leaq	(%r9,%rcx,2), %rcx
	xorq	%rdx, %rcx
	xorq	%rsi, %rcx
	leaq	(,%rbp,4), %rdx
	addq	%rbp, %rdx
	leaq	(,%rdx,4), %rdx
	addq	%rbp, %rdx
	leaq	(%r11,%r11,2), %rsi
	shlq	$3, %rsi
	subq	%r11, %rsi
	xorq	%rdx, %rsi
	leaq	(,%r13,4), %rdx
	addq	%r13, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%rsi, %rdx
	leaq	(%rdi,%rdi,8), %rsi
	leaq	(%rsi,%rsi,2), %rsi
	xorq	%rdx, %rsi
	xorq	%rcx, %rsi
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%rax, %rax
	addq	%rcx, %rax
	xorq	%rsi, %rax
	addq	$8, %rsp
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
