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
	movq	%rsi, %rcx
	movq	%rdi, %rax
	leaq	(%rsi,%rsi,2), %rbx
	movq	(%rdx), %rsi
	movq	%rsi, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rsi                  # 8-byte Reload
	addq	%rbx, %rsi
	movq	%rsi, 48(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rcx,4), %rsi
	movq	8(%rdx), %r12
	leaq	(,%rcx,8), %r15
	addq	16(%rdx), %r15
	leaq	(%rcx,%rcx,8), %r14
	leaq	(%rcx,%r14,2), %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	addq	24(%rdx), %r14
	addq	%rsi, %r12
	leaq	(%rcx,%rsi,2), %rbp
	addq	32(%rdx), %rbp
	leaq	(%rcx,%rbx,4), %rdi
	movq	%rdi, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdi                  # 8-byte Reload
	addq	40(%rdx), %rdi
	movq	%rdi, 40(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rdi
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdi                  # 8-byte Reload
	addq	48(%rdx), %rdi
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	movq	%rcx, %r13
	shlq	$4, %r13
	addq	%rcx, %r13
	addq	56(%rdx), %r13
	movq	16(%rsp), %rdi                  # 8-byte Reload
	addq	64(%rdx), %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	subq	%rcx, %r15
	leaq	(%rcx,%rsi,4), %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rdi                   # 8-byte Reload
	addq	72(%rdx), %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	shlq	$3, %rbx
	addq	80(%rdx), %rbx
	subq	%rcx, %rbx
	leaq	(%rsi,%rsi,4), %rdi
	movq	%rdi, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rsi                  # 8-byte Reload
	addq	88(%rdx), %rsi
	movq	%rsi, 32(%rsp)                  # 8-byte Spill
	addq	%rcx, %rax
	movq	%rax, %rdi
	callq	helper@PLT
	movq	48(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	leaq	(,%r12,8), %rdx
	subq	%r12, %rdx
	xorq	%rcx, %rdx
	leaq	(%r15,%r15,8), %rcx
	leaq	(%r14,%r14,4), %rsi
	leaq	(%r14,%rsi,2), %rsi
	xorq	%rcx, %rsi
	xorq	%rdx, %rsi
	leaq	(,%rbp,2), %rcx
	addq	%rbp, %rcx
	leaq	(%rbp,%rcx,4), %rcx
	movq	40(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rdx
	leaq	(%rdx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rsi, %rdx
	movq	24(%rsp), %rsi                  # 8-byte Reload
	movq	%rsi, %rcx
	shlq	$4, %rcx
	movq	24(%rsp), %rsi                  # 8-byte Reload
	addq	%rsi, %rcx
	leaq	(,%r13,8), %rsi
	addq	%r13, %rsi
	leaq	(,%rsi,2), %rsi
	addq	%r13, %rsi
	xorq	%rcx, %rsi
	movq	16(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rcx
	movq	16(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rcx,4), %rcx
	xorq	%rsi, %rcx
	xorq	%rdx, %rcx
	movq	8(%rsp), %rsi                   # 8-byte Reload
	leaq	(%rsi,%rsi,2), %rdx
	shlq	$3, %rdx
	movq	8(%rsp), %rsi                   # 8-byte Reload
	subq	%rsi, %rdx
	leaq	(%rbx,%rbx,4), %rsi
	leaq	(%rsi,%rsi,4), %rsi
	movq	32(%rsp), %r8                   # 8-byte Reload
	leaq	(%r8,%r8,8), %rdi
	leaq	(%rdi,%rdi,2), %rdi
	xorq	%rdx, %rax
	xorq	%rsi, %rax
	xorq	%rcx, %rax
	xorq	%rdi, %rax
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
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
