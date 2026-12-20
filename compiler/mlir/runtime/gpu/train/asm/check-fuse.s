	.file	"fuse.nova"
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function chain
.LCPI0_0:
	.quad	0x4008000000000000              # double 3
.LCPI0_1:
	.quad	0x3ff0000000000000              # double 1
.LCPI0_2:
	.quad	0xbfd0000000000000              # double -0.25
	.text
	.globl	chain
	.p2align	4
	.type	chain,@function
chain:                                  # @chain
	.cfi_startproc
# %bb.0:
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
	movq	%rdx, %rbx
	movq	%rsi, %r14
	movq	%rdi, %rsi
	movsd	.LCPI0_0(%rip), %xmm0           # xmm0 = [3.0E+0,0.0E+0]
	movl	$15, %edi
	callq	nova_scale@PLT
	movq	%rax, %r15
	movl	$15, %edi
	movq	%rax, %rsi
	movq	%r14, %rdx
	callq	nova_add@PLT
	movq	%rax, %r14
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$16, %edi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	callq	nova_sub@PLT
	movq	%rax, %r15
	movq	%r14, %rdi
	callq	nova_release@PLT
	movl	$16, %edi
	movq	%r15, %rsi
	callq	nova_sigmoid@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$16, %edi
	movq	%rbx, %rsi
	callq	nova_tanh@PLT
	movq	%rax, %r15
	movl	$16, %edi
	movq	%r12, %rsi
	movq	%rax, %rdx
	callq	nova_mul@PLT
	movq	%rax, %r14
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$17, %edi
	movq	%rbx, %rsi
	movq	%rbx, %rdx
	callq	nova_mul@PLT
	movq	%rax, %rbx
	movsd	.LCPI0_1(%rip), %xmm0           # xmm0 = [1.0E+0,0.0E+0]
	movl	$17, %edi
	movq	%rax, %rsi
	callq	nova_add_scalar@PLT
	movq	%rax, %r15
	movq	%rbx, %rdi
	callq	nova_release@PLT
	movl	$17, %edi
	movq	%r14, %rsi
	movq	%r15, %rdx
	callq	nova_div@PLT
	movq	%rax, %rbx
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r14, %rdi
	callq	nova_release@PLT
	movl	$17, %edi
	movq	%rbx, %rsi
	callq	nova_relu@PLT
	movq	%rax, %r14
	movq	%rbx, %rdi
	callq	nova_release@PLT
	movsd	.LCPI0_2(%rip), %xmm0           # xmm0 = [-2.5E-1,0.0E+0]
	movl	$17, %edi
	movq	%r14, %rsi
	callq	nova_add_scalar@PLT
	movq	%rax, %rbx
	movq	%r14, %rdi
	callq	nova_release@PLT
	movq	%rbx, %rax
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
	.size	chain, .Lfunc_end0-chain
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function fill
.LCPI1_0:
	.quad	0x3fd7cd35a0000000              # double 0.37189999222755432
.LCPI1_1:
	.quad	0xbff0000000000000              # double -1
.LCPI1_2:
	.quad	0x3ff0000000000000              # double 1
.LCPI1_3:
	.quad	0xbfe0000000000000              # double -0.5
.LCPI1_4:
	.quad	0x4008000000000000              # double 3
	.text
	.globl	fill
	.p2align	4
	.type	fill,@function
fill:                                   # @fill
	.cfi_startproc
# %bb.0:
	testl	%esi, %esi
	jle	.LBB1_8
# %bb.1:                                # %.preheader.lr.ph
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r13
	.cfi_def_cfa_offset 40
	pushq	%r12
	.cfi_def_cfa_offset 48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	subq	$56, %rsp
	.cfi_def_cfa_offset 112
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	movl	%edx, %ebx
	movq	%rdi, %r14
	movl	%esi, %r13d
	movl	%edx, %ebp
	xorl	%r15d, %r15d
	movsd	.LCPI1_0(%rip), %xmm1           # xmm1 = [3.7189999222755432E-1,0.0E+0]
	movsd	.LCPI1_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI1_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI1_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	movsd	.LCPI1_4(%rip), %xmm5           # xmm5 = [3.0E+0,0.0E+0]
	xorps	%xmm6, %xmm6
	jmp	.LBB1_4
	.p2align	4
.LBB1_2:                                #   in Loop: Header=BB1_4 Depth=1
	movaps	%xmm0, %xmm7
.LBB1_3:                                # %._crit_edge
                                        #   in Loop: Header=BB1_4 Depth=1
	incq	%r15
	movaps	%xmm7, %xmm0
	cmpq	%r13, %r15
	je	.LBB1_7
