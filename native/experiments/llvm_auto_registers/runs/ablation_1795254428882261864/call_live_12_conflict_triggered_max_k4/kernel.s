	.file	"call_live_12.c"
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
	subq	$72, %rsp
	.cfi_def_cfa_offset 112
	.cfi_offset %rbx, -40
	.cfi_offset %r12, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	%rsi, %rcx
	movq	%rdi, %rax
	leaq	(%rsi,%rsi,2), %rbx
	movq	(%rdx), %rsi
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	56(%rsp), %rsi                  # 8-byte Reload
	addq	%rbx, %rsi
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rcx,4), %rsi
	movq	8(%rdx), %rdi
	movq	%rdi, 32(%rsp)                  # 8-byte Spill
	leaq	(,%rcx,8), %r12
	addq	16(%rdx), %r12
	leaq	(%rcx,%rcx,8), %r15
	leaq	(%rcx,%r15,2), %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	addq	24(%rdx), %r15
	movq	32(%rsp), %rdi                  # 8-byte Reload
	addq	%rsi, %rdi
	movq	%rdi, 32(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rsi,2), %rdi
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rdi                  # 8-byte Reload
	addq	32(%rdx), %rdi
	movq	%rdi, 24(%rsp)                  # 8-byte Spill
	leaq	(%rcx,%rbx,4), %rdi
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rdi                  # 8-byte Reload
	addq	40(%rdx), %rdi
	movq	%rdi, 48(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rdi                  # 8-byte Reload
	addq	48(%rdx), %rdi
	movq	%rdi, 16(%rsp)                  # 8-byte Spill
	movq	%rcx, %r14
	shlq	$4, %r14
	addq	%rcx, %r14
	addq	56(%rdx), %r14
	movq	8(%rsp), %rdi                   # 8-byte Reload
	addq	64(%rdx), %rdi
	movq	%rdi, 8(%rsp)                   # 8-byte Spill
	subq	%rcx, %r12
	leaq	(%rcx,%rsi,4), %rdi
	movq	%rdi, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rdi                    # 8-byte Reload
	addq	72(%rdx), %rdi
	movq	%rdi, (%rsp)                    # 8-byte Spill
	shlq	$3, %rbx
	addq	80(%rdx), %rbx
	subq	%rcx, %rbx
	leaq	(%rsi,%rsi,4), %rdi
	movq	%rdi, 40(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rsi                  # 8-byte Reload
	addq	88(%rdx), %rsi
	movq	%rsi, 40(%rsp)                  # 8-byte Spill
	addq	%rcx, %rax
	movq	%rax, %rdi
	callq	helper@PLT
	movq	56(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,8), %rsi
	movq	32(%rsp), %rdx                  # 8-byte Reload
	subq	%rdx, %rsi
	xorq	%rcx, %rsi
	leaq	(%r12,%r12,8), %rcx
	leaq	(%r15,%r15,4), %rdx
	leaq	(%r15,%rdx,2), %rdx
	xorq	%rcx, %rdx
	xorq	%rsi, %rdx
	movq	24(%rsp), %rsi                  # 8-byte Reload
	leaq	(%rsi,%rsi,2), %rcx
	movq	24(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rcx,4), %rsi
	movq	48(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	xorq	%rsi, %rcx
	xorq	%rdx, %rcx
	movq	16(%rsp), %rsi                  # 8-byte Reload
	movq	%rsi, %rdx
	shlq	$4, %rdx
	movq	16(%rsp), %rsi                  # 8-byte Reload
	addq	%rsi, %rdx
	leaq	(%r14,%r14,8), %rsi
	leaq	(%r14,%rsi,2), %rsi
	xorq	%rdx, %rsi
	movq	8(%rsp), %rdi                   # 8-byte Reload
	leaq	(%rdi,%rdi,4), %rdx
	movq	8(%rsp), %rdi                   # 8-byte Reload
	leaq	(%rdi,%rdx,4), %rdx
	xorq	%rsi, %rdx
	xorq	%rcx, %rdx
	movq	(%rsp), %rsi                    # 8-byte Reload
	leaq	(%rsi,%rsi,2), %rcx
	shlq	$3, %rcx
	movq	(%rsp), %rsi                    # 8-byte Reload
	subq	%rsi, %rcx
	leaq	(%rbx,%rbx,4), %rsi
	leaq	(%rsi,%rsi,4), %rdi
	movq	%rdi, 64(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdi                  # 8-byte Reload
	leaq	(%rdi,%rdi,8), %rsi
	leaq	(%rsi,%rsi,2), %rsi
	xorq	%rcx, %rax
	movq	64(%rsp), %rcx                  # 8-byte Reload
	xorq	%rcx, %rax
	xorq	%rdx, %rax
	xorq	%rsi, %rax
	addq	$72, %rsp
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
