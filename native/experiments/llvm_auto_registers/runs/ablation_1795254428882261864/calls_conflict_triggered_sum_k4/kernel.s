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
	pushq	%r12
	.cfi_def_cfa_offset 32
	pushq	%rbx
	.cfi_def_cfa_offset 40
	pushq	%rax
	.cfi_def_cfa_offset 48
	.cfi_offset %rbx, -40
	.cfi_offset %r12, -32
	.cfi_offset %r14, -24
	.cfi_offset %r15, -16
	movq	%rsi, %r14
	movq	%rdi, %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	addq	(%rdx), %r14
	movq	8(%rdx), %r12
	movq	(%rsp), %rax                    # 8-byte Reload
	testq	%rax, %rax
	je	.LBB0_1
# %bb.3:                                # %for.body.preheader
	movq	%rdx, %r15
	xorl	%ebx, %ebx
	.p2align	4
.LBB0_4:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leaq	(%r14,%rbx), %rdi
	callq	helper@PLT
	addq	%r14, %rax
	xorq	%r12, %rax
	movl	%ebx, %ecx
	andl	$31, %ecx
	addq	(%r15,%rcx,8), %r12
	incq	%rbx
	movq	%rax, %r14
	movq	(%rsp), %rcx                    # 8-byte Reload
	cmpq	%rbx, %rcx
	jne	.LBB0_4
	jmp	.LBB0_2
.LBB0_1:
	movq	%r14, %rax
.LBB0_2:                                # %for.cond.cleanup
	addq	%rax, %r12
	movq	%r12, %rax
	addq	$8, %rsp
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
