	.file	"call_live_8.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	pushq	%r15
	.cfi_def_cfa_offset 16
	pushq	%r14
	.cfi_def_cfa_offset 24
	pushq	%r12
	.cfi_def_cfa_offset 32
	pushq	%rbx
	.cfi_def_cfa_offset 40
	subq	$40, %rsp
	.cfi_def_cfa_offset 80
	.cfi_offset %rbx, -40
	.cfi_offset %r12, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	%rdx, %rcx
	movq	%rsi, %rax
	leaq	(%rsi,%rsi,2), %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rsi,%rdx,4), %rsi
	movq	%rsi, 32(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdx                  # 8-byte Reload
	addq	(%rcx), %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	%rdi, %rdx
	leaq	(%rax,%rax,4), %rsi
	movq	8(%rcx), %r14
	addq	%rsi, %r14
	leaq	(,%rax,8), %r12
	addq	16(%rcx), %r12
	subq	%rax, %r12
	leaq	(%rax,%rax,8), %rbx
	addq	24(%rcx), %rbx
	leaq	(%rax,%rsi,2), %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rdi                  # 8-byte Reload
	addq	32(%rcx), %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdi                  # 8-byte Reload
	addq	40(%rcx), %rdi
	movq	%rdi, 32(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rsi                   # 8-byte Reload
	addq	48(%rcx), %rsi
	movq	%rsi, 8(%rsp)                   # 8-byte Spill
	movq	%rax, %r15
	shlq	$4, %r15
	addq	%rax, %r15
	addq	56(%rcx), %r15
	addq	%rax, %rdx
	movq	%rdx, %rdi
	callq	helper@PLT
	movq	24(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	leaq	(,%r14,8), %rsi
	subq	%r14, %rsi
	xorq	%rcx, %rsi
	leaq	(%r12,%r12,8), %rcx
	leaq	(%rbx,%rbx,4), %rdx
	leaq	(%rbx,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rsi, %rdx
	movq	16(%rsp), %rsi                  # 8-byte Reload
	leaq	(%rsi,%rsi,2), %rcx
	movq	16(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rcx,4), %rsi
	movq	32(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	xorq	%rsi, %rcx
	xorq	%rdx, %rcx
	movq	8(%rsp), %rsi                   # 8-byte Reload
	movq	%rsi, %rdx
	shlq	$4, %rdx
	movq	8(%rsp), %rsi                   # 8-byte Reload
	addq	%rsi, %rdx
	leaq	(%r15,%r15,8), %rsi
	leaq	(%r15,%rsi,2), %rsi
	xorq	%rdx, %rax
	xorq	%rsi, %rax
	xorq	%rcx, %rax
	addq	$40, %rsp
	.cfi_def_cfa_offset 40
	popq	%rbx
	.cfi_def_cfa_offset 32
	popq	%r12
	.cfi_def_cfa_offset 24
	popq	%r14
	.cfi_def_cfa_offset 16
	popq	%r15
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
