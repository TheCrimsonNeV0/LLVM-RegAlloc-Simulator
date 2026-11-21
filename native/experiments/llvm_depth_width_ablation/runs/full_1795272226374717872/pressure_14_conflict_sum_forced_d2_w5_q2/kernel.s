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
	subq	$16, %rsp
	.cfi_def_cfa_offset 72
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rdi, %r10
	leaq	(%rsi,%rsi,8), %rax
	movq	(%rdx), %r8
	addq	%rax, %r8
	movq	%rsi, %r13
	shlq	$4, %r13
	addq	%rsi, %r13
	movq	8(%rdx), %r9
	addq	%r13, %r9
	movq	16(%rdx), %rcx
	addq	%rax, %rcx
	leaq	(%rsi,%rsi,2), %rbx
	movq	24(%rdx), %rdi
	addq	%rbx, %rdi
	movq	32(%rdx), %r12
	addq	%r13, %r12
	movq	40(%rdx), %r15
	addq	%r13, %r15
	movq	48(%rdx), %r14
	addq	%r13, %r14
	movq	56(%rdx), %r11
	addq	%r13, %r11
	movq	%r11, -128(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,4), %rbp
	addq	64(%rdx), %rbp
	movq	72(%rdx), %rsi
	addq	%rbx, %rsi
	movq	80(%rdx), %r11
	addq	%rbx, %r11
	addq	88(%rdx), %rax
	addq	96(%rdx), %rbx
	addq	104(%rdx), %r13
	lock		orl	$0, -64(%rsp)
	movq	%r10, -104(%rsp)                # 8-byte Spill
	testq	%r10, %r10
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	-104(%rsp)                      # 8-byte Folded Spill
	movq	$-1, %rdx
	movq	$-2, -120(%rsp)                 # 8-byte Folded Spill
	movq	%r13, -88(%rsp)                 # 8-byte Spill
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
	movq	%r15, %rcx
	movq	-128(%rsp), %r15                # 8-byte Reload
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
	movq	-96(%rsp), %r10                 # 8-byte Reload
	addq	%r10, %r9
	leaq	(,%r10,8), %r13
	shrq	$5, %r10
	xorq	%r13, %r10
	addq	%rdi, %r10
	movq	%r10, -128(%rsp)                # 8-byte Spill
	movq	%rdi, %r10
	shlq	$4, %r10
	shrq	$6, %rdi
	xorq	%r10, %rdi
	movq	%rdi, %r10
	addq	%r12, %r10
	movq	%r12, %rdi
	shlq	$5, %rdi
	shrq	$7, %r12
	xorq	%rdi, %r12
	addq	%rcx, %r12
	leaq	(%rcx,%rcx), %rdi
	shrq	$8, %rcx
	xorq	%rdi, %rcx
	addq	%r14, %rcx
	leaq	(,%r14,4), %rdi
	shrq	$9, %r14
	xorq	%rdi, %r14
	addq	%r15, %r14
	leaq	(,%r15,8), %rdi
	shrq	$3, %r15
	xorq	%rdi, %r15
	addq	%rbp, %r15
	movq	%rbp, %rdi
	shlq	$4, %rdi
	shrq	$4, %rbp
	xorq	%rdi, %rbp
	addq	%rsi, %rbp
	movq	%rsi, %rdi
	shlq	$5, %rdi
	shrq	$5, %rsi
	xorq	%rdi, %rsi
	addq	%r11, %rsi
	leaq	(%r11,%r11), %rdi
	shrq	$6, %r11
	xorq	%rdi, %r11
	addq	%rax, %r11
	leaq	(,%rax,4), %rdi
	shrq	$7, %rax
	xorq	%rdi, %rax
	addq	%rbx, %rax
	leaq	(,%rbx,8), %rdi
	shrq	$8, %rbx
	xorq	%rdi, %rbx
	movq	-88(%rsp), %r13                 # 8-byte Reload
	addq	%r13, %rbx
	movq	%r13, %rdi
	shlq	$4, %rdi
	shrq	$9, %r13
	xorq	%rdi, %r13
	movq	%r13, -80(%rsp)                 # 8-byte Spill
	leaq	(%r8,%r13), %rdi
	movq	-120(%rsp), %r13                # 8-byte Reload
	addq	%r13, %rdi
	addq	$2, %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	movq	%r8, 8(%rsp)                    # 8-byte Spill
	leaq	1(%rdx,%r8), %r8
	movq	%r9, (%rsp)                     # 8-byte Spill
	leaq	1(%rdx,%r9), %r9
	movq	-128(%rsp), %rdi                # 8-byte Reload
	leaq	1(%rdx,%rdi), %rdi
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	%r10, -8(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r10), %rdi
	movq	%r12, -16(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r12), %r12
	movq	%rcx, -24(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rcx), %rcx
	movq	%r14, -32(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r14), %r14
	movq	%r15, -112(%rsp)                # 8-byte Spill
	leaq	1(%rdx,%r15), %r15
	movq	%rbp, -40(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbp), %rbp
	movq	%rsi, -48(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rsi), %rsi
	movq	%r11, -56(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r11), %r11
	movq	%rax, -64(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rax), %rax
	movq	%rbx, -72(%rsp)                 # 8-byte Spill
	addq	%rdx, %rbx
	incq	%rbx
	movq	-104(%rsp), %r10                # 8-byte Reload
	addq	%rdx, %r10
	incq	%r10
	incq	%rdx
	addq	$2, %r13
	movq	%r13, -120(%rsp)                # 8-byte Spill
	cmpq	$-1, %r10
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-80(%rsp), %r13                 # 8-byte Reload
	addq	-120(%rsp), %r13                # 8-byte Folded Reload
	movq	-72(%rsp), %rbx                 # 8-byte Reload
	addq	%rdx, %rbx
	movq	-64(%rsp), %rax                 # 8-byte Reload
	addq	%rdx, %rax
	movq	-56(%rsp), %r11                 # 8-byte Reload
	addq	%rdx, %r11
	movq	-48(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	-40(%rsp), %rbp                 # 8-byte Reload
	addq	%rdx, %rbp
	addq	%rdx, -112(%rsp)                # 8-byte Folded Spill
	movq	-32(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	movq	-24(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	movq	-16(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	movq	-8(%rsp), %r10                  # 8-byte Reload
	addq	%rdx, %r10
	movq	-128(%rsp), %rcx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	(%rsp), %r9                     # 8-byte Reload
	addq	%rdx, %r9
	movq	8(%rsp), %rdi                   # 8-byte Reload
	addq	%rdi, %rdx
	addq	%rdi, %r13
	movq	%rdx, %r8
	movq	%r10, %rdi
	movq	-112(%rsp), %rdx                # 8-byte Reload
	jmp	.LBB0_3
.LBB0_1:
	movq	-128(%rsp), %rdx                # 8-byte Reload
.LBB0_3:                                # %for.cond.cleanup
	leaq	(%r8,%r8,2), %r8
	leaq	(%r9,%r9,4), %r9
	xorq	%r8, %r9
	leaq	(,%rcx,8), %r8
	subq	%rcx, %r8
	leaq	(%rdi,%rdi,8), %rcx
	xorq	%r8, %rcx
	xorq	%r9, %rcx
	leaq	(%r12,%r12,4), %rdi
	leaq	(%r12,%rdi,2), %rdi
	leaq	(%r15,%r15,2), %r8
	leaq	(%r15,%r8,4), %r8
	xorq	%rdi, %r8
	xorq	%rcx, %r8
	leaq	(%r14,%r14,4), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	movq	%rdx, %rdi
	shlq	$4, %rdi
	addq	%rdx, %rdi
	xorq	%rcx, %rdi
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
	leaq	(,%r13,8), %rax
	addq	%r13, %rax
	leaq	(%rax,%rax,2), %rax
	addq	%r13, %r13
	addq	%rax, %r13
	xorq	%rdx, %r13
	movq	%r13, %rax
	addq	$16, %rsp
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