.LBB1_4:                                # %.preheader
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB1_6 Depth 2
	testl	%ebx, %ebx
	jle	.LBB1_2
# %bb.5:                                # %.lr.ph.preheader
                                        #   in Loop: Header=BB1_4 Depth=1
	xorl	%r12d, %r12d
	.p2align	4
.LBB1_6:                                # %.lr.ph
                                        #   Parent Loop BB1_4 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm1, %xmm0
	movapd	%xmm0, %xmm1
	addsd	%xmm2, %xmm1
	cmpltsd	%xmm0, %xmm3
	andpd	%xmm3, %xmm1
	andnpd	%xmm0, %xmm3
	orpd	%xmm1, %xmm3
	movapd	%xmm3, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm3, %xmm0
	addsd	%xmm4, %xmm0
	mulsd	%xmm5, %xmm0
	movups	%xmm6, (%rsp)
	movq	$0, 16(%rsp)
	movl	$26, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r15, %rcx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movaps	32(%rsp), %xmm7                 # 16-byte Reload
	xorps	%xmm6, %xmm6
	movsd	.LCPI1_4(%rip), %xmm5           # xmm5 = [3.0E+0,0.0E+0]
	movsd	.LCPI1_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	movsd	.LCPI1_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI1_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI1_0(%rip), %xmm1           # xmm1 = [3.7189999222755432E-1,0.0E+0]
	incq	%r12
	movaps	%xmm7, %xmm0
	cmpq	%r12, %rbp
	jne	.LBB1_6
	jmp	.LBB1_3
.LBB1_7:
	addq	$56, %rsp
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%r12
	.cfi_def_cfa_offset 40
	popq	%r13
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	.cfi_restore %rbx
	.cfi_restore %r12
	.cfi_restore %r13
	.cfi_restore %r14
	.cfi_restore %r15
	.cfi_restore %rbp
	movaps	%xmm7, %xmm0
.LBB1_8:
	retq
.Lfunc_end1:
	.size	fill, .Lfunc_end1-fill
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function main
.LCPI2_0:
	.quad	0x3fd7cd35a0000000              # double 0.37189999222755432
.LCPI2_1:
	.quad	0xbff0000000000000              # double -1
.LCPI2_2:
	.quad	0x3ff0000000000000              # double 1
.LCPI2_3:
	.quad	0xbfe0000000000000              # double -0.5
.LCPI2_4:
	.quad	0x4008000000000000              # double 3
.LCPI2_5:
	.quad	0x4000000000000000              # double 2
.LCPI2_6:
	.quad	0x3fe0000000000000              # double 0.5
.LCPI2_7:
	.quad	0x4059000000000000              # double 100
.LCPI2_8:
	.quad	0x3fd3333340000000              # double 0.30000001192092896
.LCPI2_9:
	.quad	0x3fc99999a0000000              # double 0.20000000298023224
.LCPI2_10:
	.quad	0x3fa99999a0000000              # double 0.05000000074505806
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI2_11:
	.zero	16
	.text
	.globl	main
	.p2align	4
	.type	main,@function
main:                                   # @main
	.cfi_startproc
# %bb.0:
	pushq	%rbp
	.cfi_def_cfa_offset 16
	pushq	%r15
	.cfi_def_cfa_offset 24
	pushq	%r14
	.cfi_def_cfa_offset 32
	pushq	%r13
	.cfi_def_cfa_offset 40
	pushq	%r12
	.cfi_def_cfa_offset 48
	pushq	%rbx
	.cfi_def_cfa_offset 56
	subq	$72, %rsp
	.cfi_def_cfa_offset 128
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
	leaq	nova_source_file_name(%rip), %rdi
	callq	nova_set_source_file@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	xorl	%r12d, %r12d
	movl	$5, %edx
	movl	$7, %ecx
	movl	$30, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %rbp
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movl	$5, %edx
	movl	$7, %ecx
	movl	$31, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r14
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movl	$1, %edx
	movl	$7, %ecx
	movl	$32, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r15
	xorpd	%xmm5, %xmm5
	movsd	.LCPI2_0(%rip), %xmm0           # xmm0 = [3.7189999222755432E-1,0.0E+0]
	movsd	.LCPI2_1(%rip), %xmm4           # xmm4 = [-1.0E+0,0.0E+0]
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	movsd	.LCPI2_3(%rip), %xmm3           # xmm3 = [-5.0E-1,0.0E+0]
	movsd	.LCPI2_4(%rip), %xmm2           # xmm2 = [3.0E+0,0.0E+0]
	.p2align	4
