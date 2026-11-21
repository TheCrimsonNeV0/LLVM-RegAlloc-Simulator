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
	movq	%rcx, -128(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rbx
	movq	24(%rdx), %r13
	addq	%rbx, %r13
	movq	32(%rdx), %r12
	addq	%r10, %r12
	movq	40(%rdx), %r15
	addq	%r10, %r15
	movq	48(%rdx), %r14
	addq	%r10, %r14
	movq	56(%rdx), %rcx
	addq	%r10, %rcx
	leaq	(%rsi,%rsi,4), %rbp
	addq	64(%rdx), %rbp
	movq	72(%rdx), %rsi
	addq	%rbx, %rsi
	movq	80(%rdx), %r11
	addq	%rbx, %r11
	addq	88(%rdx), %rax
	addq	96(%rdx), %rbx
	addq	104(%rdx), %r10
	lock		orl	$0, -64(%rsp)
	movq	%rdi, -104(%rsp)                # 8-byte Spill
	testq	%rdi, %rdi
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	-104(%rsp)                      # 8-byte Folded Spill
	movq	$-1, %rdx
	movq	$-2, -112(%rsp)                 # 8-byte Folded Spill
	movq	%r10, -88(%rsp)                 # 8-byte Spill
	movq	-128(%rsp), %rdi                # 8-byte Reload
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r8,%r8), %r10
	shrq	$3, %r8
	xorq	%r10, %r8
	addq	%r9, %r8
	leaq	(,%r9,4), %r10
	shrq	$4, %r9
	xorq	%r10, %r9
	addq	%rdi, %r9
	leaq	(,%rdi,8), %r10
	shrq	$5, %rdi
	xorq	%r10, %rdi
	addq	%r13, %rdi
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
	addq	%rcx, %r14
	leaq	(,%rcx,8), %r13
	shrq	$3, %rcx
	xorq	%r13, %rcx
	addq	%rbp, %rcx
	movq	%rcx, -128(%rsp)                # 8-byte Spill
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
	addq	%rbx, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	leaq	(,%rbx,8), %r13
	shrq	$8, %rbx
	xorq	%r13, %rbx
	movq	-88(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %rbx
	movq	%r13, %rax
	shlq	$4, %rax
	shrq	$9, %r13
	xorq	%rax, %r13
	movq	%r13, -120(%rsp)                # 8-byte Spill
	leaq	(%r8,%r13), %rax
	movq	-112(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rax), %r13
	addq	$2, %r13
	movq	%r13, -88(%rsp)                 # 8-byte Spill
	movq	%r8, (%rsp)                     # 8-byte Spill
	leaq	1(%rdx,%r8), %r8
	movq	%r9, -8(%rsp)                   # 8-byte Spill
	leaq	1(%rdx,%r9), %r9
	movq	%rdi, -16(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rdi), %rdi
	movq	%r10, -24(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r10), %r13
	movq	%r12, -32(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r12), %r12
	movq	%r15, -40(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r15), %r15
	movq	%r14, -48(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r14), %r14
	movq	-128(%rsp), %rax                # 8-byte Reload
	leaq	1(%rdx,%rax), %rcx
	movq	%rbp, -56(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbp), %rbp
	movq	%rsi, -64(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rsi), %rsi
	movq	%r11, -72(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r11), %r11
	movq	-96(%rsp), %rax                 # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%rbx, -80(%rsp)                 # 8-byte Spill
	addq	%rdx, %rbx
	incq	%rbx
	movq	-104(%rsp), %r10                # 8-byte Reload
	addq	%rdx, %r10
	incq	%r10
	incq	%rdx
	addq	$2, -112(%rsp)                  # 8-byte Folded Spill
	cmpq	$-1, %r10
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-120(%rsp), %rax                # 8-byte Reload
	addq	-112(%rsp), %rax                # 8-byte Folded Reload
	movq	%rax, %r8
	movq	-80(%rsp), %rbx                 # 8-byte Reload
	addq	%rdx, %rbx
	movq	-96(%rsp), %rax                 # 8-byte Reload
	addq	%rdx, %rax
	movq	-72(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	movq	-64(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	-56(%rsp), %rbp                 # 8-byte Reload
	addq	%rdx, %rbp
	movq	-128(%rsp), %rdi                # 8-byte Reload
	addq	%rdx, %rdi
	movq	-48(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	movq	-40(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	movq	-32(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	movq	-24(%rsp), %r10                 # 8-byte Reload
	addq	%rdx, %r10
	movq	-16(%rsp), %rcx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	-8(%rsp), %r9                   # 8-byte Reload
	addq	%rdx, %r9
	movq	(%rsp), %r13                    # 8-byte Reload
	addq	%r13, %rdx
	addq	%r13, %r8
	movq	%r8, -120(%rsp)                 # 8-byte Spill
	movq	%rdx, %r8
	movq	%rcx, %rdx
	movq	%r10, %r13
	movq	%rdi, %rcx
	movq	-120(%rsp), %r10                # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	-128(%rsp), %rdx                # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%r8,%r8,2), %rdi
	leaq	(%r9,%r9,4), %r8
	xorq	%rdi, %r8
	leaq	(,%rdx,8), %rdi
	subq	%rdx, %rdi
	leaq	(,%r13,8), %rdx
	addq	%r13, %rdx
	xorq	%rdi, %rdx
	xorq	%r8, %rdx
	leaq	(%r12,%r12,4), %rdi
	leaq	(%r12,%rdi,2), %rdi
	leaq	(%r15,%r15,2), %r8
	leaq	(%r15,%r8,4), %r8
	xorq	%rdi, %r8
	xorq	%rdx, %r8
	leaq	(%r14,%r14,4), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	movq	%rcx, %rdi
	shlq	$4, %rdi
	addq	%rcx, %rdi
	xorq	%rdx, %rdi
	leaq	(,%rbp,8), %rcx
	addq	%rbp, %rcx
	leaq	(,%rcx,2), %rcx
	addq	%rbp, %rcx
	xorq	%rdi, %rcx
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
	leaq	(%rbx,%rbx,8), %rdx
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
