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
	movq	%rsi, %r12
	addq	(%rdx), %r12
	movq	8(%rdx), %rbx
	testq	%rdi, %rdi
	je	.LBB0_1
# %bb.3:                                # %for.body.preheader
	movq	%rdx, %r14
	movq	%rdi, %r15
	xorl	%r13d, %r13d
	.p2align	4
.LBB0_4:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r12,%r13), %rdi
	callq	helper@PLT
	addq	%r12, %rax
	xorq	%rbx, %rax
	movl	%r13d, %ecx
	andl	$31, %ecx
	addq	(%r14,%rcx,8), %rbx
	incq	%r13
	movq	%rax, %r12
	cmpq	%r13, %r15
	jne	.LBB0_4
	jmp	.LBB0_2
.LBB0_1:
	movq	%r12, %rax
.LBB0_2:                                # %for.cond.cleanup
	addq	%rax, %rbx
	movq	%rbx, %rax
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
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
