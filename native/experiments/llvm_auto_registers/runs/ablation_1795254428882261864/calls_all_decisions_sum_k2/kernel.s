	.file	"calls.c"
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
	subq	$24, %rsp
	.cfi_def_cfa_offset 48
	.cfi_offset %rbx, -24
	.cfi_offset %r14, -16
	movq	%rdx, %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	%rsi, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	%rdi, %rax
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	(%rsp), %rcx                    # 8-byte Reload
	addq	(%rax), %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	8(%rsp), %rax                   # 8-byte Reload
	movq	8(%rax), %rbx
	movq	16(%rsp), %rax                  # 8-byte Reload
	testq	%rax, %rax
	je	.LBB0_1
# %bb.3:                                # %for.body.preheader
	xorl	%r14d, %r14d
	.p2align	4
.LBB0_4:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movq	(%rsp), %rcx                    # 8-byte Reload
	leaq	(%rcx,%r14), %rdi
	callq	helper@PLT
	movq	(%rsp), %rcx                    # 8-byte Reload
	addq	%rcx, %rax
	xorq	%rbx, %rax
	movl	%r14d, %ecx
	andl	$31, %ecx
	movq	8(%rsp), %rdx                   # 8-byte Reload
	addq	(%rdx,%rcx,8), %rbx
	incq	%r14
	movq	%rax, %rcx
	movq	%rcx, (%rsp)                    # 8-byte Spill
	movq	16(%rsp), %rcx                  # 8-byte Reload
	cmpq	%r14, %rcx
	jne	.LBB0_4
	jmp	.LBB0_2
.LBB0_1:
	movq	(%rsp), %rcx                    # 8-byte Reload
	movq	%rcx, %rax
.LBB0_2:                                # %for.cond.cleanup
	addq	%rax, %rbx
	movq	%rbx, %rax
	addq	$24, %rsp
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
