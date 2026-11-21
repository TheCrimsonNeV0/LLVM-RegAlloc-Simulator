	.file	"branches.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rdx, %rcx
	movq	(%rdx), %rdx
	movq	8(%rcx), %rax
	testq	%rdi, %rdi
	je	.LBB0_1
# %bb.2:                                # %for.body.preheader
	movq	%rsi, %r9
	movq	%rdi, %r11
	addq	%rsi, %rdx
	cmpq	$1, %rdi
	jne	.LBB0_10
# %bb.3:
	xorl	%esi, %esi
	xorl	%edi, %edi
	testb	$1, %r11b
	jne	.LBB0_5
.LBB0_9:                                # %for.cond.cleanup
	movq	%rdi, %rax
	retq
.LBB0_1:
	xorl	%edi, %edi
	movq	%rdi, %rax
	retq
.LBB0_10:                               # %for.body.preheader.new
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset %rbx, -16
	movq	%r11, %r8
	andq	$-2, %r8
	xorl	%esi, %esi
	xorl	%edi, %edi
	movq	%rax, %r10
	jmp	.LBB0_11
	.p2align	4
.LBB0_15:                               # %if.then.1
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%rdx,%rdx,2), %rdi
	addq	%rax, %rdi
	xorq	%rbx, %rdi
.LBB0_17:                               # %if.end.1
                                        #   in Loop: Header=BB0_11 Depth=1
	movl	%esi, %ebx
	andl	$30, %ebx
	addq	8(%rcx,%rbx,8), %rdx
	xorq	%rdi, %rax
	shrq	$3, %rax
	xorq	%r10, %rax
	addq	$2, %rsi
	movq	%rax, %r10
	cmpq	%rsi, %r8
	je	.LBB0_18
.LBB0_11:                               # %for.body
                                        # =>This Inner Loop Header: Depth=1
	testb	$1, %r9b
	jne	.LBB0_12
# %bb.13:                               # %if.else
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%r10,%r10,4), %rax
	addq	%rdx, %rdi
	addq	%rax, %rdi
	jmp	.LBB0_14
	.p2align	4
.LBB0_12:                               # %if.then
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%rdx,%rdx,2), %rax
	addq	%rax, %rdi
	xorq	%r10, %rdi
.LBB0_14:                               # %if.end
                                        #   in Loop: Header=BB0_11 Depth=1
	movq	%rdi, %rax
	movl	%esi, %edi
	andl	$30, %edi
	addq	(%rcx,%rdi,8), %rdx
	movq	%rax, %rbx
	shrq	$3, %rbx
	xorq	%r10, %rbx
	testb	$1, %r9b
	je	.LBB0_15
# %bb.16:                               # %if.else.1
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%rbx,%rbx,4), %rdi
	addq	%rax, %rdi
	addq	%rdx, %rdi
	jmp	.LBB0_17
.LBB0_18:
	popq	%rbx
	.cfi_def_cfa_offset 8
	.cfi_restore %rbx
	testb	$1, %r11b
	je	.LBB0_9
.LBB0_5:                                # %for.body.epil
	xorl	%esi, %r9d
	testb	$1, %r9b
	jne	.LBB0_6
# %bb.7:                                # %if.else.epil
	leaq	(%rax,%rax,4), %rax
	addq	%rdx, %rax
	addq	%rax, %rdi
	jmp	.LBB0_8
.LBB0_6:                                # %if.then.epil
	leaq	(%rdx,%rdx,2), %rdx
	addq	%rdx, %rdi
	xorq	%rax, %rdi
.LBB0_8:                                # %if.end.epil
	andl	$31, %esi
	movq	(%rcx,%rsi,8), %rax
	movq	%rdi, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
