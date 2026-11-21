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
	movq	%rdi, -128(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,8), %r13
	movq	(%rdx), %rbp
	addq	%r13, %rbp
	movq	%rsi, %rdi
	shlq	$4, %rdi
	addq	%rsi, %rdi
	movq	8(%rdx), %r11
	addq	%rdi, %r11
	movq	16(%rdx), %rcx
	addq	%r13, %rcx
	leaq	(%rsi,%rsi,2), %r8
	movq	24(%rdx), %rsi
	addq	%r8, %rsi
	movq	32(%rdx), %r12
	addq	%rdi, %r12
	movq	40(%rdx), %r15
	addq	%rdi, %r15
	movq	48(%rdx), %r14
	addq	%rdi, %r14
	movq	56(%rdx), %rbx
	addq	%rdi, %rbx
	leaq	(%r9,%r9,4), %r10
	addq	64(%rdx), %r10
	movq	72(%rdx), %r9
	addq	%r8, %r9
	movq	80(%rdx), %rax
	addq	%r8, %rax
	addq	88(%rdx), %r13
	addq	96(%rdx), %r8
	addq	104(%rdx), %rdi
	lock		orl	$0, -64(%rsp)
	cmpq	$0, -128(%rsp)                  # 8-byte Folded Reload
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
	negq	-128(%rsp)                      # 8-byte Folded Spill
	movq	$-1, %rdx
	movq	$-2, -120(%rsp)                 # 8-byte Folded Spill
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(,%rbp,2), %rdi
	shrq	$3, %rbp
	xorq	%rdi, %rbp
	addq	%r11, %rbp
	leaq	(,%r11,4), %rdi
	shrq	$4, %r11
	xorq	%rdi, %r11
	addq	%rcx, %r11
	leaq	(,%rcx,8), %rdi
	shrq	$5, %rcx
	xorq	%rdi, %rcx
	addq	%rsi, %rcx
	movq	%rcx, -104(%rsp)                # 8-byte Spill
	movq	%rsi, %rdi
	shlq	$4, %rdi
	shrq	$6, %rsi
	xorq	%rdi, %rsi
	addq	%r12, %rsi
	movq	%r12, %rdi
	shlq	$5, %rdi
	shrq	$7, %r12
	xorq	%rdi, %r12
	addq	%r15, %r12
	leaq	(%r15,%r15), %rdi
	shrq	$8, %r15
	xorq	%rdi, %r15
	addq	%r14, %r15
	leaq	(,%r14,4), %rdi
	shrq	$9, %r14
	xorq	%rdi, %r14
	addq	%rbx, %r14
	leaq	(,%rbx,8), %rdi
	shrq	$3, %rbx
	xorq	%rdi, %rbx
	addq	%r10, %rbx
	movq	%r10, %rdi
	shlq	$4, %rdi
	shrq	$4, %r10
	xorq	%rdi, %r10
	addq	%r9, %r10
	movq	%r9, %rdi
	shlq	$5, %rdi
	shrq	$5, %r9
	xorq	%rdi, %r9
	addq	%rax, %r9
	leaq	(%rax,%rax), %rdi
	shrq	$6, %rax
	xorq	%rdi, %rax
	addq	%r13, %rax
	movq	%rax, -112(%rsp)                # 8-byte Spill
	leaq	(,%r13,4), %rdi
	shrq	$7, %r13
	xorq	%rdi, %r13
	addq	%r8, %r13
	leaq	(,%r8,8), %rdi
	shrq	$8, %r8
	xorq	%rdi, %r8
	movq	-96(%rsp), %rdi                 # 8-byte Reload
	addq	%rdi, %r8
	movq	%rdi, %rax
	shlq	$4, %rax
	shrq	$9, %rdi
	xorq	%rax, %rdi
	movq	%rdi, -88(%rsp)                 # 8-byte Spill
	leaq	(%rdi,%rbp), %rax
	movq	-120(%rsp), %rcx                # 8-byte Reload
	leaq	(%rcx,%rax), %rdi
	addq	$2, %rdi
	movq	%rdi, -96(%rsp)                 # 8-byte Spill
	movq	%rbp, (%rsp)                    # 8-byte Spill
	leaq	1(%rdx,%rbp), %rbp
	movq	%r11, -8(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r11), %r11
	movq	-104(%rsp), %rax                # 8-byte Reload
	leaq	1(%rdx,%rax), %rcx
	movq	%rsi, -16(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rsi), %rsi
	movq	%r12, -24(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r12), %r12
	movq	%r15, -32(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r15), %r15
	movq	%r14, -40(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r14), %r14
	movq	%rbx, -48(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%rbx), %rbx
	movq	%r10, -56(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r10), %r10
	movq	%r9, -64(%rsp)                  # 8-byte Spill
	leaq	1(%rdx,%r9), %r9
	movq	-112(%rsp), %rax                # 8-byte Reload
	leaq	1(%rdx,%rax), %rax
	movq	%r13, -72(%rsp)                 # 8-byte Spill
	leaq	1(%rdx,%r13), %r13
	movq	%r8, -80(%rsp)                  # 8-byte Spill
	addq	%rdx, %r8
	incq	%r8
	movq	-128(%rsp), %rdi                # 8-byte Reload
	addq	%rdx, %rdi
	incq	%rdi
	incq	%rdx
	addq	$2, -120(%rsp)                  # 8-byte Folded Spill
	cmpq	$-1, %rdi
	jne	.LBB0_2
