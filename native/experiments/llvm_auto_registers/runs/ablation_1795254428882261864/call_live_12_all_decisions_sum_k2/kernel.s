	.file	"call_live_12.c"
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
	subq	$152, %rsp
	.cfi_def_cfa_offset 176
	.cfi_offset %rbx, -24
	.cfi_offset %r14, -16
	movq	%rdx, %rax
	movq	%rsi, %rcx
	movq	%rdi, %rdx
	movq	%rdx, 88(%rsp)                  # 8-byte Spill
	leaq	(%rsi,%rsi,2), %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	(%rax), %rdx
	movq	%rdx, 112(%rsp)                 # 8-byte Spill
	movq	112(%rsp), %rdx                 # 8-byte Reload
	movq	8(%rsp), %rsi                   # 8-byte Reload
	addq	%rsi, %rdx
	movq	%rdx, 112(%rsp)                 # 8-byte Spill
	leaq	(%rcx,%rcx,4), %rdx
	movq	%rdx, 40(%rsp)                  # 8-byte Spill
	movq	8(%rax), %rdx
	movq	%rdx, 80(%rsp)                  # 8-byte Spill
	leaq	(,%rcx,8), %rbx
	addq	16(%rax), %rbx
	leaq	(%rcx,%rcx,8), %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rcx,%rdx,2), %rsi
	movq	%rsi, 56(%rsp)                  # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	addq	24(%rax), %rdx
	movq	%rdx, 32(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	movq	80(%rsp), %rsi                  # 8-byte Reload
	addq	%rdx, %rsi
	movq	%rsi, 80(%rsp)                  # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rcx,%rdx,2), %rsi
	movq	%rsi, 72(%rsp)                  # 8-byte Spill
	movq	72(%rsp), %rdx                  # 8-byte Reload
	addq	32(%rax), %rdx
	movq	%rdx, 72(%rsp)                  # 8-byte Spill
	movq	8(%rsp), %rsi                   # 8-byte Reload
	leaq	(%rcx,%rsi,4), %rdx
	movq	%rdx, 104(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rdx                 # 8-byte Reload
	addq	40(%rax), %rdx
	movq	%rdx, 104(%rsp)                 # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rsi
	movq	%rsi, 64(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rdx                  # 8-byte Reload
	addq	48(%rax), %rdx
	movq	%rdx, 64(%rsp)                  # 8-byte Spill
	movq	%rcx, %r14
	shlq	$4, %r14
	addq	%rcx, %r14
	addq	56(%rax), %r14
	movq	56(%rsp), %rdx                  # 8-byte Reload
	addq	64(%rax), %rdx
	movq	%rdx, 56(%rsp)                  # 8-byte Spill
	subq	%rcx, %rbx
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rcx,%rdx,4), %rsi
	movq	%rsi, 48(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rdx                  # 8-byte Reload
	addq	72(%rax), %rdx
	movq	%rdx, 48(%rsp)                  # 8-byte Spill
	movq	8(%rsp), %rdx                   # 8-byte Reload
	shlq	$3, %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rdx                   # 8-byte Reload
	addq	80(%rax), %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	8(%rsp), %rdx                   # 8-byte Reload
	subq	%rcx, %rdx
	movq	%rdx, 8(%rsp)                   # 8-byte Spill
	movq	40(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rsi
	movq	%rsi, 96(%rsp)                  # 8-byte Spill
	movq	96(%rsp), %rdx                  # 8-byte Reload
	addq	88(%rax), %rdx
	movq	%rdx, 96(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	addq	%rcx, %rax
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movq	88(%rsp), %rax                  # 8-byte Reload
	movq	%rax, %rdi
	callq	helper@PLT
	movq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	112(%rsp), %rcx                 # 8-byte Reload
	leaq	(%rcx,%rcx,4), %rax
	movq	80(%rsp), %rdx                  # 8-byte Reload
	leaq	(,%rdx,8), %rcx
	movq	80(%rsp), %rdx                  # 8-byte Reload
	subq	%rdx, %rcx
	xorq	%rax, %rcx
	leaq	(%rbx,%rbx,8), %rax
	movq	%rax, 144(%rsp)                 # 8-byte Spill
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rax
	movq	32(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rax,2), %rax
	movq	144(%rsp), %rdx                 # 8-byte Reload
	xorq	%rdx, %rax
	xorq	%rcx, %rax
	movq	72(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,2), %rcx
	movq	72(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rcx,4), %rsi
	movq	%rsi, 136(%rsp)                 # 8-byte Spill
	movq	104(%rsp), %rdx                 # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rcx
	leaq	(%rcx,%rcx,2), %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	136(%rsp), %rcx                 # 8-byte Reload
	movq	24(%rsp), %rdx                  # 8-byte Reload
	xorq	%rcx, %rdx
	movq	%rdx, 24(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 24(%rsp)                  # 8-byte Spill
	movq	64(%rsp), %rcx                  # 8-byte Reload
	movq	%rcx, %rax
	shlq	$4, %rax
	movq	64(%rsp), %rcx                  # 8-byte Reload
	addq	%rcx, %rax
	leaq	(%r14,%r14,8), %rcx
	leaq	(%r14,%rcx,2), %rcx
	xorq	%rax, %rcx
	movq	56(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rax
	movq	56(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rax,4), %rsi
	movq	%rsi, 16(%rsp)                  # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	24(%rsp), %rax                  # 8-byte Reload
	movq	16(%rsp), %rcx                  # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, 16(%rsp)                  # 8-byte Spill
	movq	48(%rsp), %rax                  # 8-byte Reload
	leaq	(%rax,%rax,2), %rcx
	shlq	$3, %rcx
	movq	48(%rsp), %rax                  # 8-byte Reload
	subq	%rax, %rcx
	movq	8(%rsp), %rdx                   # 8-byte Reload
	leaq	(%rdx,%rdx,4), %rax
	leaq	(%rax,%rax,4), %rdx
	movq	%rdx, 128(%rsp)                 # 8-byte Spill
	movq	96(%rsp), %rdx                  # 8-byte Reload
	leaq	(%rdx,%rdx,8), %rax
	leaq	(%rax,%rax,2), %rdx
	movq	%rdx, 120(%rsp)                 # 8-byte Spill
	movq	(%rsp), %rax                    # 8-byte Reload
	xorq	%rcx, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	128(%rsp), %rax                 # 8-byte Reload
	movq	(%rsp), %rcx                    # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	16(%rsp), %rax                  # 8-byte Reload
	movq	(%rsp), %rcx                    # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	120(%rsp), %rax                 # 8-byte Reload
	movq	(%rsp), %rcx                    # 8-byte Reload
	xorq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	(%rsp), %rcx                    # 8-byte Reload
	movq	%rcx, %rax
	addq	$152, %rsp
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
