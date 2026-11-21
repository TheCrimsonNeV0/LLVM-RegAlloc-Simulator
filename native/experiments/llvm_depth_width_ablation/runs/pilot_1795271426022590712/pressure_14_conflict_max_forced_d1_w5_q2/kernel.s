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
	movq	%rsi, %r9
	movq	%rdi, %r10
	leaq	(%rsi,%rsi,8), %r13
	movq	(%rdx), %r8
	addq	%r13, %r8
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	8(%rdx), %rbp
	addq	%rax, %rbp
	movq	16(%rdx), %rcx
	addq	%r13, %rcx
	leaq	(%rsi,%rsi,2), %rdi
	movq	24(%rdx), %rsi
	addq	%rdi, %rsi
	movq	32(%rdx), %r12
	addq	%rax, %r12
	movq	40(%rdx), %r15
	addq	%rax, %r15
	movq	48(%rdx), %r14
	addq	%rax, %r14
	movq	56(%rdx), %rbx
	addq	%rax, %rbx
	leaq	(%r9,%r9,4), %r9
	addq	64(%rdx), %r9
	movq	72(%rdx), %r11
	addq	%rdi, %r11
	movq	%r11, -112(%rsp)                # 8-byte Spill
	movq	80(%rdx), %r11
	addq	%rdi, %r11
	addq	88(%rdx), %r13
	addq	96(%rdx), %rdi
	addq	104(%rdx), %rax
	lock		orl	$0, -64(%rsp)
	movq	%r10, -104(%rsp)                # 8-byte Spill
	testq	%r10, %r10
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	-104(%rsp)                      # 8-byte Folded Spill
	movq	$-1, %r10
	movq	$-2, -120(%rsp)                 # 8-byte Folded Spill
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r8,%r8), %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	shrq	$3, %r8
	xorq	-128(%rsp), %r8                 # 8-byte Folded Reload
	addq	%rbp, %r8
	leaq	(,%rbp,4), %rdx
	shrq	$4, %rbp
	xorq	%rdx, %rbp
	addq	%rcx, %rbp
	leaq	(,%rcx,8), %rdx
	shrq	$5, %rcx
	xorq	%rdx, %rcx
	addq	%rsi, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	movq	%rsi, %rdx
	shlq	$4, %rdx
	shrq	$6, %rsi
	xorq	%rdx, %rsi
	addq	%r12, %rsi
	movq	%r12, %rdx
	shlq	$5, %rdx
	shrq	$7, %r12
	xorq	%rdx, %r12
	addq	%r15, %r12
	leaq	(%r15,%r15), %rdx
	shrq	$8, %r15
	xorq	%rdx, %r15
	addq	%r14, %r15
	leaq	(,%r14,4), %rdx
	shrq	$9, %r14
	xorq	%rdx, %r14
	addq	%rbx, %r14
	leaq	(,%rbx,8), %rdx
	shrq	$3, %rbx
	xorq	%rdx, %rbx
	addq	%r9, %rbx
	movq	%r9, %rdx
	shlq	$4, %rdx
	shrq	$4, %r9
	xorq	%rdx, %r9
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %r9
	movq	%rdx, %rcx
	shlq	$5, %rcx
	shrq	$5, %rdx
	xorq	%rcx, %rdx
	addq	%r11, %rdx
	leaq	(%r11,%r11), %rcx
	shrq	$6, %r11
	xorq	%rcx, %r11
	addq	%r13, %r11
	leaq	(,%r13,4), %rcx
	shrq	$7, %r13
	xorq	%rcx, %r13
	addq	%rdi, %r13
	leaq	(,%rdi,8), %rcx
	shrq	$8, %rdi
	xorq	%rcx, %rdi
	addq	%rax, %rdi
	movq	%rax, %rcx
	shlq	$4, %rcx
	shrq	$9, %rax
	xorq	%rcx, %rax
	movq	%rax, -40(%rsp)                 # 8-byte Spill
	addq	%r8, %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	leaq	2(%rcx,%rax), %rax
	movq	%r8, (%rsp)                     # 8-byte Spill
	leaq	1(%r10,%r8), %r8
	movq	%rbp, -8(%rsp)                  # 8-byte Spill
	leaq	1(%r10,%rbp), %rbp
	movq	-128(%rsp), %rcx                # 8-byte Reload
	leaq	1(%r10,%rcx), %rcx
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rsi), %rsi
	movq	%r12, -24(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r12), %r12
	movq	%r15, -32(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r15), %r15
	movq	%r14, -48(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r14), %r14
	movq	%rbx, -56(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rbx), %rbx
	movq	%r9, -64(%rsp)                  # 8-byte Spill
	leaq	1(%r10,%r9), %r9
	movq	%rdx, -72(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rdx), %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r11), %r11
	movq	%r13, -88(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r13), %r13
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	addq	%r10, %rdi
	incq	%rdi
	movq	-104(%rsp), %rdx                # 8-byte Reload
	addq	%r10, %rdx
	incq	%rdx
	incq	%r10
	addq	$2, -120(%rsp)                  # 8-byte Folded Spill
	cmpq	$-1, %rdx
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-40(%rsp), %rax                 # 8-byte Reload
	addq	-120(%rsp), %rax                # 8-byte Folded Reload
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	addq	%r10, %rdi
	movq	-88(%rsp), %r13                 # 8-byte Reload
	addq	%r10, %r13
	movq	-80(%rsp), %r11                 # 8-byte Reload
	addq	%r10, %r11
	movq	-72(%rsp), %rdx                 # 8-byte Reload
	addq	%r10, %rdx
	movq	-64(%rsp), %r9                  # 8-byte Reload
	addq	%r10, %r9
	movq	-56(%rsp), %rbx                 # 8-byte Reload
	addq	%r10, %rbx
	movq	-48(%rsp), %r14                 # 8-byte Reload
	addq	%r10, %r14
	movq	-32(%rsp), %r15                 # 8-byte Reload
	addq	%r10, %r15
	movq	-24(%rsp), %r12                 # 8-byte Reload
	addq	%r10, %r12
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	addq	%r10, %rsi
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%r10, %rcx
	movq	-8(%rsp), %rbp                  # 8-byte Reload
	addq	%r10, %rbp
	movq	(%rsp), %r8                     # 8-byte Reload
	addq	%r8, %r10
	addq	%r8, %rax
	movq	%r10, %r8
	jmp	.LBB0_3
.LBB0_1:
	movq	-112(%rsp), %rdx                # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%r8,%r8,2), %r8
	leaq	(,%rbp,4), %r10
	addq	%rbp, %r10
	xorq	%r8, %r10
	leaq	(,%rcx,8), %r8
	subq	%rcx, %r8
	leaq	(%rsi,%rsi,8), %rcx
	xorq	%r8, %rcx
	xorq	%r10, %rcx
	leaq	(%r12,%r12,4), %rsi
	leaq	(%r12,%rsi,2), %rsi
	leaq	(%r15,%r15,2), %r8
	leaq	(%r15,%r8,4), %r8
	xorq	%rsi, %r8
	xorq	%rcx, %r8
	leaq	(%r14,%r14,4), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	movq	%rbx, %rsi
	shlq	$4, %rsi
	addq	%rbx, %rsi
	xorq	%rcx, %rsi
	leaq	(%r9,%r9,8), %rcx
	leaq	(%r9,%rcx,2), %rcx
	xorq	%rsi, %rcx
	xorq	%r8, %rcx
	leaq	(%rdx,%rdx,4), %rsi
	leaq	(%rdx,%rsi,4), %rdx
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
