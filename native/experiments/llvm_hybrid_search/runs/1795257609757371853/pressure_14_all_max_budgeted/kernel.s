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
	movq	%rdi, -128(%rsp)                # 8-byte Spill
	leaq	(%rsi,%rsi,8), %rcx
	movq	(%rdx), %r13
	addq	%rcx, %r13
	movq	%rsi, %rax
	shlq	$4, %rax
	addq	%rsi, %rax
	movq	8(%rdx), %rbp
	addq	%rax, %rbp
	movq	16(%rdx), %r11
	addq	%rcx, %r11
	leaq	(%rsi,%rsi,2), %r8
	movq	24(%rdx), %rdi
	addq	%r8, %rdi
	movq	32(%rdx), %r12
	addq	%rax, %r12
	movq	40(%rdx), %r15
	addq	%rax, %r15
	movq	48(%rdx), %r14
	addq	%rax, %r14
	movq	56(%rdx), %rbx
	addq	%rax, %rbx
	leaq	(%rsi,%rsi,4), %r10
	addq	64(%rdx), %r10
	movq	72(%rdx), %r9
	addq	%r8, %r9
	movq	80(%rdx), %rsi
	addq	%r8, %rsi
	addq	88(%rdx), %rcx
	addq	96(%rdx), %r8
	addq	104(%rdx), %rax
	lock		orl	$0, -64(%rsp)
	cmpq	$0, -128(%rsp)                  # 8-byte Folded Reload
	je	.LBB0_1
# %bb.4:                                # %for.body.preheader
	negq	-128(%rsp)                      # 8-byte Folded Spill
	movq	$-1, -120(%rsp)                 # 8-byte Folded Spill
	movq	$-2, -112(%rsp)                 # 8-byte Folded Spill
	movq	%rax, -96(%rsp)                 # 8-byte Spill
	movq	%r8, %rax
	movq	%rcx, %r8
	movq	%rsi, %rcx
	.p2align	4
