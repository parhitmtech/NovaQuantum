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
	movq	%rdi, %r15
	movl	$15, %edi
	movl	$43, %esi
	movq	%r15, %rdx
	movq	%r14, %rcx
	callq	nova_kernel_shape@PLT
	movl	$16, %edi
	movl	$45, %esi
	movq	%rax, %rdx
	movq	%rbx, %rcx
	callq	nova_kernel_shape@PLT
	movl	$16, %edi
	movl	$42, %esi
	movq	%rax, %rdx
	movq	%rbx, %rcx
	callq	nova_kernel_shape@PLT
	movq	%rax, %r12
	movl	$17, %edi
	movl	$42, %esi
	movq	%rbx, %rdx
	movq	%rbx, %rcx
	callq	nova_kernel_shape@PLT
	movl	$17, %edi
	movl	$47, %esi
	movq	%r12, %rdx
	movq	%rax, %rcx
	callq	nova_kernel_shape@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r14, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%rbx, %rdi
	callq	nova_kernel_tensor@PLT
	movsd	.LCPI0_0(%rip), %xmm0           # xmm0 = [3.0E+0,0.0E+0]
	callq	nova_kernel_number@PLT
	movsd	.LCPI0_1(%rip), %xmm0           # xmm0 = [1.0E+0,0.0E+0]
	callq	nova_kernel_number@PLT
	movsd	.LCPI0_2(%rip), %xmm0           # xmm0 = [-2.5E-1,0.0E+0]
	callq	nova_kernel_number@PLT
	movq	nova_kernel_0@GOTPCREL(%rip), %rdx
	leaq	nova_kernels_ptx(%rip), %rcx
	leaq	nova_kernel_0_name(%rip), %r8
	movl	$17, %edi
	movq	%r12, %rsi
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
	jmp	nova_kernel_run@PLT             # TAILCALL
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
	movq	%rax, %r13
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
	movq	%r13, %rsi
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
	movq	%r13, %rsi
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
	movq	%r13, %rsi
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
	movq	%r13, %rsi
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
	movq	%r13, %rsi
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
	movq	%r13, %rsi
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
	movq	%r13, %rsi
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
	movq	%r13, %rdi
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
	movl	$39, %edi
	movl	$45, %esi
	movq	%r13, %rdx
	movq	%r14, %rcx
	callq	nova_kernel_shape@PLT
	movl	$39, %edi
	movl	$43, %esi
	movq	%r15, %rdx
	movq	%rax, %rcx
	callq	nova_kernel_shape@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r13, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r14, %rdi
	callq	nova_kernel_tensor@PLT
	movsd	.LCPI2_5(%rip), %xmm0           # xmm0 = [2.0E+0,0.0E+0]
	callq	nova_kernel_number@PLT
	movsd	.LCPI2_6(%rip), %xmm0           # xmm0 = [5.0E-1,0.0E+0]
	callq	nova_kernel_number@PLT
	movq	nova_kernel_1@GOTPCREL(%rip), %rdx
	leaq	nova_kernels_ptx(%rip), %rcx
	leaq	nova_kernel_1_name(%rip), %r8
	movl	$39, %edi
	movq	%r12, %rsi
	callq	nova_kernel_run@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_print_tensor@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$40, %edi
	movq	%r13, %rsi
	movsd	.LCPI2_5(%rip), %xmm0           # xmm0 = [2.0E+0,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r15
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movsd	.LCPI2_7(%rip), %xmm0           # xmm0 = [1.0E+2,0.0E+0]
	movl	$41, %edi
	movq	%r13, %rsi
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
	movl	$4, %r14d
	movq	%r13, 64(%rsp)                  # 8-byte Spill
	.p2align	4
