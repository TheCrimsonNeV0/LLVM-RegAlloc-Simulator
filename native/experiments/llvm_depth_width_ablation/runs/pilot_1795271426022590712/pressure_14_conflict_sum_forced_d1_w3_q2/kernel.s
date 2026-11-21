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
	movq	%rdi, -120(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rax
	movq	(%rdx), %r8
	addq	%rax, %r8
	movq	%rsi, %r10
	shlq	$4, %r10
	addq	%rsi, %r10
	movq	8(%rdx), %r9
	addq	%r10, %r9
	movq	16(%rdx), %rcx
	addq	%rax, %rcx
	leaq	(%rsi,%rsi,2), %rdi
	movq	24(%rdx), %r13
	addq	%rdi, %r13
	movq	32(%rdx), %r12
	addq	%r10, %r12
	movq	40(%rdx), %r15
	addq	%r10, %r15
	movq	48(%rdx), %r14
	addq	%r10, %r14
	movq	56(%rdx), %rbx
	addq	%r10, %rbx
	leaq	(%rsi,%rsi,4), %rbp
	addq	64(%rdx), %rbp
	movq	72(%rdx), %rsi
	addq	%rdi, %rsi
	movq	80(%rdx), %r11
	addq	%rdi, %r11
	addq	88(%rdx), %rax
	addq	96(%rdx), %rdi
	addq	104(%rdx), %r10
	lock		orl	$0, -64(%rsp)
	cmpq	$0, -120(%rsp)                  # 8-byte Folded Reload
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	-120(%rsp)                      # 8-byte Folded Spill
	movq	$-1, %rdx
	movq	$-2, -112(%rsp)                 # 8-byte Folded Spill
	movq	%r10, -88(%rsp)                 # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r8,%r8), %r10
	shrq	$3, %r8
	xorq	%r10, %r8
	addq	%r9, %r8
	leaq	(,%r9,4), %r10
	shrq	$4, %r9
	xorq	%r10, %r9
	addq	%rcx, %r9
	leaq	(,%rcx,8), %r10
	shrq	$5, %rcx
	xorq	%r10, %rcx
	addq	%r13, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	%r13, %r10
	shlq	$4, %r10
	shrq	$6, %r13
	xorq	%r10, %r13
	movq	%r13, %r10
	addq	%r12, %r10
	movq	%r12, %r13
	shlq	$5, %r13
	shrq	$7, %r12
	xorq	%r13, %r12
	addq	%r15, %r12
	leaq	(%r15,%r15), %r13
	shrq	$8, %r15
	xorq	%r13, %r15
	addq	%r14, %r15
	leaq	(,%r14,4), %r13
	shrq	$9, %r14
	xorq	%r13, %r14
	addq	%rbx, %r14
	leaq	(,%rbx,8), %r13
	shrq	$3, %rbx
	xorq	%r13, %rbx
	addq	%rbp, %rbx
	movq	%rbp, %r13
	shlq	$4, %r13
	shrq	$4, %rbp
	xorq	%r13, %rbp
	addq	%rsi, %rbp
	movq	%rsi, %r13
	shlq	$5, %r13
	shrq	$5, %rsi
	xorq	%r13, %rsi
	addq	%r11, %rsi
	leaq	(%r11,%r11), %r13
	shrq	$6, %r11
	xorq	%r13, %r11
	addq	%rax, %r11
	leaq	(,%rax,4), %r13
	shrq	$7, %rax
	xorq	%r13, %rax
	addq	%rdi, %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	leaq	(,%rdi,8), %r13
	shrq	$8, %rdi
	xorq	%r13, %rdi
	movq	-88(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %rdi
	movq	%r13, %rax
	shlq	$4, %rax
	shrq	$9, %r13
	xorq	%rax, %r13
	movq	%r13, -128(%rsp)                # 8-byte Spill
	leaq	(%r8,%r13), %rax
	movq	-112(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rax), %r13
	addq	$2, %r13
	movq	%r13, -88(%rsp)                 # 8-byte Spill
	movq	%r8, -80(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r8), %r8
	movq	%r9, (%rsp)                     # 8-byte Spill
	leaq	1(%rdx,%r9), %r9
	movq	-96(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rdx,%rax), %rcx
	movq	%r10, -8(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r10), %r13
	movq	%r12, -16(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r12), %r12
	movq	%r15, -24(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r15), %r15
	movq	%r14, -32(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r14), %r14
	movq	%rbx, -40(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbx), %rbx
	movq	%rbp, -48(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbp), %rbp
	movq	%rsi, -56(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rsi), %rsi
	movq	%r11, -64(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r11), %r11
	movq	-104(%rsp), %rax                # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rdi, -72(%rsp)                 # 8-byte Spill
	addq	%rdx, %rdi
	incq	%rdi
	movq	-120(%rsp), %r10                # 8-byte Reload
	addq	%rdx, %r10
	incq	%r10
	incq	%rdx
	addq	$2, -112(%rsp)                  # 8-byte Folded Spill
	cmpq	$-1, %r10
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	-112(%rsp), %rax                # 8-byte Folded Reload
	movq	%rax, %r8
	movq	-72(%rsp), %rdi                 # 8-byte Reload
	addq	%rdx, %rdi
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	%rdx, %rax
	movq	-64(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	movq	-56(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	-48(%rsp), %rbp                 # 8-byte Reload
	addq	%rdx, %rbp
	movq	-40(%rsp), %rbx                 # 8-byte Reload
	addq	%rdx, %rbx
	movq	-32(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	movq	-24(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	movq	-16(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	movq	-8(%rsp), %r10                  # 8-byte Reload
	addq	%rdx, %r10
	movq	-96(%rsp), %rcx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	(%rsp), %r9                     # 8-byte Reload
	addq	%rdx, %r9
	movq	-80(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %rdx
	addq	%r13, %r8
	movq	%r8, -128(%rsp)                 # 8-byte Spill
	movq	%rdx, %r8
	movq	%r10, %r13
	movq	-128(%rsp), %r10                # 8-byte Reload
.LBB0_4:                                # %for.cond.cleanup
	leaq	(%r8,%r8,2), %rdx
	leaq	(%r9,%r9,4), %r8
	xorq	%rdx, %r8
	leaq	(,%rcx,8), %rdx
	subq	%rcx, %rdx
	leaq	(,%r13,8), %rcx
	addq	%r13, %rcx
	xorq	%rdx, %rcx
	xorq	%r8, %rcx
	leaq	(%r12,%r12,4), %rdx
	leaq	(%r12,%rdx,2), %rdx
	leaq	(%r15,%r15,2), %r8
	leaq	(%r15,%r8,4), %r8
	xorq	%rdx, %r8
	xorq	%rcx, %r8
	leaq	(%r14,%r14,4), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	movq	%rbx, %rdx
	shlq	$4, %rdx
	addq	%rbx, %rdx
	xorq	%rcx, %rdx
	leaq	(,%rbp,8), %rcx
	addq	%rbp, %rcx
	leaq	(,%rcx,2), %rcx
	addq	%rbp, %rcx
	xorq	%rdx, %rcx
	xorq	%r8, %rcx
	leaq	(%rsi,%rsi,4), %rdx
	leaq	(%rsi,%rdx,4), %rdx
	leaq	(%r11,%r11,2), %rsi
	shlq	$3, %rsi
	subq	%r11, %rsi
	xorq	%rdx, %rsi
	leaq	(%rax,%rax,4), %rax
	leaq	(%rax,%rax,4), %rax
	xorq	%rsi, %rax
	leaq	(%rdi,%rdi,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rax, %rdx
	xorq	%rcx, %rdx
	leaq	(%r10,%r10,8), %rax
	leaq	(%rax,%rax,2), %rax
	addq	%r10, %r10
	addq	%rax, %r10
	xorq	%rdx, %r10
	movq	%r10, %rax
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
