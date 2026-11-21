	.file	"call_live_8.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	pushq	%r14
	.cfi_def_cfa_offset 16
	pushq	%rbx
	.cfi_def_cfa_offset 24
	subq	$104, %rsp
	.cfi_def_cfa_offset 128
	.cfi_offset %rbx, -24
	.cfi_offset %r14, -16
	movq	%rdx, %rcx
	movq	%rsi, %rax
	leaq	(%rsi,%rsi,2), %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rsi,%rdx,4), %rsi
	movq	%rsi, 72(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rdx                  # 8-byte Reload
	addq	(%rcx), %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	movq	%rdi, %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	leaq	(%rax,%rax,4), %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	movq	8(%rcx), %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rdx                  # 8-byte Reload
	movq	48(%rsp), %rsi                  # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 48(%rsp)                  # 8-byte Spill
	leaq	(,%rax,8), %r14
	addq	16(%rcx), %r14
	subq	%rax, %r14
	leaq	(%rax,%rax,8), %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	addq	24(%rcx), %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rax,%rdx,2), %rsi
	movq	%rsi, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	addq	32(%rcx), %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rdx                  # 8-byte Reload
	addq	40(%rcx), %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	80(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rsi
	movq	%rsi, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdx                  # 8-byte Reload
	addq	48(%rcx), %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	%rax, %rbx
	shlq	$4, %rbx
	addq	%rax, %rbx
	addq	56(%rcx), %rbx
	movq	64(%rsp), %rcx                  # 8-byte Reload
	addq	%rax, %rcx
	movq	%rcx, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rdi
	callq	helper@PLT
	movq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	56(%rsp), %rax                  # 8-byte Reload
	leaq	(%rax,%rax,4), %rcx
	movq	48(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,8), %rax
	movq	48(%rsp), %rdx                  # 8-byte Reload
	subq	%rdx, %rax
	xorq	%rcx, %rax
	leaq	(%r14,%r14,8), %rcx
	movq	%rcx, 96(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rcx,2), %rcx
	movq	96(%rsp), %rdx                  # 8-byte Reload
	xorq	%rdx, %rcx
	xorq	%rax, %rcx
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rax
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rax,4), %rsi
	movq	%rsi, 88(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rax
	leaq	(%rax,%rax,2), %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	movq	16(%rsp), %rdx                  # 8-byte Reload
	xorq	%rax, %rdx
	movq	%rdx, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rcx
	shlq	$4, %rcx
	movq	24(%rsp), %rax                  # 8-byte Reload
	addq	%rax, %rcx
	leaq	(%rbx,%rbx,8), %rax
	leaq	(%rbx,%rax,2), %rax
	movq	8(%rsp), %rdx                   # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rcx                   # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	movq	8(%rsp), %rcx                   # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rcx                   # 8-byte Reload
	movq	%rcx, %rax
	addq	$104, %rsp
	.cfi_def_cfa_offset 24
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
