	.file	"calls.c"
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
	pushq	%r13
	.cfi_def_cfa_offset 32
	pushq	%r12
	.cfi_def_cfa_offset 40
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset %rbx, -48
	.cfi_offset %r12, -40
	.cfi_offset %r13, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	%rsi, %r14
	addq	(%rdx), %r14
	movq	8(%rdx), %r12
	testq	%rdi, %rdi
	je	.LBB0_1
# %bb.3:                                # %for.body.preheader
	movq	%rdx, %r15
	movq	%rdi, %rbx
	xorl	%r13d, %r13d
	.p2align	4
.LBB0_4:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r14,%r13), %rdi
	callq	helper@PLT
	addq	%r14, %rax
	xorq	%r12, %rax
	movl	%r13d, %ecx
	andl	$31, %ecx
	addq	(%r15,%rcx,8), %r12
	incq	%r13
	movq	%rax, %r14
	cmpq	%r13, %rbx
	jne	.LBB0_4
	jmp	.LBB0_2
.LBB0_1:
	movq	%r14, %rax
.LBB0_2:                                # %for.cond.cleanup
	addq	%rax, %r12
	movq	%r12, %rax
	popq	%rbx
	.cfi_def_cfa_offset 40
	popq	%r12
	.cfi_def_cfa_offset 32
	popq	%r13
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
