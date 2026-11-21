	.file	"call_live_8.c"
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
	subq	$24, %rsp
	.cfi_def_cfa_offset 80
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	leaq	(%rsi,%rsi,2), %rbp
	leaq	(%rsi,%rbp,4), %r13
	addq	(%rdx), %rbp
	leaq	(%rsi,%rsi,4), %rcx
	movq	8(%rdx), %r14
	addq	%rcx, %r14
	leaq	(,%rsi,8), %r12
	addq	16(%rdx), %r12
	subq	%rsi, %r12
	leaq	(%rsi,%rsi,8), %rax
	addq	24(%rdx), %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	leaq	(%rsi,%rcx,2), %rbx
	addq	32(%rdx), %rbx
	addq	40(%rdx), %r13
	leaq	(%rcx,%rcx,2), %rax
	addq	48(%rdx), %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	%rsi, %r15
	shlq	$4, %r15
	addq	%rsi, %r15
	addq	56(%rdx), %r15
	addq	%rsi, %rdi
	callq	helper@PLT
	leaq	(,%rbp,4), %rdx
	addq	%rbp, %rdx
	leaq	(,%r14,8), %rsi
	subq	%r14, %rsi
	xorq	%rdx, %rsi
	leaq	(%r12,%r12,8), %rdi
	movq	8(%rsp), %rdx                   # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	leaq	(%rdx,%rcx,2), %rdx
	xorq	%rdi, %rdx
	xorq	%rsi, %rdx
	leaq	(%rbx,%rbx,2), %rcx
	leaq	(%rbx,%rcx,4), %rdi
	leaq	(,%r13,4), %rcx
	addq	%r13, %rcx
	leaq	(%rcx,%rcx,2), %rsi
	xorq	%rdi, %rsi
	xorq	%rdx, %rsi
	movq	16(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rdx
	shlq	$4, %rdx
	addq	%rcx, %rdx
	leaq	(%r15,%r15,8), %rcx
	leaq	(%r15,%rcx,2), %rcx
	xorq	%rdx, %rax
	xorq	%rcx, %rax
	xorq	%rsi, %rax
	addq	$24, %rsp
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