.LBB0_5:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(,%r13,2), %rsi
	shrq	$3, %r13
	xorq	%rsi, %r13
	addq	%rbp, %r13
	leaq	(,%rbp,4), %rsi
	shrq	$4, %rbp
	xorq	%rsi, %rbp
	addq	%r11, %rbp
	movq	%rbp, -104(%rsp)                # 8-byte Spill
	leaq	(,%r11,8), %rsi
	shrq	$5, %r11
	xorq	%rsi, %r11
	addq	%rdi, %r11
	movq	%rdi, %rsi
	shlq	$4, %rsi
	shrq	$6, %rdi
	xorq	%rsi, %rdi
	addq	%r12, %rdi
	movq	%r12, %rsi
	shlq	$5, %rsi
	shrq	$7, %r12
	xorq	%rsi, %r12
	addq	%r15, %r12
	leaq	(%r15,%r15), %rsi
	shrq	$8, %r15
	xorq	%rsi, %r15
	addq	%r14, %r15
	leaq	(,%r14,4), %rsi
	shrq	$9, %r14
	xorq	%rsi, %r14
	addq	%rbx, %r14
	leaq	(,%rbx,8), %rsi
	shrq	$3, %rbx
	xorq	%rsi, %rbx
	addq	%r10, %rbx
	movq	%r10, %rsi
	shlq	$4, %rsi
	shrq	$4, %r10
	xorq	%rsi, %r10
	addq	%r9, %r10
	movq	%r9, %rsi
	shlq	$5, %rsi
	shrq	$5, %r9
	xorq	%rsi, %r9
	addq	%rcx, %r9
	leaq	(%rcx,%rcx), %rsi
	shrq	$6, %rcx
	xorq	%rsi, %rcx
	addq	%r8, %rcx
	leaq	(,%r8,4), %rsi
	shrq	$7, %r8
	xorq	%rsi, %r8
	addq	%rax, %r8
	leaq	(,%rax,8), %rsi
	shrq	$8, %rax
	xorq	%rsi, %rax
	movq	-96(%rsp), %rsi                 # 8-byte Reload
	addq	%rsi, %rax
	movq	%rsi, %rbp
	shlq	$4, %rbp
	shrq	$9, %rsi
	xorq	%rbp, %rsi
	movq	%rsi, -88(%rsp)                 # 8-byte Spill
	leaq	(%rsi,%r13), %rbp
	movq	-112(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %rbp
	addq	$2, %rbp
	movq	%rbp, -96(%rsp)                 # 8-byte Spill
	movq	%r13, 8(%rsp)                   # 8-byte Spill
	movq	-120(%rsp), %rsi                # 8-byte Reload
	leaq	1(%rsi,%r13), %r13
	movq	-104(%rsp), %rbp                # 8-byte Reload
	leaq	1(%rsi,%rbp), %rbp
	movq	%r11, (%rsp)                    # 8-byte Spill
	leaq	1(%rsi,%r11), %r11
	movq	%rdi, -8(%rsp)                  # 8-byte Spill
	leaq	1(%rsi,%rdi), %rdi
	movq	%r12, -16(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r12), %r12
	movq	%r15, -24(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r15), %r15
	movq	%r14, -32(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r14), %r14
	movq	%rbx, -40(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rbx), %rbx
	movq	%r10, -48(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%r10), %r10
	movq	%r9, -56(%rsp)                  # 8-byte Spill
	leaq	1(%rsi,%r9), %r9
	movq	%r9, 24(%rsp)                   # 8-byte Spill
	movq	%rcx, -64(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rcx), %rcx
	movq	%r8, -72(%rsp)                  # 8-byte Spill
	leaq	1(%rsi,%r8), %r8
	movq	%rax, -80(%rsp)                 # 8-byte Spill
	leaq	1(%rsi,%rax), %rax
	movq	-128(%rsp), %r9                 # 8-byte Reload
	addq	%rsi, %r9
	incq	%r9
	movq	%r9, 16(%rsp)                   # 8-byte Spill
	movq	24(%rsp), %r9                   # 8-byte Reload
	incq	%rsi
	movq	%rsi, -120(%rsp)                # 8-byte Spill
	addq	$2, %rdx
	movq	%rdx, -112(%rsp)                # 8-byte Spill
	cmpq	$-1, 16(%rsp)                   # 8-byte Folded Reload
	jne	.LBB0_5
# %bb.2:                                # %for.cond.cleanup.loopexit
	movq	-88(%rsp), %rsi                 # 8-byte Reload
	addq	-112(%rsp), %rsi                # 8-byte Folded Reload
	movq	-80(%rsp), %r8                  # 8-byte Reload
	movq	-120(%rsp), %rdx                # 8-byte Reload
	addq	%rdx, %r8
	movq	-72(%rsp), %rcx                 # 8-byte Reload
	addq	%rdx, %rcx
	movq	-64(%rsp), %rax                 # 8-byte Reload
	addq	%rdx, %rax
	movq	-56(%rsp), %r9                  # 8-byte Reload
	addq	%rdx, %r9
	movq	-48(%rsp), %r10                 # 8-byte Reload
	addq	%rdx, %r10
	movq	-40(%rsp), %rbx                 # 8-byte Reload
	addq	%rdx, %rbx
	movq	-32(%rsp), %r14                 # 8-byte Reload
	addq	%rdx, %r14
	movq	-24(%rsp), %r15                 # 8-byte Reload
	addq	%rdx, %r15
	movq	-16(%rsp), %r12                 # 8-byte Reload
	addq	%rdx, %r12
	movq	-8(%rsp), %rdi                  # 8-byte Reload
	addq	%rdx, %rdi
	movq	(%rsp), %r11                    # 8-byte Reload
	addq	%rdx, %r11
	movq	-104(%rsp), %rbp                # 8-byte Reload
	addq	%rdx, %rbp
	movq	8(%rsp), %r13                   # 8-byte Reload
	addq	%r13, %rdx
	addq	%r13, %rsi
	movq	%rdx, %r13
	movq	%rax, %rdx
	movq	%rsi, %rax
	jmp	.LBB0_3
.LBB0_1:
	movq	%rsi, %rdx
.LBB0_3:                                # %for.cond.cleanup
	leaq	(,%r13,2), %rsi
	addq	%r13, %rsi
	leaq	(,%rbp,4), %r13
	addq	%rbp, %r13
	xorq	%rsi, %r13
	leaq	(,%r11,8), %rsi
	subq	%r11, %rsi
	leaq	(%rdi,%rdi,8), %rdi
	xorq	%rsi, %rdi
	xorq	%r13, %rdi
	leaq	(%r12,%r12,4), %rsi
	leaq	(%r12,%rsi,2), %rsi
	leaq	(%r15,%r15,2), %r11
	leaq	(%r15,%r11,4), %r11
	xorq	%rsi, %r11
	xorq	%rdi, %r11
	leaq	(%r14,%r14,4), %rsi
	leaq	(%rsi,%rsi,2), %rsi
	movq	%rbx, %rdi
	shlq	$4, %rdi
	addq	%rbx, %rdi
	xorq	%rsi, %rdi
	leaq	(%r10,%r10,8), %rsi
	leaq	(%r10,%rsi,2), %rsi
	xorq	%rdi, %rsi
	xorq	%r11, %rsi
	leaq	(%r9,%r9,4), %rdi
	leaq	(%r9,%rdi,4), %rdi
	leaq	(%rdx,%rdx,2), %r9
	shlq	$3, %r9
	subq	%rdx, %r9
	xorq	%rdi, %r9
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	xorq	%r9, %rcx
	leaq	(%r8,%r8,8), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rsi, %rdx
	leaq	(%rax,%rax,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	addq	%rax, %rax
	addq	%rcx, %rax
	xorq	%rdx, %rax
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
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
