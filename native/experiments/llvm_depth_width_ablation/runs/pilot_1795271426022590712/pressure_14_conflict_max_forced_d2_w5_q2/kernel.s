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
	movq	%rdx, %rbp
	movq	%rsi, %r9
	movq	%rdi, -120(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,8), %r11
	movq	(%rdx), %r8
	addq	%r11, %r8
	movq	%rsi, %r10
	shlq	$4, %r10
	addq	%rsi, %r10
	movq	8(%rdx), %rdx
	addq	%r10, %rdx
	movq	16(%rbp), %rcx
	addq	%r11, %rcx
	leaq	(%rsi,%rsi,2), %rax
	movq	24(%rbp), %rsi
	addq	%rax, %rsi
	movq	32(%rbp), %r12
	addq	%r10, %r12
	movq	40(%rbp), %r15
	addq	%r10, %r15
	movq	48(%rbp), %r14
	addq	%r10, %r14
	movq	56(%rbp), %rbx
	addq	%r10, %rbx
	leaq	(%r9,%r9,4), %r9
	addq	64(%rbp), %r9
	movq	72(%rbp), %r13
	movq	%rbp, %rdi
	addq	%rax, %r13
	movq	80(%rbp), %rbp
	addq	%rax, %rbp
	addq	88(%rdi), %r11
	addq	96(%rdi), %rax
	addq	104(%rdi), %r10
	lock		orl	$0, -64(%rsp)
	cmpq	$0, -120(%rsp)                  # 8-byte Folded Reload
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	-120(%rsp)                      # 8-byte Folded Spill
	movq	%r10, -88(%rsp)                 # 8-byte Spill
	movq	$-1, %r10
	movq	$-2, -112(%rsp)                 # 8-byte Folded Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r8,%r8), %rdi
	shrq	$3, %r8
	xorq	%rdi, %r8
	addq	%rdx, %r8
	leaq	(,%rdx,4), %rdi
	shrq	$4, %rdx
	xorq	%rdi, %rdx
	movq	%rdx, %rdi
	addq	%rcx, %rdi
	leaq	(,%rcx,8), %rdx
	shrq	$5, %rcx
	xorq	%rdx, %rcx
	addq	%rsi, %rcx
	movq	%rcx, -96(%rsp)                 # 8-byte Spill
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
	addq	%r13, %r9
	movq	%r13, %rdx
	shlq	$5, %rdx
	shrq	$5, %r13
	xorq	%rdx, %r13
	addq	%rbp, %r13
	leaq	(,%rbp,2), %rdx
	shrq	$6, %rbp
	xorq	%rdx, %rbp
	addq	%r11, %rbp
	leaq	(,%r11,4), %rdx
	shrq	$7, %r11
	xorq	%rdx, %r11
	addq	%rax, %r11
	leaq	(,%rax,8), %rdx
	shrq	$8, %rax
	xorq	%rdx, %rax
	movq	-88(%rsp), %rdx                 # 8-byte Reload
	addq	%rdx, %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	%rdx, %rcx
	shlq	$4, %rcx
	shrq	$9, %rdx
	xorq	%rcx, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	leaq	(%r8,%rdx), %rcx
	movq	-112(%rsp), %rax                # 8-byte Reload
	leaq	(%rax,%rcx), %rdx
	addq	$2, %rdx
	movq	%rdx, -88(%rsp)                 # 8-byte Spill
	movq	%r8, -8(%rsp)                   # 8-byte Spill
	leaq	1(%r10,%r8), %r8
	leaq	1(%r10,%rdi), %rdx
	movq	-96(%rsp), %rcx                 # 8-byte Reload
	leaq	1(%r10,%rcx), %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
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
	movq	%r13, -64(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r13), %r13
	movq	%rbp, -72(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%rbp), %rbp
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	leaq	1(%r10,%r11), %r11
	movq	-104(%rsp), %rax                # 8-byte Reload
	leaq	1(%r10,%rax), %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	addq	%r10, %rcx
	incq	%rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	8(%rsp), %rcx                   # 8-byte Reload
	incq	%r10
	addq	$2, -112(%rsp)                  # 8-byte Folded Spill
	cmpq	$-1, (%rsp)                     # 8-byte Folded Reload
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	-112(%rsp), %rax                # 8-byte Folded Reload
	movq	%rax, %rdx
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	%r10, %rax
	movq	-80(%rsp), %r11                 # 8-byte Reload
	addq	%r10, %r11
	movq	-72(%rsp), %rbp                 # 8-byte Reload
	addq	%r10, %rbp
	movq	-64(%rsp), %r13                 # 8-byte Reload
	addq	%r10, %r13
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
	movq	-96(%rsp), %rcx                 # 8-byte Reload
	addq	%r10, %rcx
	addq	%r10, %rdi
	movq	-8(%rsp), %r8                   # 8-byte Reload
	addq	%r8, %r10
	addq	%r8, %rdx
	movq	%rdx, -128(%rsp)                # 8-byte Spill
	movq	%r10, %r8
	movq	%rdi, %rdx
	movq	-128(%rsp), %r10                # 8-byte Reload
.LBB0_4:                                # %for.cond.cleanup
	leaq	(%r8,%r8,2), %rdi
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%rdi, %rdx
	leaq	(,%rcx,8), %rdi
	subq	%rcx, %rdi
	leaq	(%rsi,%rsi,8), %rcx
	xorq	%rdi, %rcx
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
	leaq	(,%r13,4), %rdx
	addq	%r13, %rdx
	leaq	(,%rdx,4), %rdx
	addq	%r13, %rdx
	leaq	(,%rbp,2), %rsi
	addq	%rbp, %rsi
	shlq	$3, %rsi
	subq	%rbp, %rsi
	xorq	%rdx, %rsi
	leaq	(%r11,%r11,4), %rdx
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%rsi, %rdx
	leaq	(%rax,%rax,8), %rax
	leaq	(%rax,%rax,2), %rax
	xorq	%rdx, %rax
	xorq	%rcx, %rax
	leaq	(%r10,%r10,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%r10, %r10
	addq	%rcx, %r10
	xorq	%rax, %r10
	movq	%r10, %rax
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
