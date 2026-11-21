	.file	"staggered.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	testq	%rdi, %rdi
	je	.LBB0_5
# %bb.1:                                # %for.body.preheader
	cmpq	$1, %rdi
	jne	.LBB0_6
# %bb.2:
	xorl	%r8d, %r8d
	testb	$1, %dil
	jne	.LBB0_4
	jmp	.LBB0_5
.LBB0_6:                                # %for.body.preheader.new
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset %rbx, -16
	movq	%rdi, %rcx
	andq	$-2, %rcx
	xorl	%eax, %eax
	xorl	%r8d, %r8d
	.p2align	4
.LBB0_7:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leal	1(%rax), %r11d
	leal	3(%rax), %ebx
                                        # kill: def $eax killed $eax killed $rax def $rax
	andl	$30, %eax
	movq	(%rdx,%rax,8), %rax
	andl	$31, %r11d
	addq	$2, %r8
	movl	%r8d, %r10d
	leaq	(%rax,%rax,2), %r9
	addq	%rsi, %r9
	xorq	(%rdx,%r11,8), %r9
	andl	$30, %r10d
	movq	%r9, %rax
	shrq	$11, %rax
	addq	(%rdx,%r10,8), %rax
	leaq	(%rax,%r9,8), %rsi
	movq	(%rdx,%r11,8), %rax
	andl	$31, %ebx
	leaq	(%rax,%rax,2), %r9
	addq	%rsi, %r9
	xorq	(%rdx,%r10,8), %r9
	movq	%r9, %rax
	shrq	$11, %rax
	addq	(%rdx,%rbx,8), %rax
	leaq	(%rax,%r9,8), %rsi
	movq	%r8, %rax
	cmpq	%r8, %rcx
	jne	.LBB0_7
# %bb.8:
	popq	%rbx
	.cfi_def_cfa_offset 8
	.cfi_restore %rbx
	testb	$1, %dil
	je	.LBB0_5
.LBB0_4:                                # %for.body.epil
	movl	%r8d, %eax
	andl	$31, %eax
	movq	(%rdx,%rax,8), %rax
	leal	1(%r8), %edi
	andl	$31, %edi
	addl	$2, %r8d
	andl	$31, %r8d
	leaq	(%rax,%rax,2), %rcx
	addq	%rsi, %rcx
	xorq	(%rdx,%rdi,8), %rcx
	movq	%rcx, %rax
	shrq	$11, %rax
	addq	(%rdx,%r8,8), %rax
	leaq	(%rax,%rcx,8), %rsi
.LBB0_5:                                # %for.cond.cleanup
	movq	%rsi, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
