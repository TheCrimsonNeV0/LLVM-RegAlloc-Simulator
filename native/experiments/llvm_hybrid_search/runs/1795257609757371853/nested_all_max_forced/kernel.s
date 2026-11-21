	.file	"nested.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	(%rdx), %r9
	addq	%rsi, %r9
	movq	8(%rdx), %r10
	movq	16(%rdx), %r11
	testq	%rdi, %rdi
	je	.LBB0_4
# %bb.1:                                # %for.body.preheader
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
	movq	%rdx, %r12
	movq	%rdi, %r13
	leaq	1(%r11), %rbx
	leaq	2(%r11), %r14
	leaq	3(%r11), %r8
	xorl	%edi, %edi
	.p2align	4
.LBB0_2:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	movl	%edi, %ecx
	andl	$31, %ecx
	movq	(%r12,%rcx,8), %rcx
	addq	%r9, %rcx
	leaq	(%rcx,%rcx,2), %rdx
	addq	%rsi, %rdx
	movq	%r11, %rax
	xorq	%r10, %rax
	xorq	%rdx, %rax
	movq	%rax, %rdx
	movq	%rax, %r15
	shrq	$7, %rdx
	addq	%rcx, %rdx
	leaq	(%rdx,%rdx,2), %rax
	addq	%r15, %rax
	movq	%rbx, %rcx
	xorq	%r10, %rcx
	xorq	%rax, %rcx
	movq	%rcx, %rsi
	shrq	$7, %rsi
	addq	%rdx, %rsi
	leaq	(%rsi,%rsi,2), %rdx
	addq	%rcx, %rdx
	movq	%r14, %rax
	xorq	%r10, %rax
	xorq	%rdx, %rax
	movq	%rax, %rdx
	shrq	$7, %rdx
	addq	%rsi, %rdx
	leaq	(%rdx,%rdx,2), %rcx
	addq	%rax, %rcx
	movq	%r8, %rsi
	xorq	%r10, %rsi
	xorq	%rcx, %rsi
	addq	%rdi, %r10
	incq	%rdi
	cmpq	%rdi, %r13
	jne	.LBB0_2
# %bb.3:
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
	.cfi_restore %rbx
	.cfi_restore %r12
	.cfi_restore %r13
	.cfi_restore %r14
	.cfi_restore %r15
.LBB0_4:                                # %for.cond.cleanup
	addq	%rsi, %r10
	addq	%r9, %r11
	addq	%r10, %r11
	movq	%r11, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