.LBB2_1:                                # %.preheader.i
                                        # =>This Inner Loop Header: Depth=1
	addsd	%xmm0, %xmm5
	movapd	%xmm5, %xmm0
	addsd	%xmm4, %xmm0
	cmpltsd	%xmm5, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm5, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	%xmm3, %xmm0
	mulsd	%xmm2, %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$26, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1, %r8d
	movl	$26, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$2, %r8d
	movl	$26, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$3, %r8d
	movl	$26, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$4, %r8d
	movl	$26, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$5, %r8d
	movl	$26, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$6, %r8d
	movl	$26, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm5                 # 16-byte Reload
	movsd	.LCPI2_0(%rip), %xmm0           # xmm0 = [3.7189999222755432E-1,0.0E+0]
	movsd	.LCPI2_1(%rip), %xmm4           # xmm4 = [-1.0E+0,0.0E+0]
	movsd	.LCPI2_3(%rip), %xmm3           # xmm3 = [-5.0E-1,0.0E+0]
	movsd	.LCPI2_4(%rip), %xmm2           # xmm2 = [3.0E+0,0.0E+0]
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	incq	%r12
	cmpq	$5, %r12
	jne	.LBB2_1
# %bb.2:                                # %.preheader.i1.preheader
	xorl	%r12d, %r12d
	.p2align	4
.LBB2_3:                                # %.preheader.i1
                                        # =>This Inner Loop Header: Depth=1
	addsd	%xmm0, %xmm5
	movapd	%xmm5, %xmm0
	addsd	%xmm4, %xmm0
	cmpltsd	%xmm5, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm5, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	%xmm3, %xmm0
	mulsd	%xmm2, %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$26, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1, %r8d
	movl	$26, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$2, %r8d
	movl	$26, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$3, %r8d
	movl	$26, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$4, %r8d
	movl	$26, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$5, %r8d
	movl	$26, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$6, %r8d
	movl	$26, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r12, %rcx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm5                 # 16-byte Reload
	movsd	.LCPI2_0(%rip), %xmm0           # xmm0 = [3.7189999222755432E-1,0.0E+0]
	movsd	.LCPI2_1(%rip), %xmm4           # xmm4 = [-1.0E+0,0.0E+0]
	movsd	.LCPI2_3(%rip), %xmm3           # xmm3 = [-5.0E-1,0.0E+0]
	movsd	.LCPI2_4(%rip), %xmm2           # xmm2 = [3.0E+0,0.0E+0]
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	incq	%r12
	cmpq	$5, %r12
	jne	.LBB2_3
