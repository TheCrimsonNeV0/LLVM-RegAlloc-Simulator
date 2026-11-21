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
	movq	(%rdx), %rax
	andl	$1023, %eax                     # imm = 0x3FF
	vcvtsi2sd	%eax, %xmm15, %xmm0
	testq	%rdi, %rdi
	je	.LBB0_5
# %bb.1:                                # %for.body.preheader
	cmpq	$1, %rdi
	jne	.LBB0_6
# %bb.2:
	xorl	%eax, %eax
	jmp	.LBB0_3
.LBB0_6:                                # %for.body.preheader.new
	movq	%rdi, %rcx
	andq	$-2, %rcx
	xorl	%eax, %eax
	vmovsd	.LCPI0_0(%rip), %xmm1           # xmm1 = [1.0009765625E+0,0.0E+0]
	vmovsd	.LCPI0_1(%rip), %xmm2           # xmm2 = [1.25E-1,0.0E+0]
	.p2align	4
.LBB0_7:                                # %for.body
                                        # =>This Inner Loop Header: Depth=1
	vmulsd	%xmm1, %xmm0, %xmm0
	movl	%eax, %r8d
	andl	$30, %r8d
	movq	(%rdx,%r8,8), %r9
	andl	$1023, %r9d                     # imm = 0x3FF
	vcvtsi2sd	%r9d, %xmm15, %xmm3
	vmulsd	%xmm2, %xmm3, %xmm3
	vaddsd	%xmm3, %xmm0, %xmm0
	leaq	(%rsi,%rsi), %r9
	shrq	$9, %rsi
	xorq	%r9, %rsi
	leal	3(%rax), %r9d
	andl	$31, %r9d
	xorq	(%rdx,%r9,8), %rsi
	movq	8(%rdx,%r8,8), %r8
	andl	$1023, %r8d                     # imm = 0x3FF
	vcvtsi2sd	%r8d, %xmm15, %xmm3
	vmulsd	%xmm1, %xmm0, %xmm0
	vmulsd	%xmm2, %xmm3, %xmm3
	vaddsd	%xmm3, %xmm0, %xmm0
	leaq	(%rsi,%rsi), %r8
	shrq	$9, %rsi
	xorq	%r8, %rsi
	leal	4(%rax), %r8d
	andl	$30, %r8d
	xorq	(%rdx,%r8,8), %rsi
	addq	$2, %rax
	cmpq	%rax, %rcx
	jne	.LBB0_7
.LBB0_3:                                # %for.cond.cleanup.loopexit.unr-lcssa
	testb	$1, %dil
	je	.LBB0_5
# %bb.4:                                # %for.body.epil
	vmulsd	.LCPI0_0(%rip), %xmm0, %xmm0
	movl	%eax, %ecx
	andl	$31, %ecx
	movq	(%rdx,%rcx,8), %rcx
	andl	$1023, %ecx                     # imm = 0x3FF
	vcvtsi2sd	%ecx, %xmm15, %xmm1
	vmulsd	.LCPI0_1(%rip), %xmm1, %xmm1
	vaddsd	%xmm1, %xmm0, %xmm0
	leaq	(%rsi,%rsi), %rcx
	shrq	$9, %rsi
	xorq	%rcx, %rsi
	addl	$3, %eax
	andl	$31, %eax
	xorq	(%rdx,%rax,8), %rsi
.LBB0_5:                                # %for.cond.cleanup
	vcvttsd2si	%xmm0, %rcx
	movq	%rcx, %rdx
	vsubsd	.LCPI0_2(%rip), %xmm0, %xmm0
	vcvttsd2si	%xmm0, %rax
	sarq	$63, %rdx
	andq	%rdx, %rax
	orq	%rcx, %rax
	xorq	%rsi, %rax
	retq
.Lfunc_end0:
	.size	kernel, .Lfunc_end0-kernel
	.cfi_endproc
                                        # -- End function
	.ident	"clang version 21.1.0 (https://github.com/TheCrimsonNeV0/LLVM-RegAlloc-Simulator.git 91cb6cade2d4c17106167148bb79a3bd62851d6f)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
