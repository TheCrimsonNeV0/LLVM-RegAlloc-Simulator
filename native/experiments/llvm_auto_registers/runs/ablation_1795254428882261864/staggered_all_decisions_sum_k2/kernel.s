	.file	"staggered.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rsi, %rax
	testq	%rdi, %rdi
	je	.LBB0_5
# %bb.1:                                # %for.body.preheader
	cmpq	$1, %rdi
	jne	.LBB0_6
# %bb.2:
	xorl	%ecx, %ecx
	jmp	.LBB0_3
.LBB0_6:                                # %for.body.preheader.new
	movq	%rdi, %rsi
	andq	$-2, %rsi
	xorl	%r8d, %r8d
	xorl	%ecx, %ecx
	.p2align	4
.LBB0_7:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leal	1(%r8), %r9d
	leal	3(%r8), %r10d
                                        # kill: def $r8d killed $r8d killed $r8 def $r8
	andl	$30, %r8d
	movq	(%rdx,%r8,8), %r8
	andl	$31, %r9d
	addq	$2, %rcx
	movl	%ecx, %r11d
	leaq	(%r8,%r8,2), %r8
	addq	%rax, %r8
	xorq	(%rdx,%r9,8), %r8
	andl	$30, %r11d
	movq	%r8, %rax
	shrq	$11, %rax
	addq	(%rdx,%r11,8), %rax
	leaq	(%rax,%r8,8), %rax
	movq	(%rdx,%r9,8), %r8
	andl	$31, %r10d
	leaq	(%r8,%r8,2), %r8
	addq	%rax, %r8
	xorq	(%rdx,%r11,8), %r8
	movq	%r8, %rax
	shrq	$11, %rax
	addq	(%rdx,%r10,8), %rax
	leaq	(%rax,%r8,8), %rax
	movq	%rcx, %r8
	cmpq	%rcx, %rsi
	jne	.LBB0_7
.LBB0_3:                                # %for.cond.cleanup.loopexit.unr-lcssa
	testb	$1, %dil
	je	.LBB0_5
# %bb.4:                                # %for.body.epil
	movl	%ecx, %esi
	andl	$31, %esi
	movq	(%rdx,%rsi,8), %rsi
	leal	1(%rcx), %edi
	andl	$31, %edi
	addl	$2, %ecx
	andl	$31, %ecx
	leaq	(%rsi,%rsi,2), %rsi
	addq	%rax, %rsi
	xorq	(%rdx,%rdi,8), %rsi
	movq	%rsi, %rax
	shrq	$11, %rax
	addq	(%rdx,%rcx,8), %rax
	leaq	(%rax,%rsi,8), %rax
.LBB0_5:                                # %for.cond.cleanup
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