# %bb.4:                                # %.preheader.i11.preheader
	addsd	%xmm0, %xmm5
	movapd	%xmm5, %xmm0
	addsd	%xmm4, %xmm0
	cmpltsd	%xmm5, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm5, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	%xmm3, %xmm0
	mulsd	%xmm2, %xmm0
	xorpd	%xmm5, %xmm5
	movupd	%xmm5, (%rsp)
	movq	$0, 16(%rsp)
	movl	$26, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1, %r8d
	movl	$26, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$2, %r8d
	movl	$26, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$3, %r8d
	movl	$26, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$4, %r8d
	movl	$26, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movapd	%xmm2, %xmm0
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [-1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	movapd	%xmm1, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm1, %xmm0
	addsd	.LCPI2_3(%rip), %xmm0
	mulsd	.LCPI2_4(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$5, %r8d
	movl	$26, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm2                 # 16-byte Reload
	addsd	.LCPI2_0(%rip), %xmm2
	movsd	.LCPI2_1(%rip), %xmm0           # xmm0 = [-1.0E+0,0.0E+0]
	addsd	%xmm2, %xmm0
	movsd	.LCPI2_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	cmpltsd	%xmm2, %xmm1
	andpd	%xmm1, %xmm0
	andnpd	%xmm2, %xmm1
	orpd	%xmm0, %xmm1
	addsd	.LCPI2_3(%rip), %xmm1
	mulsd	.LCPI2_4(%rip), %xmm1
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$6, %r8d
	movl	$26, %edi
	movq	%r15, %rsi
	movapd	%xmm1, %xmm0
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movq	%rbp, %rdi
	movq	%r15, %rsi
	movq	%r14, %rdx
	callq	chain@PLT
	movq	%rax, %r12
	movq	%rax, %rdi
	callq	nova_print_tensor@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%r15, %rdi
	movq	%r15, %rsi
	movq	%r15, %rdx
	callq	chain@PLT
	movq	%rax, %r12
	movq	%rax, %rdi
	callq	nova_print_tensor@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movsd	.LCPI2_5(%rip), %xmm0           # xmm0 = [2.0E+0,0.0E+0]
	movl	$38, %edi
	movq	%r15, %rsi
	callq	nova_scale@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$39, %edi
	movq	%rbp, %rsi
	movq	%r14, %rdx
	callq	nova_sub@PLT
	movq	%rax, %r15
	movsd	.LCPI2_6(%rip), %xmm0           # xmm0 = [5.0E-1,0.0E+0]
	movl	$39, %edi
	movq	%rax, %rsi
	callq	nova_scale@PLT
	movq	%rax, %r13
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$39, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	callq	nova_add@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%r15, %rdi
	callq	nova_print_tensor@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$40, %edi
	movq	%rbp, %rsi
	movsd	.LCPI2_5(%rip), %xmm0           # xmm0 = [2.0E+0,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r15
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movsd	.LCPI2_7(%rip), %xmm0           # xmm0 = [1.0E+2,0.0E+0]
	movl	$41, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movl	$42, %edi
	movq	%r15, %rsi
	movq	%r14, %rdx
	callq	nova_add@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r14, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_print_tensor@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movl	$7, %edx
	movl	$3, %ecx
	movl	$43, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_ones@PLT
	movq	%rax, %r15
	movsd	.LCPI2_8(%rip), %xmm0           # xmm0 = [3.0000001192092896E-1,0.0E+0]
	movl	$43, %edi
	movq	%rax, %rsi
	callq	nova_scale@PLT
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$4, %eax
	.p2align	4
.LBB2_5:                                # =>This Inner Loop Header: Depth=1
	movl	%eax, 60(%rsp)                  # 4-byte Spill
	movl	$46, %edi
	movq	%rbp, %rsi
	movq	32(%rsp), %rdx                  # 8-byte Reload
	callq	nova_matmul@PLT
	movq	%rax, %r15
	movl	$46, %edi
	movq	%rax, %rsi
	callq	nova_sigmoid@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movl	$5, %edx
	movl	$3, %ecx
	movl	$47, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_ones@PLT
	movq	%rax, %r15
	movl	$47, %edi
	movq	%rax, %rsi
	movsd	.LCPI2_9(%rip), %xmm0           # xmm0 = [2.0000000298023224E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r13
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$47, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	callq	nova_mse_loss@PLT
	movq	%rax, %r15
	movl	$48, %edi
	movq	%rax, %rsi
	callq	nova_ones_like@PLT
	movq	%rbp, %r14
	movq	%rax, %rbp
	movl	$48, %edi
	movq	%rax, %rsi
	movq	%r12, %rdx
	movq	%r13, %rcx
	callq	nova_mse_loss_grad@PLT
	movq	%rax, %rbx
	movq	%rbp, %rdi
	movq	%r14, %rbp
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$48, %edi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	callq	nova_sigmoid_grad@PLT
	movq	%rax, %r13
	movq	%rbx, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$48, %edi
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	32(%rsp), %r14                  # 8-byte Reload
	movq	%r14, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %rbx
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$48, %edi
	movq	%r14, %rsi
	movq	%rbx, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%rbx, %rdi
	callq	nova_release@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$49, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 64(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	movsd	64(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	movq	%r14, %rdi
	movsd	.LCPI2_10(%rip), %xmm0          # xmm0 = [5.000000074505806E-2,0.0E+0]
	callq	nova_grad_step@PLT
	movl	60(%rsp), %eax                  # 4-byte Reload
	decl	%eax
	jne	.LBB2_5
# %bb.6:
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movq	32(%rsp), %rbx                  # 8-byte Reload
	movq	%rbx, %rdi
	callq	nova_print_tensor@PLT
	movq	%rbx, %rdi
	callq	nova_release@PLT
	xorl	%eax, %eax
	addq	$72, %rsp
	.cfi_def_cfa_offset 56
	popq	%rbx
	.cfi_def_cfa_offset 48
	popq	%r12
	.cfi_def_cfa_offset 40
	popq	%r13
	.cfi_def_cfa_offset 32
	popq	%r14
	.cfi_def_cfa_offset 24
	popq	%r15
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end2:
	.size	main, .Lfunc_end2-main
	.cfi_endproc
                                        # -- End function
	.type	nova_source_file_name,@object   # @nova_source_file_name
	.section	.rodata,"a",@progbits
	.p2align	4, 0x0
nova_source_file_name:
	.asciz	"../../../test/Run/fuse.nova"
	.size	nova_source_file_name, 28

	.section	".note.GNU-stack","",@progbits
