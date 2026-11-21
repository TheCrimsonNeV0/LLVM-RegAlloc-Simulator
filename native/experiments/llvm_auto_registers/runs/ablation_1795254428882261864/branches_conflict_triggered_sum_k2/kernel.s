	.file	"branches.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	(%rdx), %r8
	movq	8(%rdx), %r9
	testq	%rdi, %rdi
	je	.LBB0_1
# %bb.2:                                # %for.body.preheader
	addq	%rsi, %r8
	cmpq	$1, %rdi
	jne	.LBB0_10
# %bb.3:
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	testb	$1, %dil
	jne	.LBB0_5
.LBB0_9:                                # %for.cond.cleanup
	retq
.LBB0_1:
	xorl	%eax, %eax
	retq
.LBB0_10:                               # %for.body.preheader.new
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset %rbx, -16
	movq	%rdi, %r10
	andq	$-2, %r10
	xorl	%ecx, %ecx
	xorl	%eax, %eax
	movq	%r9, %r11
	jmp	.LBB0_11
	.p2align	4
.LBB0_15:                               # %if.then.1
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%r8,%r8,2), %rax
	addq	%r9, %rax
	xorq	%rbx, %rax
.LBB0_17:                               # %if.end.1
                                        #   in Loop: Header=BB0_11 Depth=1
	movl	%ecx, %ebx
	andl	$30, %ebx
	addq	8(%rdx,%rbx,8), %r8
	xorq	%rax, %r9
	shrq	$3, %r9
	xorq	%r11, %r9
	addq	$2, %rcx
	movq	%r9, %r11
	cmpq	%rcx, %r10
	je	.LBB0_18
.LBB0_11:                               # %for.body
                                        # =>This Inner Loop Header: Depth=1
	testb	$1, %sil
	jne	.LBB0_12
# %bb.13:                               # %if.else
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%r11,%r11,4), %r9
	addq	%r8, %rax
	addq	%r9, %rax
	jmp	.LBB0_14
	.p2align	4
.LBB0_12:                               # %if.then
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%r8,%r8,2), %r9
	addq	%r9, %rax
	xorq	%r11, %rax
.LBB0_14:                               # %if.end
                                        #   in Loop: Header=BB0_11 Depth=1
	movq	%rax, %r9
	movl	%ecx, %eax
	andl	$30, %eax
	addq	(%rdx,%rax,8), %r8
	movq	%r9, %rbx
	shrq	$3, %rbx
	xorq	%r11, %rbx
	testb	$1, %sil
	je	.LBB0_15
# %bb.16:                               # %if.else.1
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%rbx,%rbx,4), %rax
	addq	%r9, %rax
	addq	%r8, %rax
	jmp	.LBB0_17
.LBB0_18:
	popq	%rbx
	.cfi_def_cfa_offset 8
	.cfi_restore %rbx
	testb	$1, %dil
	je	.LBB0_9
.LBB0_5:                                # %for.body.epil
	xorl	%ecx, %esi
	testb	$1, %sil
	jne	.LBB0_6
# %bb.7:                                # %if.else.epil
	leaq	(%r9,%r9,4), %rsi
	addq	%r8, %rsi
	addq	%rsi, %rax
	jmp	.LBB0_8
.LBB0_6:                                # %if.then.epil
	leaq	(%r8,%r8,2), %rsi
	addq	%rsi, %rax
	xorq	%r9, %rax
.LBB0_8:                                # %if.end.epil
	andl	$31, %ecx
	movq	(%rdx,%rcx,8), %rcx
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
