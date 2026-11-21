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
	leaq	(%rsi,%rsi,2), %rbx
	movq	(%rdx), %rax
	addq	%rbx, %rax
	movq	%rax, 48(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,4), %rax
	movq	8(%rdx), %r8
	leaq	(,%rsi,8), %r15
	addq	16(%rdx), %r15
	leaq	(%rsi,%rsi,8), %r14
	leaq	(%rsi,%r14,2), %rcx
	addq	24(%rdx), %r14
	addq	%rax, %r8
	movq	%r8, 8(%rsp)                    # 8-byte Spill
	leaq	(%rsi,%rax,2), %r12
	addq	32(%rdx), %r12
	leaq	(%rsi,%rbx,4), %r8
	addq	40(%rdx), %r8
	movq	%r8, 16(%rsp)                   # 8-byte Spill
	leaq	(%rax,%rax,2), %r8
	addq	48(%rdx), %r8
	movq	%r8, 24(%rsp)                   # 8-byte Spill
	movq	%rsi, %rbp
	shlq	$4, %rbp
	addq	%rsi, %rbp
	addq	56(%rdx), %rbp
	addq	64(%rdx), %rcx
	movq	%rcx, 32(%rsp)                  # 8-byte Spill
	subq	%rsi, %r15
	leaq	(%rsi,%rax,4), %r13
	addq	72(%rdx), %r13
	shlq	$3, %rbx
	addq	80(%rdx), %rbx
	subq	%rsi, %rbx
	leaq	(%rax,%rax,4), %rax
	addq	88(%rdx), %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	addq	%rsi, %rdi
	callq	helper@PLT
	movq	48(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rcx
	movq	8(%rsp), %rdx                   # 8-byte Reload
	leaq	(,%rdx,8), %rsi
	subq	%rdx, %rsi
	xorq	%rcx, %rsi
	leaq	(%r15,%r15,8), %rcx
	leaq	(%r14,%r14,4), %rdx
	leaq	(%r14,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rsi, %rdx
	leaq	(%r12,%r12,2), %rcx
	leaq	(%r12,%rcx,4), %rsi
	movq	16(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rcx,%rcx,2), %rdi
	xorq	%rsi, %rdi
	xorq	%rdx, %rdi
	movq	24(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rdx
	shlq	$4, %rdx
	addq	%rcx, %rdx
	leaq	(,%rbp,8), %rcx
	addq	%rbp, %rcx
	leaq	(,%rcx,2), %rcx
	addq	%rbp, %rcx
	xorq	%rdx, %rcx
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rsi
	leaq	(%rdx,%rsi,4), %rdx
	xorq	%rcx, %rdx
	xorq	%rdi, %rdx
	leaq	(,%r13,2), %rsi
	addq	%r13, %rsi
	shlq	$3, %rsi
	subq	%r13, %rsi
	leaq	(%rbx,%rbx,4), %rcx
	leaq	(%rcx,%rcx,4), %rdi
	movq	40(%rsp), %rcx                  # 8-byte Reload
	leaq	(%rcx,%rcx,8), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	xorq	%rsi, %rax
	xorq	%rdi, %rax
	xorq	%rdx, %rax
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