.LBB2_5:                                # =>This Inner Loop Header: Depth=1
	movl	$46, %edi
	movq	%r13, %rsi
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
	movq	%rax, %r13
	movl	$47, %edi
	movq	%rax, %rsi
	movsd	.LCPI2_9(%rip), %xmm0           # xmm0 = [2.0000000298023224E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$47, %edi
	movq	%r12, %rsi
	movq	%r15, %rdx
	callq	nova_mse_loss@PLT
	movq	%rax, %rbp
	movl	$48, %edi
	movq	%rax, %rsi
	callq	nova_ones_like@PLT
	movq	%rax, %r13
	movq	%r12, %rdi
	callq	nova_kernel_size@PLT
	xorps	%xmm0, %xmm0
	cvtsi2sd	%rax, %xmm0
	movsd	.LCPI2_5(%rip), %xmm1           # xmm1 = [2.0E+0,0.0E+0]
	divsd	%xmm0, %xmm1
	movsd	%xmm1, 56(%rsp)                 # 8-byte Spill
	movq	%r13, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r12, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r15, %rdi
	callq	nova_kernel_tensor@PLT
	movsd	56(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_kernel_number@PLT
	movl	$48, %edi
	movq	%r12, %rsi
	movq	nova_kernel_2@GOTPCREL(%rip), %rdx
	leaq	nova_kernels_ptx(%rip), %rcx
	leaq	nova_kernel_2_name(%rip), %r8
	callq	nova_kernel_run@PLT
	movq	%rax, %rbx
	movq	%r13, %rdi
	movq	64(%rsp), %r13                  # 8-byte Reload
	callq	nova_release@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$48, %edi
	movq	%rbx, %rsi
	movq	%r13, %rdx
	movq	32(%rsp), %r12                  # 8-byte Reload
	movq	%r12, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r15
	movq	%rbx, %rdi
	callq	nova_release@PLT
	movl	$48, %edi
	movq	%r12, %rsi
	movq	%r15, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$49, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 56(%rsp)                 # 8-byte Spill
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movsd	56(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	movq	%r12, %rdi
	movsd	.LCPI2_10(%rip), %xmm0          # xmm0 = [5.000000074505806E-2,0.0E+0]
	callq	nova_grad_step@PLT
	decl	%r14d
	jne	.LBB2_5
# %bb.6:
	movq	%r13, %rdi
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
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0                          # -- Begin function nova_kernel_0
.LCPI3_0:
	.quad	0x8000000000000000              # double -0
	.quad	0x8000000000000000              # double -0
.LCPI3_1:
	.quad	0x3ff0000000000000              # double 1
	.quad	0x3ff0000000000000              # double 1
.LCPI3_4:
	.zero	16
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI3_2:
	.quad	0x3ff0000000000000              # double 1
.LCPI3_3:
	.quad	0x0000000000000000              # double 0
	.text
	.globl	nova_kernel_0
	.p2align	4
	.type	nova_kernel_0,@function
nova_kernel_0:                          # @nova_kernel_0
# %bb.0:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$232, %rsp
	movq	%rsi, %rbx
	movq	%rdi, %r12
	movq	16(%rdx), %rsi
	movq	24(%rdx), %rax
	movq	%rax, 40(%rsp)                  # 8-byte Spill
	movq	32(%rdx), %r14
	movq	40(%rdx), %rax
	movq	%rax, 8(%rsp)                   # 8-byte Spill
	movq	48(%rdx), %r13
	movq	56(%rdx), %rax
	movq	%rax, (%rsp)                    # 8-byte Spill
	movq	64(%rdx), %rbp
	movsd	72(%rdx), %xmm0                 # xmm0 = mem[0],zero
	movaps	%xmm0, 48(%rsp)                 # 16-byte Spill
	movsd	80(%rdx), %xmm0                 # xmm0 = mem[0],zero
	movsd	88(%rdx), %xmm1                 # xmm1 = mem[0],zero
	movq	%r13, %rax
	andq	%r14, %rax
	testq	%rbp, %rax
	movq	%rsi, 88(%rsp)                  # 8-byte Spill
	movapd	%xmm0, 160(%rsp)                # 16-byte Spill
	movapd	%xmm1, 144(%rsp)                # 16-byte Spill
	je	.LBB3_10
# %bb.1:                                # %.preheader5
	movq	%rbx, %r8
	subq	%r12, %r8
	jle	.LBB3_16
# %bb.2:                                # %.lr.ph.preheader
	cmpq	$2, %r8
	jae	.LBB3_4
# %bb.3:
	movq	%r12, %r14
	movq	40(%rsp), %r15                  # 8-byte Reload
	movq	8(%rsp), %r12                   # 8-byte Reload
	movq	(%rsp), %r13                    # 8-byte Reload
	movapd	48(%rsp), %xmm1                 # 16-byte Reload
	jmp	.LBB3_9
.LBB3_10:                               # %.preheader
	cmpq	%r12, %rbx
	jle	.LBB3_16
# %bb.11:
	movq	8(%rdx), %r15
	jmp	.LBB3_12
	.p2align	4
.LBB3_14:                               #   in Loop: Header=BB3_12 Depth=1
	movq	%r12, %rax
	xorl	%edx, %edx
	divq	%r15
.LBB3_15:                               #   in Loop: Header=BB3_12 Depth=1
	movq	8(%rsp), %rdi                   # 8-byte Reload
	movq	(%rsp), %r8                     # 8-byte Reload
	movapd	48(%rsp), %xmm1                 # 16-byte Reload
	testq	%r14, %r14
	movq	%r12, %rax
	cmoveq	%rdx, %rax
	testq	%r13, %r13
	movq	%r12, %rcx
	cmoveq	%rdx, %rcx
	testq	%rbp, %rbp
	movq	40(%rsp), %rsi                  # 8-byte Reload
	movsd	(%rsi,%rax,8), %xmm0            # xmm0 = mem[0],zero
	mulsd	%xmm1, %xmm0
	addsd	(%rdi,%rcx,8), %xmm0
	cmovneq	%r12, %rdx
	movsd	(%r8,%rdx,8), %xmm1             # xmm1 = mem[0],zero
	movsd	%xmm1, 16(%rsp)                 # 8-byte Spill
	subsd	%xmm1, %xmm0
	xorpd	.LCPI3_0(%rip), %xmm0
	callq	exp@PLT
	movsd	.LCPI3_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	divsd	%xmm0, %xmm1
	movsd	%xmm1, 64(%rsp)                 # 8-byte Spill
	movsd	16(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	tanh@PLT
	mulsd	64(%rsp), %xmm0                 # 8-byte Folded Reload
	movsd	16(%rsp), %xmm1                 # 8-byte Reload
                                        # xmm1 = mem[0],zero
	mulsd	%xmm1, %xmm1
	addsd	160(%rsp), %xmm1                # 16-byte Folded Reload
	divsd	%xmm1, %xmm0
	maxsd	.LCPI3_3(%rip), %xmm0
	addsd	144(%rsp), %xmm0                # 16-byte Folded Reload
	movq	88(%rsp), %rax                  # 8-byte Reload
	movsd	%xmm0, (%rax,%r12,8)
	incq	%r12
	cmpq	%r12, %rbx
	je	.LBB3_16
.LBB3_12:                               # =>This Inner Loop Header: Depth=1
	movq	%r12, %rax
	orq	%r15, %rax
	shrq	$32, %rax
	jne	.LBB3_14
# %bb.13:                               #   in Loop: Header=BB3_12 Depth=1
	movl	%r12d, %eax
	xorl	%edx, %edx
	divl	%r15d
                                        # kill: def $edx killed $edx def $rdx
	jmp	.LBB3_15
.LBB3_4:                                # %vector.memcheck
	movq	%rsi, %rax
	movq	40(%rsp), %rdx                  # 8-byte Reload
	subq	%rdx, %rax
	cmpq	$16, %rax
	setb	%al
	movq	%rsi, %rcx
	movq	8(%rsp), %rdi                   # 8-byte Reload
	subq	%rdi, %rcx
	cmpq	$16, %rcx
	setb	%cl
	orb	%al, %cl
	movq	%rsi, %rax
	movq	(%rsp), %r13                    # 8-byte Reload
	subq	%r13, %rax
	cmpq	$16, %rax
	setb	%al
	orb	%cl, %al
	je	.LBB3_6
# %bb.5:
	movq	%r12, %r14
	movq	%rdx, %r15
	movq	%rdi, %r12
	movapd	48(%rsp), %xmm1                 # 16-byte Reload
	jmp	.LBB3_9
.LBB3_6:                                # %vector.ph
	movq	%r8, 120(%rsp)                  # 8-byte Spill
	movq	%r8, %r15
	andq	$-2, %r15
	leaq	(%r12,%r15), %r14
	movapd	48(%rsp), %xmm2                 # 16-byte Reload
	unpcklpd	%xmm2, %xmm2                    # xmm2 = xmm2[0,0]
	movapd	%xmm2, 208(%rsp)                # 16-byte Spill
	unpcklpd	%xmm0, %xmm0                    # xmm0 = xmm0[0,0]
	movapd	%xmm0, 192(%rsp)                # 16-byte Spill
	unpcklpd	%xmm1, %xmm1                    # xmm1 = xmm1[0,0]
	movapd	%xmm1, 176(%rsp)                # 16-byte Spill
	leaq	(%rdx,%r12,8), %rax
	movq	%rax, 136(%rsp)                 # 8-byte Spill
	leaq	(%rdi,%r12,8), %rax
	movq	%rax, 128(%rsp)                 # 8-byte Spill
	leaq	(%r13,%r12,8), %r13
	leaq	(%rsi,%r12,8), %r12
	xorl	%ebp, %ebp
	.p2align	4
.LBB3_7:                                # %vector.body
                                        # =>This Inner Loop Header: Depth=1
	movq	136(%rsp), %rax                 # 8-byte Reload
	movupd	(%rax,%rbp,8), %xmm1
	mulpd	208(%rsp), %xmm1                # 16-byte Folded Reload
	movq	128(%rsp), %rax                 # 8-byte Reload
	movupd	(%rax,%rbp,8), %xmm0
	addpd	%xmm1, %xmm0
	movupd	(%r13,%rbp,8), %xmm1
	movapd	%xmm1, 16(%rsp)                 # 16-byte Spill
	subpd	%xmm1, %xmm0
	xorpd	.LCPI3_0(%rip), %xmm0
	movapd	%xmm0, 96(%rsp)                 # 16-byte Spill
	callq	exp@PLT
	movapd	%xmm0, 64(%rsp)                 # 16-byte Spill
	pshufd	$238, 96(%rsp), %xmm0           # 16-byte Folded Reload
                                        # xmm0 = mem[2,3,2,3]
	callq	exp@PLT
	movdqa	64(%rsp), %xmm1                 # 16-byte Reload
	punpcklqdq	%xmm0, %xmm1            # xmm1 = xmm1[0],xmm0[0]
	movapd	.LCPI3_1(%rip), %xmm0           # xmm0 = [1.0E+0,1.0E+0]
	addpd	%xmm0, %xmm1
	divpd	%xmm1, %xmm0
	movapd	%xmm0, 64(%rsp)                 # 16-byte Spill
	movaps	16(%rsp), %xmm0                 # 16-byte Reload
	callq	tanh@PLT
	movaps	%xmm0, 96(%rsp)                 # 16-byte Spill
	movapd	16(%rsp), %xmm0                 # 16-byte Reload
	unpckhpd	%xmm0, %xmm0                    # xmm0 = xmm0[1,1]
	callq	tanh@PLT
	movapd	96(%rsp), %xmm1                 # 16-byte Reload
	unpcklpd	%xmm0, %xmm1                    # xmm1 = xmm1[0],xmm0[0]
	mulpd	64(%rsp), %xmm1                 # 16-byte Folded Reload
	movapd	16(%rsp), %xmm0                 # 16-byte Reload
	mulpd	%xmm0, %xmm0
	addpd	192(%rsp), %xmm0                # 16-byte Folded Reload
	divpd	%xmm0, %xmm1
	maxpd	.LCPI3_4(%rip), %xmm1
	addpd	176(%rsp), %xmm1                # 16-byte Folded Reload
	movupd	%xmm1, (%r12,%rbp,8)
	addq	$2, %rbp
	cmpq	%rbp, %r15
	jne	.LBB3_7
# %bb.8:                                # %middle.block
	cmpq	%r15, 120(%rsp)                 # 8-byte Folded Reload
	movq	40(%rsp), %r15                  # 8-byte Reload
	movq	8(%rsp), %r12                   # 8-byte Reload
	movq	(%rsp), %r13                    # 8-byte Reload
	movapd	48(%rsp), %xmm1                 # 16-byte Reload
	je	.LBB3_16
	.p2align	4
.LBB3_9:                                # %.lr.ph
                                        # =>This Inner Loop Header: Depth=1
	movsd	(%r15,%r14,8), %xmm0            # xmm0 = mem[0],zero
	mulsd	%xmm1, %xmm0
	addsd	(%r12,%r14,8), %xmm0
	movsd	(%r13,%r14,8), %xmm1            # xmm1 = mem[0],zero
	movsd	%xmm1, 16(%rsp)                 # 8-byte Spill
	subsd	%xmm1, %xmm0
	xorpd	.LCPI3_0(%rip), %xmm0
	callq	exp@PLT
	movsd	.LCPI3_2(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	addsd	%xmm1, %xmm0
	divsd	%xmm0, %xmm1
	movsd	%xmm1, 64(%rsp)                 # 8-byte Spill
	movsd	16(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	tanh@PLT
	movapd	48(%rsp), %xmm1                 # 16-byte Reload
	mulsd	64(%rsp), %xmm0                 # 8-byte Folded Reload
	movsd	16(%rsp), %xmm2                 # 8-byte Reload
                                        # xmm2 = mem[0],zero
	mulsd	%xmm2, %xmm2
	addsd	160(%rsp), %xmm2                # 16-byte Folded Reload
	divsd	%xmm2, %xmm0
	maxsd	.LCPI3_3(%rip), %xmm0
	addsd	144(%rsp), %xmm0                # 16-byte Folded Reload
	movq	88(%rsp), %rax                  # 8-byte Reload
	movsd	%xmm0, (%rax,%r14,8)
	incq	%r14
	cmpq	%r14, %rbx
	jne	.LBB3_9
.LBB3_16:                               # %.loopexit
	addq	$232, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end3:
	.size	nova_kernel_0, .Lfunc_end3-nova_kernel_0
                                        # -- End function
	.globl	nova_kernel_1                   # -- Begin function nova_kernel_1
	.p2align	4
	.type	nova_kernel_1,@function
nova_kernel_1:                          # @nova_kernel_1
# %bb.0:
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	movq	16(%rdx), %rcx
	movq	24(%rdx), %r8
	movq	32(%rdx), %r11
	movq	40(%rdx), %r9
	movq	48(%rdx), %rbx
	movq	56(%rdx), %r10
	movq	64(%rdx), %r14
	movupd	72(%rdx), %xmm0
	movq	%rbx, %rax
	andq	%r11, %rax
	testq	%r14, %rax
	je	.LBB4_4
# %bb.1:                                # %.preheader5
	movq	%rsi, %rdx
	subq	%rdi, %rdx
	jle	.LBB4_19
# %bb.2:                                # %.lr.ph.preheader
	cmpq	$6, %rdx
	jb	.LBB4_3
# %bb.10:                               # %vector.memcheck
	movq	%rcx, %rax
	subq	%r8, %rax
	cmpq	$32, %rax
	setb	%al
	movq	%rcx, %r11
	subq	%r9, %r11
	cmpq	$32, %r11
	setb	%r11b
	orb	%al, %r11b
	movq	%rcx, %rax
	subq	%r10, %rax
	cmpq	$32, %rax
	setb	%al
	orb	%r11b, %al
	je	.LBB4_12
.LBB4_3:
	movq	%rdi, %rax
.LBB4_15:                               # %.lr.ph.preheader23
	movl	%esi, %edi
	subl	%eax, %edi
	leaq	1(%rax), %rdx
	testb	$1, %dil
	je	.LBB4_17
# %bb.16:                               # %.lr.ph.prol
	movsd	(%r9,%rax,8), %xmm1             # xmm1 = mem[0],zero
	subsd	(%r10,%rax,8), %xmm1
	movsd	(%r8,%rax,8), %xmm2             # xmm2 = mem[0],zero
	unpcklpd	%xmm1, %xmm2                    # xmm2 = xmm2[0],xmm1[0]
	mulpd	%xmm0, %xmm2
	movapd	%xmm2, %xmm1
	unpckhpd	%xmm2, %xmm1                    # xmm1 = xmm1[1],xmm2[1]
	addsd	%xmm2, %xmm1
	movsd	%xmm1, (%rcx,%rax,8)
	movq	%rdx, %rax
.LBB4_17:                               # %.lr.ph.prol.loopexit
	cmpq	%rdx, %rsi
	je	.LBB4_19
	.p2align	4
.LBB4_18:                               # %.lr.ph
                                        # =>This Inner Loop Header: Depth=1
	movsd	(%r9,%rax,8), %xmm1             # xmm1 = mem[0],zero
	subsd	(%r10,%rax,8), %xmm1
	movsd	(%r8,%rax,8), %xmm2             # xmm2 = mem[0],zero
	unpcklpd	%xmm1, %xmm2                    # xmm2 = xmm2[0],xmm1[0]
	mulpd	%xmm0, %xmm2
	movapd	%xmm2, %xmm1
	unpckhpd	%xmm2, %xmm1                    # xmm1 = xmm1[1],xmm2[1]
	addsd	%xmm2, %xmm1
	movsd	%xmm1, (%rcx,%rax,8)
	movsd	8(%r9,%rax,8), %xmm1            # xmm1 = mem[0],zero
	subsd	8(%r10,%rax,8), %xmm1
	movsd	8(%r8,%rax,8), %xmm2            # xmm2 = mem[0],zero
	unpcklpd	%xmm1, %xmm2                    # xmm2 = xmm2[0],xmm1[0]
	mulpd	%xmm0, %xmm2
	movapd	%xmm2, %xmm1
	unpckhpd	%xmm2, %xmm1                    # xmm1 = xmm1[1],xmm2[1]
	addsd	%xmm2, %xmm1
	movsd	%xmm1, 8(%rcx,%rax,8)
	addq	$2, %rax
	cmpq	%rax, %rsi
	jne	.LBB4_18
	jmp	.LBB4_19
.LBB4_4:                                # %.preheader
	cmpq	%rdi, %rsi
	jle	.LBB4_19
# %bb.5:
	movq	8(%rdx), %r15
	jmp	.LBB4_8
	.p2align	4
.LBB4_6:                                #   in Loop: Header=BB4_8 Depth=1
	movq	%rdi, %rax
	xorl	%edx, %edx
	divq	%r15
.LBB4_7:                                #   in Loop: Header=BB4_8 Depth=1
	testq	%r11, %r11
	movq	%rdi, %rax
	cmoveq	%rdx, %rax
	testq	%rbx, %rbx
	movq	%rdi, %r12
	cmoveq	%rdx, %r12
	testq	%r14, %r14
	cmovneq	%rdi, %rdx
	movsd	(%r9,%r12,8), %xmm1             # xmm1 = mem[0],zero
	subsd	(%r10,%rdx,8), %xmm1
	movsd	(%r8,%rax,8), %xmm2             # xmm2 = mem[0],zero
	unpcklpd	%xmm1, %xmm2                    # xmm2 = xmm2[0],xmm1[0]
	mulpd	%xmm0, %xmm2
	movapd	%xmm2, %xmm1
	unpckhpd	%xmm2, %xmm1                    # xmm1 = xmm1[1],xmm2[1]
	addsd	%xmm2, %xmm1
	movsd	%xmm1, (%rcx,%rdi,8)
	incq	%rdi
	cmpq	%rdi, %rsi
	je	.LBB4_19
.LBB4_8:                                # =>This Inner Loop Header: Depth=1
	movq	%rdi, %rax
	orq	%r15, %rax
	shrq	$32, %rax
	jne	.LBB4_6
# %bb.9:                                #   in Loop: Header=BB4_8 Depth=1
	movl	%edi, %eax
	xorl	%edx, %edx
	divl	%r15d
                                        # kill: def $edx killed $edx def $rdx
	jmp	.LBB4_7
.LBB4_12:                               # %vector.ph
	movq	%rdx, %r11
	andq	$-4, %r11
	leaq	(%rdi,%r11), %rax
	movapd	%xmm0, %xmm1
	unpcklpd	%xmm0, %xmm1                    # xmm1 = xmm1[0],xmm0[0]
	movapd	%xmm0, %xmm2
	unpckhpd	%xmm0, %xmm2                    # xmm2 = xmm2[1],xmm0[1]
	leaq	16(%r8,%rdi,8), %rbx
	leaq	(%r9,%rdi,8), %r14
	addq	$16, %r14
	leaq	(%r10,%rdi,8), %r15
	addq	$16, %r15
	leaq	(%rcx,%rdi,8), %rdi
	addq	$16, %rdi
	xorl	%r12d, %r12d
	.p2align	4
.LBB4_13:                               # %vector.body
                                        # =>This Inner Loop Header: Depth=1
	movupd	-16(%rbx,%r12,8), %xmm3
	movupd	(%rbx,%r12,8), %xmm4
	mulpd	%xmm1, %xmm3
	mulpd	%xmm1, %xmm4
	movupd	-16(%r14,%r12,8), %xmm5
	movupd	(%r14,%r12,8), %xmm6
	movupd	-16(%r15,%r12,8), %xmm7
	subpd	%xmm7, %xmm5
	movupd	(%r15,%r12,8), %xmm7
	subpd	%xmm7, %xmm6
	mulpd	%xmm2, %xmm5
	addpd	%xmm3, %xmm5
	mulpd	%xmm2, %xmm6
	addpd	%xmm4, %xmm6
	movupd	%xmm5, -16(%rdi,%r12,8)
	movupd	%xmm6, (%rdi,%r12,8)
	addq	$4, %r12
	cmpq	%r12, %r11
	jne	.LBB4_13
# %bb.14:                               # %middle.block
	cmpq	%r11, %rdx
	jne	.LBB4_15
.LBB4_19:                               # %.loopexit
	popq	%rbx
	popq	%r12
	popq	%r14
	popq	%r15
	retq
.Lfunc_end4:
	.size	nova_kernel_1, .Lfunc_end4-nova_kernel_1
                                        # -- End function
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0                          # -- Begin function nova_kernel_2
.LCPI5_0:
	.quad	0x3ff0000000000000              # double 1
	.quad	0x3ff0000000000000              # double 1
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI5_1:
	.quad	0x3ff0000000000000              # double 1
	.text
	.globl	nova_kernel_2
	.p2align	4
	.type	nova_kernel_2,@function
nova_kernel_2:                          # @nova_kernel_2
# %bb.0:
	movq	%rsi, %r9
	subq	%rdi, %r9
	jle	.LBB5_14
# %bb.1:                                # %.lr.ph.preheader
	pushq	%r14
	pushq	%rbx
	movq	16(%rdx), %rax
	movq	24(%rdx), %r10
	movq	40(%rdx), %rcx
	movq	56(%rdx), %r8
	movsd	72(%rdx), %xmm0                 # xmm0 = mem[0],zero
	mulsd	(%r10), %xmm0
	cmpq	$4, %r9
	jb	.LBB5_2
# %bb.3:                                # %vector.memcheck
	movq	%rax, %rdx
	subq	%rcx, %rdx
	cmpq	$32, %rdx
	setb	%dl
	movq	%rax, %r10
	subq	%r8, %r10
	cmpq	$32, %r10
	setb	%r10b
	orb	%dl, %r10b
	je	.LBB5_5
.LBB5_2:
	movq	%rdi, %rdx
.LBB5_8:                                # %.lr.ph.preheader5
	movl	%esi, %r9d
	subl	%edx, %r9d
	leaq	1(%rdx), %rdi
	testb	$1, %r9b
	je	.LBB5_10
# %bb.9:                                # %.lr.ph.prol
	movsd	(%rcx,%rdx,8), %xmm1            # xmm1 = mem[0],zero
	movapd	%xmm1, %xmm2
	subsd	(%r8,%rdx,8), %xmm2
	mulsd	%xmm0, %xmm2
	mulsd	%xmm1, %xmm2
	movsd	.LCPI5_1(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	subsd	%xmm1, %xmm3
	mulsd	%xmm2, %xmm3
	movsd	%xmm3, (%rax,%rdx,8)
	movq	%rdi, %rdx
.LBB5_10:                               # %.lr.ph.prol.loopexit
	cmpq	%rdi, %rsi
	je	.LBB5_13
# %bb.11:                               # %.lr.ph.preheader6
	movsd	.LCPI5_1(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	.p2align	4
.LBB5_12:                               # %.lr.ph
                                        # =>This Inner Loop Header: Depth=1
	movsd	(%rcx,%rdx,8), %xmm2            # xmm2 = mem[0],zero
	movapd	%xmm2, %xmm3
	subsd	(%r8,%rdx,8), %xmm3
	mulsd	%xmm0, %xmm3
	mulsd	%xmm2, %xmm3
	movapd	%xmm1, %xmm4
	subsd	%xmm2, %xmm4
	mulsd	%xmm3, %xmm4
	movsd	%xmm4, (%rax,%rdx,8)
	movsd	8(%rcx,%rdx,8), %xmm2           # xmm2 = mem[0],zero
	movapd	%xmm2, %xmm3
	subsd	8(%r8,%rdx,8), %xmm3
	mulsd	%xmm0, %xmm3
	mulsd	%xmm2, %xmm3
	movapd	%xmm1, %xmm4
	subsd	%xmm2, %xmm4
	mulsd	%xmm3, %xmm4
	movsd	%xmm4, 8(%rax,%rdx,8)
	addq	$2, %rdx
	cmpq	%rdx, %rsi
	jne	.LBB5_12
	jmp	.LBB5_13
.LBB5_5:                                # %vector.ph
	movq	%r9, %r10
	andq	$-4, %r10
	leaq	(%rdi,%r10), %rdx
	movapd	%xmm0, %xmm1
	unpcklpd	%xmm0, %xmm1                    # xmm1 = xmm1[0],xmm0[0]
	leaq	(%rcx,%rdi,8), %r11
	addq	$16, %r11
	leaq	(%r8,%rdi,8), %rbx
	addq	$16, %rbx
	leaq	(%rax,%rdi,8), %rdi
	addq	$16, %rdi
	xorl	%r14d, %r14d
	movapd	.LCPI5_0(%rip), %xmm2           # xmm2 = [1.0E+0,1.0E+0]
	.p2align	4
.LBB5_6:                                # %vector.body
                                        # =>This Inner Loop Header: Depth=1
	movupd	-16(%r11,%r14,8), %xmm3
	movupd	(%r11,%r14,8), %xmm4
	movupd	-16(%rbx,%r14,8), %xmm5
	movupd	(%rbx,%r14,8), %xmm6
	movapd	%xmm3, %xmm7
	subpd	%xmm5, %xmm7
	movapd	%xmm4, %xmm5
	subpd	%xmm6, %xmm5
	mulpd	%xmm1, %xmm7
	mulpd	%xmm1, %xmm5
	mulpd	%xmm3, %xmm7
	mulpd	%xmm4, %xmm5
	movapd	%xmm2, %xmm6
	subpd	%xmm3, %xmm6
	mulpd	%xmm7, %xmm6
	movapd	%xmm2, %xmm3
	subpd	%xmm4, %xmm3
	mulpd	%xmm5, %xmm3
	movupd	%xmm6, -16(%rdi,%r14,8)
	movupd	%xmm3, (%rdi,%r14,8)
	addq	$4, %r14
	cmpq	%r14, %r10
	jne	.LBB5_6
# %bb.7:                                # %middle.block
	cmpq	%r10, %r9
	jne	.LBB5_8
.LBB5_13:
	popq	%rbx
	popq	%r14
.LBB5_14:                               # %._crit_edge
	retq
.Lfunc_end5:
	.size	nova_kernel_2, .Lfunc_end5-nova_kernel_2
                                        # -- End function
	.type	nova_kernel_2_name,@object      # @nova_kernel_2_name
	.section	.rodata,"a",@progbits
nova_kernel_2_name:
	.asciz	"nova_kernel_2"
	.size	nova_kernel_2_name, 14

	.type	nova_kernel_1_name,@object      # @nova_kernel_1_name
nova_kernel_1_name:
	.asciz	"nova_kernel_1"
	.size	nova_kernel_1_name, 14

	.type	nova_kernel_0_name,@object      # @nova_kernel_0_name
nova_kernel_0_name:
	.asciz	"nova_kernel_0"
	.size	nova_kernel_0_name, 14

	.type	nova_kernels_ptx,@object        # @nova_kernels_ptx
	.p2align	4, 0x0
nova_kernels_ptx:
	.asciz	"//\n// Generated by LLVM NVPTX Back-End\n//\n\n.version 7.0\n.target sm_80\n.address_size 64\n\n\t// .globl\tnova_kernel_0\n\n.visible .entry nova_kernel_0(\n\t.param .u64 nova_kernel_0_param_0,\n\t.param .u64 nova_kernel_0_param_1,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_2,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_3,\n\t.param .u64 nova_kernel_0_param_4,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_5,\n\t.param .u64 nova_kernel_0_param_6,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_7,\n\t.param .u64 nova_kernel_0_param_8,\n\t.param .f64 nova_kernel_0_param_9,\n\t.param .f64 nova_kernel_0_param_10,\n\t.param .f64 nova_kernel_0_param_11\n)\n{\n\t.reg .pred \t%p<20>;\n\t.reg .b32 \t%r<52>;\n\t.reg .f32 \t%f<13>;\n\t.reg .b64 \t%rd<56>;\n\t.reg .f64 \t%fd<180>;\n\n\tld.param.f64 \t%fd31, [nova_kernel_0_param_11];\n\tld.param.f64 \t%fd30, [nova_kernel_0_param_10];\n\tld.param.f64 \t%fd29, [nova_kernel_0_param_9];\n\tld.param.u64 \t%rd26, [nova_kernel_0_param_8];\n\tld.param.u64 \t%rd25, [nova_kernel_0_param_6];\n\tld.param.u64 \t%rd24, [nova_kernel_0_param_4];\n\tld.param.u64 \t%rd22, [nova_kernel_0_param_0];\n\tld.param.u64 \t%rd27, [nova_kernel_0_param_7];\n\tcvta.to.global.u64 \t%rd1, %rd27;\n\tld.param.u64 \t%rd28, [nova_kernel_0_param_5];\n\tcvta.to.global.u64 \t%rd2, %rd28;\n\tld.param.u64 \t%rd29, [nova_kernel_0_param_2];\n\tld.param.u64 \t%rd30, [nova_kernel_0_param_3];\n\tcvta.to.global.u64 \t%rd3, %rd30;\n\tcvta.to.global.u64 \t%rd4, %rd29;\n\tmov.u32 \t%r11, %ctaid.x;\n\tmov.u32 \t%r12, %ntid.x;\n\tmov.u32 \t%r13, %tid.x;\n\tcvt.u64.u32 \t%rd31, %r13;\n\tmov.u32 \t%r14, %nctaid.x;\n\tmul.wide.u32 \t%rd32, %r11, %r12;\n\tadd.s64 \t%rd54, %rd32, %rd31;\n\tmul.wide.u32 \t%rd6, %r14, %r12;\n\tand.b64  \t%rd33, %rd25, %rd24;\n\tand.b64  \t%rd34, %rd33, %rd26;\n\tsetp.eq.s64 \t%p1, %rd34, 0;\n\t@%p1 bra \t$L__BB0_8;\n\tsetp.ge.s64 \t%p2, %rd54, %rd22;\n\t@%p2 bra \t$L__BB0_22;\n\tshl.b64 \t%rd51, %rd54, 3;\n\tshl.b64 \t%rd8, %rd6, 3;\n\tbra.uni \t$L__BB0_3;\n$L__BB0_12:\n\tfma.rn.f64 \t%fd86, %fd175, 0dBEF0BC46E2F5E964, 0d3F14359F420AFC3D;\n\tfma.rn.f64 \t%fd87, %fd86, %fd175, 0dBF2DF9F0728C5D84;\n\tfma.rn.f64 \t%fd88, %fd87, %fd175, 0d3F4337D1CEC4F033;\n\tfma.rn.f64 \t%fd89, %fd88, %fd175, 0dBF57D6E9674335B3;\n\tfma.rn.f64 \t%fd90, %fd89, %fd175, 0d3F6D6D000D7AAD3D;\n\tfma.rn.f64 \t%fd91, %fd90, %fd175, 0dBF8226E1F3CF1EF5;\n\tfma.rn.f64 \t%fd92, %fd91, %fd175, 0d3F9664F47EC0C8CF;\n\tfma.rn.f64 \t%fd93, %fd92, %fd175, 0dBFABA1BA1B80AB40;\n\tfma.rn.f64 \t%fd94, %fd93, %fd175, 0d3FC111111110FA4A;\n\tfma.rn.f64 \t%fd95, %fd94, %fd175, 0dBFD5555555555550;\n\tfma.rn.f64 \t%fd96, %fd95, %fd175, 0d0000000000000000;\n\tfma.rn.f64 \t%fd176, %fd96, %fd1, %fd1;\n$L__BB0_13:\n\tmul.rn.f64 \t%fd97, %fd7, %fd176;\n\tadd.rn.f64 \t%fd98, %fd30, %fd175;\n\tdiv.rn.f64 \t%fd99, %fd97, %fd98;\n\tmax.f64 \t%fd100, %fd99, 0d0000000000000000;\n\tadd.rn.f64 \t%fd101, %fd31, %fd100;\n\tadd.s64 \t%rd38, %rd4, %rd51;\n\tst.global.f64 \t[%rd38], %fd101;\n\tadd.s64 \t%rd54, %rd54, %rd6;\n\tadd.s64 \t%rd51, %rd51, %rd8;\n\tsetp.lt.s64 \t%p8, %rd54, %rd22;\n\t@%p8 bra \t$L__BB0_3;\n\tbra.uni \t$L__BB0_22;\n$L__BB0_3:\n\tadd.s64 \t%rd35, %rd3, %rd51;\n\tld.global.f64 \t%fd32, [%rd35];\n\tmul.rn.f64 \t%fd33, %fd29, %fd32;\n\tadd.s64 \t%rd36, %rd2, %rd51;\n\tld.global.f64 \t%fd34, [%rd36];\n\tadd.rn.f64 \t%fd35, %fd33, %fd34;\n\tadd.s64 \t%rd37, %rd1, %rd51;\n\tld.global.f64 \t%fd1, [%rd37];\n\tsub.rn.f64 \t%fd2, %fd35, %fd1;\n\tneg.f64 \t%fd36, %fd2;\n\tfma.rn.f64 \t%fd37, %fd2, 0dBFF71547652B82FE, 0d4338000000000000;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r1, %temp}, %fd37;\n\t}\n\tmov.f64 \t%fd38, 0dC338000000000000;\n\tadd.rn.f64 \t%fd39, %fd37, %fd38;\n\tfma.rn.f64 \t%fd40, %fd39, 0dBFE62E42FEFA39EF, %fd36;\n\tfma.rn.f64 \t%fd41, %fd39, 0dBC7ABC9E3B39803F, %fd40;\n\tfma.rn.f64 \t%fd42, %fd41, 0d3E5ADE1569CE2BDF, 0d3E928AF3FCA213EA;\n\tfma.rn.f64 \t%fd43, %fd42, %fd41, 0d3EC71DEE62401315;\n\tfma.rn.f64 \t%fd44, %fd43, %fd41, 0d3EFA01997C89EB71;\n\tfma.rn.f64 \t%fd45, %fd44, %fd41, 0d3F2A01A014761F65;\n\tfma.rn.f64 \t%fd46, %fd45, %fd41, 0d3F56C16C1852B7AF;\n\tfma.rn.f64 \t%fd47, %fd46, %fd41, 0d3F81111111122322;\n\tfma.rn.f64 \t%fd48, %fd47, %fd41, 0d3FA55555555502A1;\n\tfma.rn.f64 \t%fd49, %fd48, %fd41, 0d3FC5555555555511;\n\tfma.rn.f64 \t%fd50, %fd49, %fd41, 0d3FE000000000000B;\n\tfma.rn.f64 \t%fd51, %fd50, %fd41, 0d3FF0000000000000;\n\tfma.rn.f64 \t%fd52, %fd51, %fd41, 0d3FF0000000000000;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r2, %temp}, %fd52;\n\t}\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r3}, %fd52;\n\t}\n\tshl.b32 \t%r15, %r1, 20;\n\tadd.s32 \t%r16, %r3, %r15;\n\tmov.b64 \t%fd174, {%r2, %r16};\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r17}, %fd36;\n\t}\n\tmov.b32 \t%f3, %r17;\n\tabs.f32 \t%f1, %f3;\n\tsetp.lt.f32 \t%p3, %f1, 0f4086232B;\n\t@%p3 bra \t$L__BB0_6;\n\tsetp.gt.f64 \t%p4, %fd2, 0d0000000000000000;\n\tmov.f64 \t%fd53, 0d7FF0000000000000;\n\tsub.rn.f64 \t%fd54, %fd53, %fd2;\n\tselp.f64 \t%fd174, 0d0000000000000000, %fd54, %p4;\n\tsetp.geu.f32 \t%p5, %f1, 0f40874800;\n\t@%p5 bra \t$L__BB0_6;\n\tshr.u32 \t%r18, %r1, 31;\n\tadd.s32 \t%r19, %r1, %r18;\n\tshr.s32 \t%r20, %r19, 1;\n\tshl.b32 \t%r21, %r20, 20;\n\tadd.s32 \t%r22, %r3, %r21;\n\tmov.b64 \t%fd55, {%r2, %r22};\n\tsub.s32 \t%r23, %r1, %r20;\n\tshl.b32 \t%r24, %r23, 20;\n\tadd.s32 \t%r25, %r24, 1072693248;\n\tmov.b32 \t%r26, 0;\n\tmov.b64 \t%fd56, {%r26, %r25};\n\tmul.rn.f64 \t%fd174, %fd56, %fd55;\n$L__BB0_6:\n\tadd.rn.f64 \t%fd57, %fd174, 0d3FF0000000000000;\n\trcp.rn.f64 \t%fd7, %fd57;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r4}, %fd1;\n\t}\n\tand.b32  \t%r5, %r4, 2147483647;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r27, %temp}, %fd1;\n\t}\n\tmov.b64 \t%fd8, {%r27, %r5};\n\tmul.rn.f64 \t%fd175, %fd1, %fd1;\n\tsetp.ltu.f64 \t%p6, %fd8, 0d3FE4F92224DD2F1A;\n\t@%p6 bra \t$L__BB0_12;\n\tadd.rn.f64 \t%fd58, %fd8, %fd8;\n\tcvt.rn.f32.f64 \t%f4, %fd58;\n\tmul.rn.f32 \t%f5, %f4, 0f3FB8AA3B;\n\tcvt.rni.f32.f32 \t%f6, %f5;\n\tcvt.f64.f32 \t%fd59, %f6;\n\tfma.rn.f64 \t%fd60, %fd59, 0dBFE62E42FEFA39EF, %fd58;\n\tfma.rn.f64 \t%fd61, %fd60, 0d3E5AE904A4741B81, 0d3E928A27F89B6999;\n\tfma.rn.f64 \t%fd62, %fd61, %fd60, 0d3EC71DE715FF7E07;\n\tfma.rn.f64 \t%fd63, %fd62, %fd60, 0d3EFA019A6B0AC45A;\n\tfma.rn.f64 \t%fd64, %fd63, %fd60, 0d3F2A01A017EED94F;\n\tfma.rn.f64 \t%fd65, %fd64, %fd60, 0d3F56C16C17F2A71B;\n\tfma.rn.f64 \t%fd66, %fd65, %fd60, 0d3F811111111173C4;\n\tfma.rn.f64 \t%fd67, %fd66, %fd60, 0d3FA555555555211A;\n\tfma.rn.f64 \t%fd68, %fd67, %fd60, 0d3FC5555555555540;\n\tfma.rn.f64 \t%fd69, %fd68, %fd60, 0d3FE0000000000005;\n\tmul.rn.f64 \t%fd70, %fd60, %fd69;\n\tfma.rn.f64 \t%fd71, %fd70, %fd60, %fd60;\n\tex2.approx.ftz.f32 \t%f7, %f6;\n\tcvt.f64.f32 \t%fd72, %f7;\n\tmov.f64 \t%fd73, 0d3FF0000000000000;\n\tsub.rn.f64 \t%fd74, %fd73, %fd72;\n\tneg.f64 \t%fd75, %fd71;\n\tfma.rn.f64 \t%fd76, %fd75, %fd72, %fd74;\n\tmov.f64 \t%fd77, 0d4000000000000000;\n\tsub.rn.f64 \t%fd78, %fd77, %fd76;\n\trcp.approx.ftz.f64 \t%fd79, %fd78;\n\tneg.f64 \t%fd80, %fd78;\n\tfma.rn.f64 \t%fd81, %fd80, %fd79, 0d3FF0000000000000;\n\tfma.rn.f64 \t%fd82, %fd81, %fd81, %fd81;\n\tfma.rn.f64 \t%fd83, %fd82, %fd79, %fd79;\n\tfma.rn.f64 \t%fd84, %fd83, 0dC000000000000000, 0d3FF0000000000000;\n\tsetp.gt.u32 \t%p7, %r5, 1077088193;\n\tselp.f64 \t%fd85, 0d3FF0000000000000, %fd84, %p7;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r28, %temp}, %fd85;\n\t}\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r29}, %fd85;\n\t}\n\tand.b32  \t%r30, %r4, -2147483648;\n\tor.b32  \t%r31, %r29, %r30;\n\tmov.b64 \t%fd176, {%r28, %r31};\n\tbra.uni \t$L__BB0_13;\n$L__BB0_8:\n\tsetp.ge.s64 \t%p9, %rd54, %rd22;\n\t@%p9 bra \t$L__BB0_22;\n\tld.param.u64 \t%rd23, [nova_kernel_0_param_1];\n\tshl.b64 \t%rd39, %rd54, 3;\n\tadd.s64 \t%rd53, %rd4, %rd39;\n\tshl.b64 \t%rd10, %rd6, 3;\n\tcvt.u32.u64 \t%r32, %rd23;\n\tsetp.eq.s64 \t%p11, %rd26, 0;\n\tsetp.eq.s64 \t%p12, %rd25, 0;\n\tsetp.eq.s64 \t%p13, %rd24, 0;\n\tbra.uni \t$L__BB0_10;\n$L__BB0_20:\n\tfma.rn.f64 \t%fd156, %fd178, 0dBEF0BC46E2F5E964, 0d3F14359F420AFC3D;\n\tfma.rn.f64 \t%fd157, %fd156, %fd178, 0dBF2DF9F0728C5D84;\n\tfma.rn.f64 \t%fd158, %fd157, %fd178, 0d3F4337D1CEC4F033;\n\tfma.rn.f64 \t%fd159, %fd158, %fd178, 0dBF57D6E9674335B3;\n\tfma.rn.f64 \t%fd160, %fd159, %fd178, 0d3F6D6D000D7AAD3D;\n\tfma.rn.f64 \t%fd161, %fd160, %fd178, 0dBF8226E1F3CF1EF5;\n\tfma.rn.f64 \t%fd162, %fd161, %fd178, 0d3F9664F47EC0C8CF;\n\tfma.rn.f64 \t%fd163, %fd162, %fd178, 0dBFABA1BA1B80AB40;\n\tfma.rn.f64 \t%fd164, %fd163, %fd178, 0d3FC111111110FA4A;\n\tfma.rn.f64 \t%fd165, %fd164, %fd178, 0dBFD5555555555550;\n\tfma.rn.f64 \t%fd166, %fd165, %fd178, 0d0000000000000000;\n\tfma.rn.f64 \t%fd179, %fd166, %fd15, %fd15;\n$L__BB0_21:\n\tmul.rn.f64 \t%fd167, %fd21, %fd179;\n\tadd.rn.f64 \t%fd168, %fd30, %fd178;\n\tdiv.rn.f64 \t%fd169, %fd167, %fd168;\n\tmax.f64 \t%fd170, %fd169, 0d0000000000000000;\n\tadd.rn.f64 \t%fd171, %fd31, %fd170;\n\tst.global.f64 \t[%rd53], %fd171;\n\tadd.s64 \t%rd54, %rd54, %rd6;\n\tadd.s64 \t%rd53, %rd53, %rd10;\n\tsetp.lt.s64 \t%p19, %rd54, %rd22;\n\t@%p19 bra \t$L__BB0_10;\n\tbra.uni \t$L__BB0_22;\n$L__BB0_10:\n\tor.b64  \t%rd40, %rd54, %rd23;\n\tand.b64  \t%rd41, %rd40, -4294967296;\n\tsetp.ne.s64 \t%p10, %rd41, 0;\n\t@%p10 bra \t$L__BB0_14;\n\tbra.uni \t$L__BB0_11;\n$L__BB0_14:\n\trem.u64 \t%rd55, %rd54, %rd23;\n\tbra.uni \t$L__BB0_15;\n$L__BB0_11:\n\tcvt.u32.u64 \t%r33, %rd54;\n\trem.u32 \t%r34, %r33, %r32;\n\tcvt.u64.u32 \t%rd55, %r34;\n$L__BB0_15:\n\tselp.b64 \t%rd42, %rd55, %rd54, %p13;\n\tshl.b64 \t%rd43, %rd42, 3;\n\tadd.s64 \t%rd44, %rd3, %rd43;\n\tld.global.f64 \t%fd102, [%rd44];\n\tmul.rn.f64 \t%fd103, %fd29, %fd102;\n\tselp.b64 \t%rd45, %rd55, %rd54, %p12;\n\tshl.b64 \t%rd46, %rd45, 3;\n\tadd.s64 \t%rd47, %rd2, %rd46;\n\tld.global.f64 \t%fd104, [%rd47];\n\tadd.rn.f64 \t%fd105, %fd103, %fd104;\n\tselp.b64 \t%rd48, %rd55, %rd54, %p11;\n\tshl.b64 \t%rd49, %rd48, 3;\n\tadd.s64 \t%rd50, %rd1, %rd49;\n\tld.global.f64 \t%fd15, [%rd50];\n\tsub.rn.f64 \t%fd16, %fd105, %fd15;\n\tneg.f64 \t%fd106, %fd16;\n\tfma.rn.f64 \t%fd107, %fd16, 0dBFF71547652B82FE, 0d4338000000000000;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r6, %temp}, %fd107;\n\t}\n\tmov.f64 \t%fd108, 0dC338000000000000;\n\tadd.rn.f64 \t%fd109, %fd107, %fd108;\n\tfma.rn.f64 \t%fd110, %fd109, 0dBFE62E42FEFA39EF, %fd106;\n\tfma.rn.f64 \t%fd111, %fd109, 0dBC7ABC9E3B39803F, %fd110;\n\tfma.rn.f64 \t%fd112, %fd111, 0d3E5ADE1569CE2BDF, 0d3E928AF3FCA213EA;\n\tfma.rn.f64 \t%fd113, %fd112, %fd111, 0d3EC71DEE62401315;\n\tfma.rn.f64 \t%fd114, %fd113, %fd111, 0d3EFA01997C89EB71;\n\tfma.rn.f64 \t%fd115, %fd114, %fd111, 0d3F2A01A014761F65;\n\tfma.rn.f64 \t%fd116, %fd115, %fd111, 0d3F56C16C1852B7AF;\n\tfma.rn.f64 \t%fd117, %fd116, %fd111, 0d3F81111111122322;\n\tfma.rn.f64 \t%fd118, %fd117, %fd111, 0d3FA55555555502A1;\n\tfma.rn.f64 \t%fd119, %fd118, %fd111, 0d3FC5555555555511;\n\tfma.rn.f64 \t%fd120, %fd119, %fd111, 0d3FE000000000000B;\n\tfma.rn.f64 \t%fd121, %fd120, %fd111, 0d3FF0000000000000;\n\tfma.rn.f64 \t%fd122, %fd121, %fd111, 0d3FF0000000000000;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r7, %temp}, %fd122;\n\t}\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r8}, %fd122;\n\t}\n\tshl.b32 \t%r35, %r6, 20;\n\tadd.s32 \t%r36, %r8, %r35;\n\tmov.b64 \t%fd177, {%r7, %r36};\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r37}, %fd106;\n\t}\n\tmov.b32 \t%f8, %r37;\n\tabs.f32 \t%f2, %f8;\n\tsetp.lt.f32 \t%p14, %f2, 0f4086232B;\n\t@%p14 bra \t$L__BB0_18;\n\tsetp.gt.f64 \t%p15, %fd16, 0d0000000000000000;\n\tmov.f64 \t%fd123, 0d7FF0000000000000;\n\tsub.rn.f64 \t%fd124, %fd123, %fd16;\n\tselp.f64 \t%fd177, 0d0000000000000000, %fd124, %p15;\n\tsetp.geu.f32 \t%p16, %f2, 0f40874800;\n\t@%p16 bra \t$L__BB0_18;\n\tshr.u32 \t%r38, %r6, 31;\n\tadd.s32 \t%r39, %r6, %r38;\n\tshr.s32 \t%r40, %r39, 1;\n\tshl.b32 \t%r41, %r40, 20;\n\tadd.s32 \t%r42, %r8, %r41;\n\tmov.b64 \t%fd125, {%r7, %r42};\n\tsub.s32 \t%r43, %r6, %r40;\n\tshl.b32 \t%r44, %r43, 20;\n\tadd.s32 \t%r45, %r44, 1072693248;\n\tmov.b32 \t%r46, 0;\n\tmov.b64 \t%fd126, {%r46, %r45};\n\tmul.rn.f64 \t%fd177, %fd126, %fd125;\n$L__BB0_18:\n\tadd.rn.f64 \t%fd127, %fd177, 0d3FF0000000000000;\n\trcp.rn.f64 \t%fd21, %fd127;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r9}, %fd15;\n\t}\n\tand.b32  \t%r10, %r9, 2147483647;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r47, %temp}, %fd15;\n\t}\n\tmov.b64 \t%fd22, {%r47, %r10};\n\tmul.rn.f64 \t%fd178, %fd15, %fd15;\n\tsetp.ltu.f64 \t%p17, %fd22, 0d3FE4F92224DD2F1A;\n\t@%p17 bra \t$L__BB0_20;\n\tadd.rn.f64 \t%fd128, %fd22, %fd22;\n\tcvt.rn.f32.f64 \t%f9, %fd128;\n\tmul.rn.f32 \t%f10, %f9, 0f3FB8AA3B;\n\tcvt.rni.f32.f32 \t%f11, %f10;\n\tcvt.f64.f32 \t%fd129, %f11;\n\tfma.rn.f64 \t%fd130, %fd129, 0dBFE62E42FEFA39EF, %fd128;\n\tfma.rn.f64 \t%fd131, %fd130, 0d3E5AE904A4741B81, 0d3E928A27F89B6999;\n\tfma.rn.f64 \t%fd132, %fd131, %fd130, 0d3EC71DE715FF7E07;\n\tfma.rn.f64 \t%fd133, %fd132, %fd130, 0d3EFA019A6B0AC45A;\n\tfma.rn.f64 \t%fd134, %fd133, %fd130, 0d3F2A01A017EED94F;\n\tfma.rn.f64 \t%fd135, %fd134, %fd130, 0d3F56C16C17F2A71B;\n\tfma.rn.f64 \t%fd136, %fd135, %fd130, 0d3F811111111173C4;\n\tfma.rn.f64 \t%fd137, %fd136, %fd130, 0d3FA555555555211A;\n\tfma.rn.f64 \t%fd138, %fd137, %fd130, 0d3FC5555555555540;\n\tfma.rn.f64 \t%fd139, %fd138, %fd130, 0d3FE0000000000005;\n\tmul.rn.f64 \t%fd140, %fd130, %fd139;\n\tfma.rn.f64 \t%fd141, %fd140, %fd130, %fd130;\n\tex2.approx.ftz.f32 \t%f12, %f11;\n\tcvt.f64.f32 \t%fd142, %f12;\n\tmov.f64 \t%fd143, 0d3FF0000000000000;\n\tsub.rn.f64 \t%fd144, %fd143, %fd142;\n\tneg.f64 \t%fd145, %fd141;\n\tfma.rn.f64 \t%fd146, %fd145, %fd142, %fd144;\n\tmov.f64 \t%fd147, 0d4000000000000000;\n\tsub.rn.f64 \t%fd148, %fd147, %fd146;\n\trcp.approx.ftz.f64 \t%fd149, %fd148;\n\tneg.f64 \t%fd150, %fd148;\n\tfma.rn.f64 \t%fd151, %fd150, %fd149, 0d3FF0000000000000;\n\tfma.rn.f64 \t%fd152, %fd151, %fd151, %fd151;\n\tfma.rn.f64 \t%fd153, %fd152, %fd149, %fd149;\n\tfma.rn.f64 \t%fd154, %fd153, 0dC000000000000000, 0d3FF0000000000000;\n\tsetp.gt.u32 \t%p18, %r10, 1077088193;\n\tselp.f64 \t%fd155, 0d3FF0000000000000, %fd154, %p18;\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%r48, %temp}, %fd155;\n\t}\n\t{\n\t.reg .b32 %temp; \n\tmov.b64 \t{%temp, %r49}, %fd155;\n\t}\n\tand.b32  \t%r50, %r9, -2147483648;\n\tor.b32  \t%r51, %r49, %r50;\n\tmov.b64 \t%fd179, {%r48, %r51};\n\tbra.uni \t$L__BB0_21;\n$L__BB0_22:\n\tret;\n\n}\n\t// .globl\tnova_kernel_1\n.visible .entry nova_kernel_1(\n\t.param .u64 nova_kernel_1_param_0,\n\t.param .u64 nova_kernel_1_param_1,\n\t.param .u64 .ptr .align 1 nova_kernel_1_param_2,\n\t.param .u64 .ptr .align 1 nova_kernel_1_param_3,\n\t.param .u64 nova_kernel_1_param_4,\n\t.param .u64 .ptr .align 1 nova_kernel_1_param_5,\n\t.param .u64 nova_kernel_1_param_6,\n\t.param .u64 .ptr .align 1 nova_kernel_1_param_7,\n\t.param .u64 nova_kernel_1_param_8,\n\t.param .f64 nova_kernel_1_param_9,\n\t.param .f64 nova_kernel_1_param_10\n)\n{\n\t.reg .pred \t%p<10>;\n\t.reg .b32 \t%r<8>;\n\t.reg .b64 \t%rd<56>;\n\t.reg .f64 \t%fd<17>;\n\n\tld.param.f64 \t%fd2, [nova_kernel_1_param_10];\n\tld.param.f64 \t%fd1, [nova_kernel_1_param_9];\n\tld.param.u64 \t%rd26, [nova_kernel_1_param_8];\n\tld.param.u64 \t%rd25, [nova_kernel_1_param_6];\n\tld.param.u64 \t%rd24, [nova_kernel_1_param_4];\n\tld.param.u64 \t%rd22, [nova_kernel_1_param_0];\n\tld.param.u64 \t%rd27, [nova_kernel_1_param_7];\n\tcvta.to.global.u64 \t%rd1, %rd27;\n\tld.param.u64 \t%rd28, [nova_kernel_1_param_5];\n\tcvta.to.global.u64 \t%rd2, %rd28;\n\tld.param.u64 \t%rd29, [nova_kernel_1_param_2];\n\tld.param.u64 \t%rd30, [nova_kernel_1_param_3];\n\tcvta.to.global.u64 \t%rd3, %rd30;\n\tcvta.to.global.u64 \t%rd4, %rd29;\n\tmov.u32 \t%r1, %ctaid.x;\n\tmov.u32 \t%r2, %ntid.x;\n\tmov.u32 \t%r3, %tid.x;\n\tcvt.u64.u32 \t%rd31, %r3;\n\tmov.u32 \t%r4, %nctaid.x;\n\tmul.wide.u32 \t%rd32, %r1, %r2;\n\tadd.s64 \t%rd54, %rd32, %rd31;\n\tmul.wide.u32 \t%rd6, %r4, %r2;\n\tand.b64  \t%rd33, %rd25, %rd24;\n\tand.b64  \t%rd34, %rd33, %rd26;\n\tsetp.eq.s64 \t%p1, %rd34, 0;\n\t@%p1 bra \t$L__BB1_4;\n\tsetp.ge.s64 \t%p2, %rd54, %rd22;\n\t@%p2 bra \t$L__BB1_10;\n\tshl.b64 \t%rd51, %rd54, 3;\n\tshl.b64 \t%rd8, %rd6, 3;\n$L__BB1_3:\n\tadd.s64 \t%rd35, %rd3, %rd51;\n\tld.global.f64 \t%fd3, [%rd35];\n\tmul.rn.f64 \t%fd4, %fd1, %fd3;\n\tadd.s64 \t%rd36, %rd2, %rd51;\n\tld.global.f64 \t%fd5, [%rd36];\n\tadd.s64 \t%rd37, %rd1, %rd51;\n\tld.global.f64 \t%fd6, [%rd37];\n\tsub.rn.f64 \t%fd7, %fd5, %fd6;\n\tmul.rn.f64 \t%fd8, %fd2, %fd7;\n\tadd.rn.f64 \t%fd9, %fd4, %fd8;\n\tadd.s64 \t%rd38, %rd4, %rd51;\n\tst.global.f64 \t[%rd38], %fd9;\n\tadd.s64 \t%rd54, %rd54, %rd6;\n\tadd.s64 \t%rd51, %rd51, %rd8;\n\tsetp.lt.s64 \t%p3, %rd54, %rd22;\n\t@%p3 bra \t$L__BB1_3;\n\tbra.uni \t$L__BB1_10;\n$L__BB1_4:\n\tsetp.ge.s64 \t%p4, %rd54, %rd22;\n\t@%p4 bra \t$L__BB1_10;\n\tld.param.u64 \t%rd23, [nova_kernel_1_param_1];\n\tshl.b64 \t%rd39, %rd54, 3;\n\tadd.s64 \t%rd53, %rd4, %rd39;\n\tshl.b64 \t%rd10, %rd6, 3;\n\tcvt.u32.u64 \t%r5, %rd23;\n\tsetp.eq.s64 \t%p6, %rd26, 0;\n\tsetp.eq.s64 \t%p7, %rd25, 0;\n\tsetp.eq.s64 \t%p8, %rd24, 0;\n\tbra.uni \t$L__BB1_6;\n$L__BB1_8:\n\trem.u64 \t%rd55, %rd54, %rd23;\n$L__BB1_9:\n\tselp.b64 \t%rd42, %rd55, %rd54, %p8;\n\tshl.b64 \t%rd43, %rd42, 3;\n\tadd.s64 \t%rd44, %rd3, %rd43;\n\tld.global.f64 \t%fd10, [%rd44];\n\tmul.rn.f64 \t%fd11, %fd1, %fd10;\n\tselp.b64 \t%rd45, %rd55, %rd54, %p7;\n\tshl.b64 \t%rd46, %rd45, 3;\n\tadd.s64 \t%rd47, %rd2, %rd46;\n\tld.global.f64 \t%fd12, [%rd47];\n\tselp.b64 \t%rd48, %rd55, %rd54, %p6;\n\tshl.b64 \t%rd49, %rd48, 3;\n\tadd.s64 \t%rd50, %rd1, %rd49;\n\tld.global.f64 \t%fd13, [%rd50];\n\tsub.rn.f64 \t%fd14, %fd12, %fd13;\n\tmul.rn.f64 \t%fd15, %fd2, %fd14;\n\tadd.rn.f64 \t%fd16, %fd11, %fd15;\n\tst.global.f64 \t[%rd53], %fd16;\n\tadd.s64 \t%rd54, %rd54, %rd6;\n\tadd.s64 \t%rd53, %rd53, %rd10;\n\tsetp.lt.s64 \t%p9, %rd54, %rd22;\n\t@%p9 bra \t$L__BB1_6;\n\tbra.uni \t$L__BB1_10;\n$L__BB1_6:\n\tor.b64  \t%rd40, %rd54, %rd23;\n\tand.b64  \t%rd41, %rd40, -4294967296;\n\tsetp.ne.s64 \t%p5, %rd41, 0;\n\t@%p5 bra \t$L__BB1_8;\n\tcvt.u32.u64 \t%r6, %rd54;\n\trem.u32 \t%r7, %r6, %r5;\n\tcvt.u64.u32 \t%rd55, %r7;\n\tbra.uni \t$L__BB1_9;\n$L__BB1_10:\n\tret;\n\n}\n\t// .globl\tnova_kernel_2\n.visible .entry nova_kernel_2(\n\t.param .u64 nova_kernel_2_param_0,\n\t.param .u64 nova_kernel_2_param_1,\n\t.param .u64 .ptr .align 1 nova_kernel_2_param_2,\n\t.param .u64 .ptr .align 1 nova_kernel_2_param_3,\n\t.param .u64 nova_kernel_2_param_4,\n\t.param .u64 .ptr .align 1 nova_kernel_2_param_5,\n\t.param .u64 nova_kernel_2_param_6,\n\t.param .u64 .ptr .align 1 nova_kernel_2_param_7,\n\t.param .u64 nova_kernel_2_param_8,\n\t.param .f64 nova_kernel_2_param_9\n)\n{\n\t.reg .pred \t%p<3>;\n\t.reg .b32 \t%r<5>;\n\t.reg .b64 \t%rd<25>;\n\t.reg .f64 \t%fd<12>;\n\n\tld.param.u64 \t%rd12, [nova_kernel_2_param_0];\n\tld.param.u64 \t%rd13, [nova_kernel_2_param_7];\n\tcvta.to.global.u64 \t%rd1, %rd13;\n\tld.param.u64 \t%rd14, [nova_kernel_2_param_5];\n\tcvta.to.global.u64 \t%rd2, %rd14;\n\tld.param.u64 \t%rd15, [nova_kernel_2_param_2];\n\tld.param.u64 \t%rd16, [nova_kernel_2_param_3];\n\tcvta.to.global.u64 \t%rd17, %rd16;\n\tcvta.to.global.u64 \t%rd3, %rd15;\n\tmov.u32 \t%r1, %ctaid.x;\n\tmov.u32 \t%r2, %ntid.x;\n\tmov.u32 \t%r3, %tid.x;\n\tcvt.u64.u32 \t%rd18, %r3;\n\tmul.wide.u32 \t%rd19, %r1, %r2;\n\tadd.s64 \t%rd23, %rd19, %rd18;\n\tsetp.ge.s64 \t%p1, %rd23, %rd12;\n\t@%p1 bra \t$L__BB2_3;\n\tld.param.f64 \t%fd2, [nova_kernel_2_param_9];\n\tmov.u32 \t%r4, %nctaid.x;\n\tmul.wide.u32 \t%rd5, %r4, %r2;\n\tld.global.f64 \t%fd3, [%rd17];\n\tmul.rn.f64 \t%fd1, %fd2, %fd3;\n\tshl.b64 \t%rd24, %rd23, 3;\n\tshl.b64 \t%rd7, %rd5, 3;\n$L__BB2_2:\n\tadd.s64 \t%rd20, %rd2, %rd24;\n\tld.global.f64 \t%fd4, [%rd20];\n\tadd.s64 \t%rd21, %rd1, %rd24;\n\tld.global.f64 \t%fd5, [%rd21];\n\tsub.rn.f64 \t%fd6, %fd4, %fd5;\n\tmul.rn.f64 \t%fd7, %fd1, %fd6;\n\tmul.rn.f64 \t%fd8, %fd4, %fd7;\n\tmov.f64 \t%fd9, 0d3FF0000000000000;\n\tsub.rn.f64 \t%fd10, %fd9, %fd4;\n\tmul.rn.f64 \t%fd11, %fd10, %fd8;\n\tadd.s64 \t%rd22, %rd3, %rd24;\n\tst.global.f64 \t[%rd22], %fd11;\n\tadd.s64 \t%rd24, %rd24, %rd7;\n\tadd.s64 \t%rd23, %rd23, %rd5;\n\tsetp.lt.s64 \t%p2, %rd23, %rd12;\n\t@%p2 bra \t$L__BB2_2;\n$L__BB2_3:\n\tret;\n\n}\n"
	.size	nova_kernels_ptx, 18647

	.type	nova_source_file_name,@object   # @nova_source_file_name
	.p2align	4, 0x0
nova_source_file_name:
	.asciz	"../../../test/Run/fuse.nova"
	.size	nova_source_file_name, 28

	.section	".note.GNU-stack","",@progbits