# %bb.3:                                # %for.cond.cleanup.loopexit
	movq	-88(%rsp), %rdi                 # 8-byte Reload
	addq	-120(%rsp), %rdi                # 8-byte Folded Reload
	movq	-80(%rsp), %r8                  # 8-byte Reload
	addq	%rdx, %r8
	movq	-72(%rsp), %r13                 # 8-byte Reload
	addq	%rdx, %r13
	movq	-112(%rsp), %rax                # 8-byte Reload
	addq	%rdx, %rax
	movq	-64(%rsp), %r9                  # 8-byte Reload
	addq	%rdx, %r9
	movq	-56(%rsp), %r10                 # 8-byte Reload
	addq	%rdx, %r10
	movq	-48(%rsp), %rbx                 # 8-byte Reload
	addq	%rdx, %rbx
	movq	-40(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	movq	-32(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	movq	-24(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	movq	-16(%rsp), %rsi                 # 8-byte Reload
	addq	%rdx, %rsi
	movq	-104(%rsp), %rcx                # 8-byte Reload
	addq	%rdx, %rcx
	movq	-8(%rsp), %r11                  # 8-byte Reload
	addq	%rdx, %r11
	movq	(%rsp), %rbp                    # 8-byte Reload
	addq	%rbp, %rdx
	addq	%rbp, %rdi
	movq	%rdx, %rbp
.LBB0_4:                                # %for.cond.cleanup
	leaq	(,%rbp,2), %rdx
	addq	%rbp, %rdx
	leaq	(%r11,%r11,4), %r11
	xorq	%rdx, %r11
	leaq	(,%rcx,8), %rdx
	subq	%rcx, %rdx
	leaq	(%rsi,%rsi,8), %rcx
	xorq	%rdx, %rcx
	xorq	%r11, %rcx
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
	leaq	(%rax,%rax,2), %rsi
	shlq	$3, %rsi
	subq	%rax, %rsi
	xorq	%rdx, %rsi
	leaq	(,%r13,4), %rax
	addq	%r13, %rax
	leaq	(%rax,%rax,4), %rax
	xorq	%rsi, %rax
	leaq	(%r8,%r8,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rax, %rdx
	xorq	%rcx, %rdx
	leaq	(%rdi,%rdi,8), %rax
	leaq	(%rax,%rax,2), %rax
	addq	%rdi, %rdi
	addq	%rax, %rdi
	xorq	%rdx, %rdi
	movq	%rdi, %rax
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
