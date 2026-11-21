	.file	"staggered.c"
	.text
	.globl	kernel                          # -- Begin function kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rsi, %rcx
	testq	%rdi, %rdi
	je	.LBB0_5
# %bb.1:                                # %for.body.preheader
	movq	%rdx, %rax
	movq	%rdi, %r10
	cmpq	$1, %rdi
	jne	.LBB0_6
# %bb.2:
	xorl	%edx, %edx
	jmp	.LBB0_3
.LBB0_6:                                # %for.body.preheader.new
	movq	%r10, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	movq	-8(%rsp), %rdx                  # 8-byte Reload
	andq	$-2, %rdx
	movq	%rdx, -8(%rsp)                  # 8-byte Spill
	xorl	%edi, %edi
	xorl	%edx, %edx
	.p2align	4
.LBB0_7:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	leal	1(%rdi), %r9d
	leal	3(%rdi), %r8d
                                        # kill: def $edi killed $edi killed $rdi def $rdi
	andl	$30, %edi
	movq	(%rax,%rdi,8), %rdi
	andl	$31, %r9d
	addq	$2, %rdx
	movl	%edx, %esi
	leaq	(%rdi,%rdi,2), %rdi
	addq	%rcx, %rdi
	xorq	(%rax,%r9,8), %rdi
	andl	$30, %esi
	movq	%rdi, %rcx
	shrq	$11, %rcx
	addq	(%rax,%rsi,8), %rcx
	leaq	(%rcx,%rdi,8), %rcx
	movq	(%rax,%r9,8), %rdi
	andl	$31, %r8d
	leaq	(%rdi,%rdi,2), %rdi
	addq	%rcx, %rdi
	xorq	(%rax,%rsi,8), %rdi
	movq	%rdi, %rcx
	shrq	$11, %rcx
	addq	(%rax,%r8,8), %rcx
	leaq	(%rcx,%rdi,8), %rcx
	movq	%rdx, %rdi
	movq	-8(%rsp), %rsi                  # 8-byte Reload
	cmpq	%rdx, %rsi
	jne	.LBB0_7
.LBB0_3:                                # %for.cond.cleanup.loopexit.unr-lcssa
	testb	$1, %r10b
	je	.LBB0_5
# %bb.4:                                # %for.body.epil
	movl	%edx, %esi
	andl	$31, %esi
	movq	(%rax,%rsi,8), %rsi
	leal	1(%rdx), %edi
	andl	$31, %edi
	addl	$2, %edx
	andl	$31, %edx
	leaq	(%rsi,%rsi,2), %rsi
	addq	%rcx, %rsi
	xorq	(%rax,%rdi,8), %rsi
	movq	%rsi, %rcx
	shrq	$11, %rcx
	addq	(%rax,%rdx,8), %rcx
	leaq	(%rcx,%rsi,8), %rcx
.LBB0_5:                                # %for.cond.cleanup
	movq	%rcx, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
