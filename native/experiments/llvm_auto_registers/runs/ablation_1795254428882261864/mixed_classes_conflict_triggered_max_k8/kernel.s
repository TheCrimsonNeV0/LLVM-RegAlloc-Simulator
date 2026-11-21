	.file	"mixed_classes.c"
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function kernel
.LCPI0_0:
	.quad	0x3ff0040000000000              # double 1.0009765625
.LCPI0_1:
	.quad	0x3fc0000000000000              # double 0.125
.LCPI0_2:
	.quad	0x43e0000000000000              # double 9.2233720368547758E+18
	.text
	.globl	kernel
	.p2align	4
	.type	kernel,@function
kernel:                                 # @kernel
	.cfi_startproc
# %bb.0:                                # %entry
	movq	%rdx, %rax
	movq	%rsi, %rcx
	movq	(%rdx), %rdx
	andl	$1023, %edx                     # imm = 0x3FF
	vcvtsi2sd	%edx, %xmm15, %xmm0
	testq	%rdi, %rdi
	je	.LBB0_5
# %bb.1:                                # %for.body.preheader
	cmpq	$1, %rdi
	jne	.LBB0_6
# %bb.2:
	xorl	%edx, %edx
	jmp	.LBB0_3
.LBB0_6:                                # %for.body.preheader.new
	movq	%rdi, %rsi
	andq	$-2, %rsi
	xorl	%edx, %edx
	vmovsd	.LCPI0_0(%rip), %xmm1           # xmm1 = [1.0009765625E+0,0.0E+0]
	vmovsd	.LCPI0_1(%rip), %xmm2           # xmm2 = [1.25E-1,0.0E+0]
	.p2align	4
.LBB0_7:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	vmulsd	%xmm1, %xmm0, %xmm0
	movl	%edx, %r8d
	andl	$30, %r8d
	movq	(%rax,%r8,8), %r9
	andl	$1023, %r9d                     # imm = 0x3FF
	vcvtsi2sd	%r9d, %xmm15, %xmm3
	vmulsd	%xmm2, %xmm3, %xmm3
	vaddsd	%xmm3, %xmm0, %xmm0
	leaq	(%rcx,%rcx), %r9
	shrq	$9, %rcx
	xorq	%r9, %rcx
	leal	3(%rdx), %r9d
	andl	$31, %r9d
	xorq	(%rax,%r9,8), %rcx
	movq	8(%rax,%r8,8), %r8
	andl	$1023, %r8d                     # imm = 0x3FF
	vcvtsi2sd	%r8d, %xmm15, %xmm3
	vmulsd	%xmm1, %xmm0, %xmm0
	vmulsd	%xmm2, %xmm3, %xmm3
	vaddsd	%xmm3, %xmm0, %xmm0
	leaq	(%rcx,%rcx), %r8
	shrq	$9, %rcx
	xorq	%r8, %rcx
	leal	4(%rdx), %r8d
	andl	$30, %r8d
	xorq	(%rax,%r8,8), %rcx
	addq	$2, %rdx
	cmpq	%rdx, %rsi
	jne	.LBB0_7
.LBB0_3:                                # %for.cond.cleanup.loopexit.unr-lcssa
	testb	$1, %dil
	je	.LBB0_5
# %bb.4:                                # %for.body.epil
	vmulsd	.LCPI0_0(%rip), %xmm0, %xmm0
	movl	%edx, %esi
	andl	$31, %esi
	movq	(%rax,%rsi,8), %rsi
	andl	$1023, %esi                     # imm = 0x3FF
	vcvtsi2sd	%esi, %xmm15, %xmm1
	vmulsd	.LCPI0_1(%rip), %xmm1, %xmm1
	vaddsd	%xmm1, %xmm0, %xmm0
	leaq	(%rcx,%rcx), %rsi
	shrq	$9, %rcx
	xorq	%rsi, %rcx
	addl	$3, %edx
	andl	$31, %edx
	xorq	(%rax,%rdx,8), %rcx
.LBB0_5:                                # %for.cond.cleanup
	vcvttsd2si	%xmm0, %rax
	movq	%rax, %rdx
	vsubsd	.LCPI0_2(%rip), %xmm0, %xmm0
	vcvttsd2si	%xmm0, %rsi
	sarq	$63, %rdx
	andq	%rdx, %rsi
	orq	%rax, %rsi
	xorq	%rcx, %rsi
	movq	%rsi, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 516862d9f9610f2ea648452bdf049eb41c75ff68)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
