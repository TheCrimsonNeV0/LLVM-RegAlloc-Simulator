	.file	"branches.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset %rbx, -16
	movq	(%rdx), %rbx
	movq	8(%rdx), %rax
	testq	%rdi, %rdi
	je	.LBB0_1
# %bb.2:                                # %for.body.preheader
	movq	%rdx, %r9
	movq	%rdi, %r10
	addq	%rsi, %rbx
	cmpq	$1, %rdi
	jne	.LBB0_10
# %bb.3:
	xorl	%edi, %edi
	xorl	%ecx, %ecx
.LBB0_4:                                # %for.cond.cleanup.loopexit.unr-lcssa
	testb	$1, %r10b
	je	.LBB0_9
# %bb.5:                                # %for.body.epil
	xorl	%edi, %esi
	testb	$1, %sil
	jne	.LBB0_6
# %bb.7:                                # %if.else.epil
	leaq	(%rax,%rax,4), %rax
	addq	%rbx, %rax
	addq	%rax, %rcx
	jmp	.LBB0_8
.LBB0_1:
	xorl	%ecx, %ecx
	jmp	.LBB0_9
.LBB0_10:                               # %for.body.preheader.new
	movq	%r10, %r11
	andq	$-2, %r11
	xorl	%edi, %edi
	xorl	%ecx, %ecx
	movq	%rax, %r8
	jmp	.LBB0_11
	.p2align	4
.LBB0_15:                               # %if.then.1
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%rbx,%rbx,2), %rcx
	addq	%rax, %rcx
	xorq	%rdx, %rcx
.LBB0_17:                               # %if.end.1
                                        #   in Loop: Header=BB0_11 Depth=1
	movl	%edi, %edx
	andl	$30, %edx
	addq	8(%r9,%rdx,8), %rbx
	xorq	%rcx, %rax
	shrq	$3, %rax
	xorq	%r8, %rax
	addq	$2, %rdi
	movq	%rax, %r8
	cmpq	%rdi, %r11
	je	.LBB0_4
.LBB0_11:                               # %for.body
                                        # =>This Inner Loop Header: Depth=1
	testb	$1, %sil
	jne	.LBB0_12
# %bb.13:                               # %if.else
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%r8,%r8,4), %rax
	addq	%rbx, %rcx
	addq	%rax, %rcx
	jmp	.LBB0_14
	.p2align	4
.LBB0_12:                               # %if.then
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%rbx,%rbx,2), %rax
	addq	%rax, %rcx
	xorq	%r8, %rcx
.LBB0_14:                               # %if.end
                                        #   in Loop: Header=BB0_11 Depth=1
	movq	%rcx, %rax
	movl	%edi, %ecx
	andl	$30, %ecx
	addq	(%r9,%rcx,8), %rbx
	movq	%rax, %rdx
	shrq	$3, %rdx
	xorq	%r8, %rdx
	testb	$1, %sil
	je	.LBB0_15
# %bb.16:                               # %if.else.1
                                        #   in Loop: Header=BB0_11 Depth=1
	leaq	(%rdx,%rdx,4), %rcx
	addq	%rax, %rcx
	addq	%rbx, %rcx
	jmp	.LBB0_17
.LBB0_6:                                # %if.then.epil
	leaq	(%rbx,%rbx,2), %rdx
	addq	%rdx, %rcx
	xorq	%rax, %rcx
.LBB0_8:                                # %if.end.epil
	andl	$31, %edi
	movq	(%r9,%rdi,8), %rax
.LBB0_9:                                # %for.cond.cleanup
	movq	%rcx, %rax
	popq	%rbx
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
