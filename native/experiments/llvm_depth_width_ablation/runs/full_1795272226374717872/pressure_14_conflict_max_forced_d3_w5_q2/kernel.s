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
	movq	%rdx, %r13
	movq	%rsi, %r9
	movq	%rdi, -128(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,8), %r11
	movq	(%rdx), %rdi
	addq	%r11, %rdi
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	8(%rdx), %rdx
	addq	%rax, %rdx
	movq	16(%r13), %rcx
	addq	%r11, %rcx
	leaq	(%rsi,%rsi,2), %rbp
	movq	24(%r13), %rsi
	addq	%rbp, %rsi
	movq	32(%r13), %r12
	addq	%rax, %r12
	movq	40(%r13), %r15
	addq	%rax, %r15
	movq	48(%r13), %r14
	addq	%rax, %r14
	movq	56(%r13), %rbx
	addq	%rax, %rbx
	leaq	(%r9,%r9,4), %r10
	addq	64(%r13), %r10
	movq	72(%r13), %r9
	movq	%r13, %r8
	addq	%rbp, %r9
	movq	80(%r13), %r13
	addq	%rbp, %r13
	addq	88(%r8), %r11
	addq	96(%r8), %rbp
	addq	104(%r8), %rax
	lock		orl	$0, -64(%rsp)
	cmpq	$0, -128(%rsp)                  # 8-byte Folded Reload
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	-128(%rsp)                      # 8-byte Folded Spill
	movq	$-1, %r8
	movq	$-2, -120(%rsp)                 # 8-byte Folded Spill
	movq	%rax, -104(%rsp)                # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%rdi,%rdi), %rax
	shrq	$3, %rdi
	xorq	%rax, %rdi
	addq	%rdx, %rdi
	leaq	(,%rdx,4), %rax
	shrq	$4, %rdx
	xorq	%rax, %rdx
	addq	%rcx, %rdx
	leaq	(,%rcx,8), %rax
	shrq	$5, %rcx
	xorq	%rax, %rcx
	addq	%rsi, %rcx
	movq	%rcx, -112(%rsp)                # 8-byte Spill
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
	addq	%r10, %rbx
	movq	%r10, %rax
	shlq	$4, %rax
	shrq	$4, %r10
	xorq	%rax, %r10
	addq	%r9, %r10
	movq	%r9, %rax
	shlq	$5, %rax
	shrq	$5, %r9
	xorq	%rax, %r9
	addq	%r13, %r9
	leaq	(,%r13,2), %rax
	shrq	$6, %r13
	xorq	%rax, %r13
	addq	%r11, %r13
	leaq	(,%r11,4), %rax
	shrq	$7, %r11
	xorq	%rax, %r11
	addq	%rbp, %r11
	leaq	(,%rbp,8), %rax
	shrq	$8, %rbp
	xorq	%rax, %rbp
	movq	-104(%rsp), %rax                # 8-byte Reload
	addq	%rax, %rbp
	movq	%rax, %rcx
	shlq	$4, %rcx
	shrq	$9, %rax
	xorq	%rcx, %rax
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	addq	%rdi, %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	leaq	2(%rcx,%rax), %rax
	movq	%rax, -104(%rsp)                # 8-byte Spill
	movq	%rdi, (%rsp)                    # 8-byte Spill
	leaq	1(%r8,%rdi), %rdi
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	leaq	1(%r8,%rdx), %rdx
	movq	-112(%rsp), %rax                # 8-byte Reload
	leaq	1(%r8,%rax), %rcx
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	leaq	1(%r8,%rsi), %rsi
	movq	%r12, -24(%rsp)                 # 8-byte Spill
	leaq	1(%r8,%r12), %r12
	movq	%r15, -32(%rsp)                 # 8-byte Spill
	leaq	1(%r8,%r15), %r15
	movq	%r14, -40(%rsp)                 # 8-byte Spill
	leaq	1(%r8,%r14), %r14
	movq	%rbx, -48(%rsp)                 # 8-byte Spill
	leaq	1(%r8,%rbx), %rbx
	movq	%r10, -56(%rsp)                 # 8-byte Spill
	leaq	1(%r8,%r10), %r10
	movq	%r9, -64(%rsp)                  # 8-byte Spill
	leaq	1(%r8,%r9), %r9
	movq	%r13, -72(%rsp)                 # 8-byte Spill
	leaq	1(%r8,%r13), %r13
	movq	%r11, -80(%rsp)                 # 8-byte Spill
	leaq	1(%r8,%r11), %r11
	movq	%rbp, -88(%rsp)                 # 8-byte Spill
	addq	%r8, %rbp
	incq	%rbp
	movq	-128(%rsp), %rax                # 8-byte Reload
	addq	%r8, %rax
	incq	%rax
	incq	%r8
	addq	$2, -120(%rsp)                  # 8-byte Folded Spill
	cmpq	$-1, %rax
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-96(%rsp), %rax                 # 8-byte Reload
	addq	-120(%rsp), %rax                # 8-byte Folded Reload
	movq	-88(%rsp), %rbp                 # 8-byte Reload
	addq	%r8, %rbp
	movq	-80(%rsp), %r11                 # 8-byte Reload
	addq	%r8, %r11
	movq	-72(%rsp), %r13                 # 8-byte Reload
	addq	%r8, %r13
	movq	-64(%rsp), %r9                  # 8-byte Reload
	addq	%r8, %r9
	movq	-56(%rsp), %r10                 # 8-byte Reload
	addq	%r8, %r10
	movq	-48(%rsp), %rbx                 # 8-byte Reload
	addq	%r8, %rbx
	movq	-40(%rsp), %r14                 # 8-byte Reload
	addq	%r8, %r14
	movq	-32(%rsp), %r15                 # 8-byte Reload
	addq	%r8, %r15
	movq	-24(%rsp), %r12                 # 8-byte Reload
	addq	%r8, %r12
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	addq	%r8, %rsi
	movq	-112(%rsp), %rcx                # 8-byte Reload
	addq	%r8, %rcx
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	addq	%r8, %rdx
	movq	(%rsp), %rdi                    # 8-byte Reload
	addq	%rdi, %r8
	addq	%rdi, %rax
	movq	%r8, %rdi
.LBB0_4:                                # %for.cond.cleanup
	leaq	(%rdi,%rdi,2), %rdi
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
	leaq	(%r10,%r10,8), %rcx
	leaq	(%r10,%rcx,2), %rcx
	xorq	%rdx, %rcx
	xorq	%rsi, %rcx
	leaq	(%r9,%r9,4), %rdx
	leaq	(%r9,%rdx,4), %rdx
	leaq	(,%r13,2), %rsi
	addq	%r13, %rsi
	shlq	$3, %rsi
	subq	%r13, %rsi
	xorq	%rdx, %rsi
	leaq	(%r11,%r11,4), %rdx
	leaq	(%rdx,%rdx,4), %rdx
	xorq	%rsi, %rdx
	leaq	(,%rbp,8), %rsi
	addq	%rbp, %rsi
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
