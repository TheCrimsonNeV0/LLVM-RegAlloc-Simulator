	.file	"call_live_12.c"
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
	subq	$56, %rsp
	.cfi_def_cfa_offset 112
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movq	%rdi, %r9
	leaq	(%rsi,%rsi,2), %r14
	movq	(%rdx), %rax
	addq	%r14, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,4), %r8
	movq	8(%rdx), %rcx
	leaq	(,%rsi,8), %rax
	addq	16(%rdx), %rax
	movq	%rax, %rdi
	leaq	(%rsi,%rsi,8), %r15
	leaq	(%rsi,%r15,2), %r12
	addq	24(%rdx), %r15
	addq	%r8, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%r8,2), %rax
	addq	32(%rdx), %rax
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%r14,4), %rax
	addq	40(%rdx), %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	leaq	(%r8,%r8,2), %rbp
	addq	48(%rdx), %rbp
	movq	%rsi, %rbx
	shlq	$4, %rbx
	addq	%rsi, %rbx
	addq	56(%rdx), %rbx
	addq	64(%rdx), %r12
	subq	%rsi, %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	leaq	(%rsi,%r8,4), %r13
	addq	72(%rdx), %r13
	shlq	$3, %r14
	addq	80(%rdx), %r14
	subq	%rsi, %r14
	leaq	(%r8,%r8,4), %rax
	addq	88(%rdx), %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	movq	%r9, %rdi
	addq	%rsi, %rdi
	callq	helper@PLT
	movq	48(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rsi
	movq	16(%rsp), %rcx                  # 8-byte Reload
	leaq	(,%rcx,8), %rdx
	subq	%rcx, %rdx
	xorq	%rsi, %rdx
	movq	8(%rsp), %rcx                   # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rdi
	leaq	(%r15,%r15,4), %rcx
	leaq	(%r15,%rcx,2), %rsi
	xorq	%rdi, %rsi
	xorq	%rdx, %rsi
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rcx
	leaq	(%rdx,%rcx,4), %rdx
	movq	24(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rcx,%rcx,2), %rdi
	xorq	%rdx, %rdi
	xorq	%rsi, %rdi
	movq	%rbp, %rcx
	shlq	$4, %rcx
	addq	%rbp, %rcx
	leaq	(%rbx,%rbx,8), %rdx
	leaq	(%rbx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	leaq	(%r12,%r12,4), %rcx
	leaq	(%r12,%rcx,4), %rsi
	xorq	%rdx, %rsi
	xorq	%rdi, %rsi
	leaq	(,%r13,2), %rdx
	addq	%r13, %rdx
	shlq	$3, %rdx
	subq	%r13, %rdx
	leaq	(%r14,%r14,4), %rcx
	leaq	(%rcx,%rcx,4), %rdi
	movq	40(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	xorq	%rdx, %rax
	xorq	%rdi, %rax
	xorq	%rsi, %rax
	xorq	%rcx, %rax
	addq	$56, %rsp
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
