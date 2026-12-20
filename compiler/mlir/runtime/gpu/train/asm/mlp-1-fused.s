	.file	"mlp.nova"
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function fill
.LCPI0_0:
	.quad	0x3fd7cd35a0000000              # double 0.37189999222755432
.LCPI0_1:
	.quad	0xbff0000000000000              # double -1
.LCPI0_2:
	.quad	0x3ff0000000000000              # double 1
.LCPI0_3:
	.quad	0xbfe0000000000000              # double -0.5
	.text
	.globl	fill
	.p2align	4
	.type	fill,@function
fill:                                   # @fill
	.cfi_startproc
# %bb.0:
	testl	%esi, %esi
	jle	.LBB0_8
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
	movsd	.LCPI0_0(%rip), %xmm2           # xmm2 = [3.7189999222755432E-1,0.0E+0]
	movsd	.LCPI0_1(%rip), %xmm3           # xmm3 = [-1.0E+0,0.0E+0]
	movsd	.LCPI0_2(%rip), %xmm4           # xmm4 = [1.0E+0,0.0E+0]
	movsd	.LCPI0_3(%rip), %xmm5           # xmm5 = [-5.0E-1,0.0E+0]
	xorps	%xmm6, %xmm6
	movsd	%xmm1, 24(%rsp)                 # 8-byte Spill
	jmp	.LBB0_4
	.p2align	4
.LBB0_2:                                #   in Loop: Header=BB0_4 Depth=1
	movaps	%xmm0, %xmm7
.LBB0_3:                                # %._crit_edge
                                        #   in Loop: Header=BB0_4 Depth=1
	incq	%r15
	movaps	%xmm7, %xmm0
	cmpq	%r13, %r15
	je	.LBB0_7
.LBB0_4:                                # %.preheader
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_6 Depth 2
	testl	%ebx, %ebx
	jle	.LBB0_2
# %bb.5:                                # %.lr.ph.preheader
                                        #   in Loop: Header=BB0_4 Depth=1
	xorl	%r12d, %r12d
	.p2align	4
.LBB0_6:                                # %.lr.ph
                                        #   Parent Loop BB0_4 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm2, %xmm0
	movapd	%xmm0, %xmm2
	addsd	%xmm3, %xmm2
	cmpltsd	%xmm0, %xmm4
	andpd	%xmm4, %xmm2
	andnpd	%xmm0, %xmm4
	orpd	%xmm2, %xmm4
	movapd	%xmm4, 32(%rsp)                 # 16-byte Spill
	movapd	%xmm4, %xmm0
	addsd	%xmm5, %xmm0
	mulsd	%xmm1, %xmm0
	movups	%xmm6, (%rsp)
	movq	$0, 16(%rsp)
	movl	$11, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r15, %rcx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movaps	32(%rsp), %xmm7                 # 16-byte Reload
	xorps	%xmm6, %xmm6
	movsd	.LCPI0_3(%rip), %xmm5           # xmm5 = [-5.0E-1,0.0E+0]
	movsd	.LCPI0_2(%rip), %xmm4           # xmm4 = [1.0E+0,0.0E+0]
	movsd	.LCPI0_1(%rip), %xmm3           # xmm3 = [-1.0E+0,0.0E+0]
	movsd	.LCPI0_0(%rip), %xmm2           # xmm2 = [3.7189999222755432E-1,0.0E+0]
	movsd	24(%rsp), %xmm1                 # 8-byte Reload
                                        # xmm1 = mem[0],zero
	incq	%r12
	movaps	%xmm7, %xmm0
	cmpq	%r12, %rbp
	jne	.LBB0_6
	jmp	.LBB0_3
.LBB0_7:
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
.LBB0_8:
	retq
.Lfunc_end0:
	.size	fill, .Lfunc_end0-fill
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0                          # -- Begin function main
.LCPI1_0:
	.quad	0x3fd7cd35a0000000              # double 0.37189999222755432
.LCPI1_1:
	.quad	0xbff0000000000000              # double -1
.LCPI1_2:
	.quad	0x3ff0000000000000              # double 1
.LCPI1_3:
	.quad	0xbfe0000000000000              # double -0.5
.LCPI1_4:
	.quad	0x3fa99999a0000000              # double 0.05000000074505806
.LCPI1_5:
	.quad	0x4000000000000000              # double 2
.LCPI1_6:
	.quad	0x3f1a36e2e0000000              # double 9.9999997473787516E-5
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI1_7:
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
	subq	$88, %rsp
	.cfi_def_cfa_offset 144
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
	xorl	%r13d, %r13d
	movl	$2048, %edx                     # imm = 0x800
	movl	$1024, %ecx                     # imm = 0x400
	movl	$15, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r15
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movl	$2048, %edx                     # imm = 0x800
	movl	$64, %ecx
	movl	$16, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r12
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movl	$1024, %edx                     # imm = 0x400
	movl	$1536, %ecx                     # imm = 0x600
	movl	$17, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %r14
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movl	$1536, %edx                     # imm = 0x600
	movl	$64, %ecx
	movl	$18, %edi
	movl	$2, %esi
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_zeros@PLT
	movq	%rax, %rbx
	xorpd	%xmm5, %xmm5
	movsd	.LCPI1_0(%rip), %xmm0           # xmm0 = [3.7189999222755432E-1,0.0E+0]
	movsd	.LCPI1_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI1_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI1_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	.p2align	4
.LBB1_1:                                # %.preheader.i
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB1_2 Depth 2
	xorl	%ebp, %ebp
	.p2align	4
.LBB1_2:                                # %.lr.ph.i
                                        #   Parent Loop BB1_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm0, %xmm5
	movapd	%xmm5, %xmm1
	addsd	%xmm2, %xmm1
	movapd	%xmm3, %xmm0
	cmpltsd	%xmm5, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm5, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	addsd	%xmm4, %xmm0
	xorpd	%xmm1, %xmm1
	movupd	%xmm1, (%rsp)
	movq	$0, 16(%rsp)
	movl	$11, %edi
	movq	%r15, %rsi
	movl	$2, %edx
	movq	%r13, %rcx
	movq	%rbp, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	movapd	32(%rsp), %xmm5                 # 16-byte Reload
	movsd	.LCPI1_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	movsd	.LCPI1_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI1_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI1_0(%rip), %xmm0           # xmm0 = [3.7189999222755432E-1,0.0E+0]
	incq	%rbp
	cmpq	$1024, %rbp                     # imm = 0x400
	jne	.LBB1_2
# %bb.3:                                # %._crit_edge.i
                                        #   in Loop: Header=BB1_1 Depth=1
	incq	%r13
	cmpq	$2048, %r13                     # imm = 0x800
	jne	.LBB1_1
# %bb.4:                                # %.preheader.i1.preheader
	xorl	%r13d, %r13d
	xorps	%xmm6, %xmm6
	.p2align	4
.LBB1_5:                                # %.preheader.i1
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB1_6 Depth 2
	xorl	%ebp, %ebp
	.p2align	4
.LBB1_6:                                # %.lr.ph.i3
                                        #   Parent Loop BB1_5 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm0, %xmm5
	movapd	%xmm5, %xmm1
	addsd	%xmm2, %xmm1
	movapd	%xmm3, %xmm0
	cmpltsd	%xmm5, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm5, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	addsd	%xmm4, %xmm0
	movups	%xmm6, (%rsp)
	movq	$0, 16(%rsp)
	movl	$11, %edi
	movq	%r12, %rsi
	movl	$2, %edx
	movq	%r13, %rcx
	movq	%rbp, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	xorps	%xmm6, %xmm6
	movapd	32(%rsp), %xmm5                 # 16-byte Reload
	movsd	.LCPI1_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	movsd	.LCPI1_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI1_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI1_0(%rip), %xmm0           # xmm0 = [3.7189999222755432E-1,0.0E+0]
	incq	%rbp
	cmpq	$64, %rbp
	jne	.LBB1_6
# %bb.7:                                # %._crit_edge.i7
                                        #   in Loop: Header=BB1_5 Depth=1
	incq	%r13
	cmpq	$2048, %r13                     # imm = 0x800
	jne	.LBB1_5
# %bb.8:                                # %.preheader.i11.preheader
	xorl	%r13d, %r13d
	movsd	.LCPI1_4(%rip), %xmm6           # xmm6 = [5.000000074505806E-2,0.0E+0]
	xorps	%xmm7, %xmm7
	.p2align	4
.LBB1_9:                                # %.preheader.i11
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB1_10 Depth 2
	xorl	%ebp, %ebp
	.p2align	4
.LBB1_10:                               # %.lr.ph.i13
                                        #   Parent Loop BB1_9 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm0, %xmm5
	movapd	%xmm5, %xmm1
	addsd	%xmm2, %xmm1
	movapd	%xmm3, %xmm0
	cmpltsd	%xmm5, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm5, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	addsd	%xmm4, %xmm0
	mulsd	%xmm6, %xmm0
	movups	%xmm7, (%rsp)
	movq	$0, 16(%rsp)
	movl	$11, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	movq	%r13, %rcx
	movq	%rbp, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	xorps	%xmm7, %xmm7
	movsd	.LCPI1_4(%rip), %xmm6           # xmm6 = [5.000000074505806E-2,0.0E+0]
	movapd	32(%rsp), %xmm5                 # 16-byte Reload
	movsd	.LCPI1_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	movsd	.LCPI1_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI1_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI1_0(%rip), %xmm0           # xmm0 = [3.7189999222755432E-1,0.0E+0]
	incq	%rbp
	cmpq	$1536, %rbp                     # imm = 0x600
	jne	.LBB1_10
# %bb.11:                               # %._crit_edge.i17
                                        #   in Loop: Header=BB1_9 Depth=1
	incq	%r13
	cmpq	$1024, %r13                     # imm = 0x400
	jne	.LBB1_9
# %bb.12:                               # %.preheader.i21.preheader
	xorl	%r13d, %r13d
	.p2align	4
.LBB1_13:                               # %.preheader.i21
                                        # =>This Loop Header: Depth=1
                                        #     Child Loop BB1_14 Depth 2
	xorl	%ebp, %ebp
	.p2align	4
.LBB1_14:                               # %.lr.ph.i23
                                        #   Parent Loop BB1_13 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	addsd	%xmm0, %xmm5
	movapd	%xmm5, %xmm1
	addsd	%xmm2, %xmm1
	movapd	%xmm3, %xmm0
	cmpltsd	%xmm5, %xmm0
	andpd	%xmm0, %xmm1
	andnpd	%xmm5, %xmm0
	orpd	%xmm1, %xmm0
	movapd	%xmm0, 32(%rsp)                 # 16-byte Spill
	addsd	%xmm4, %xmm0
	mulsd	%xmm6, %xmm0
	movups	%xmm7, (%rsp)
	movq	$0, 16(%rsp)
	movl	$11, %edi
	movq	%rbx, %rsi
	movl	$2, %edx
	movq	%r13, %rcx
	movq	%rbp, %r8
	xorl	%r9d, %r9d
	callq	nova_set@PLT
	xorps	%xmm7, %xmm7
	movsd	.LCPI1_4(%rip), %xmm6           # xmm6 = [5.000000074505806E-2,0.0E+0]
	movapd	32(%rsp), %xmm5                 # 16-byte Reload
	movsd	.LCPI1_3(%rip), %xmm4           # xmm4 = [-5.0E-1,0.0E+0]
	movsd	.LCPI1_2(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	movsd	.LCPI1_1(%rip), %xmm2           # xmm2 = [-1.0E+0,0.0E+0]
	movsd	.LCPI1_0(%rip), %xmm0           # xmm0 = [3.7189999222755432E-1,0.0E+0]
	incq	%rbp
	cmpq	$64, %rbp
	jne	.LBB1_14
# %bb.15:                               # %._crit_edge.i27
                                        #   in Loop: Header=BB1_13 Depth=1
	incq	%r13
	cmpq	$1536, %r13                     # imm = 0x600
	jne	.LBB1_13
# %bb.16:                               # %fill.exit30.preheader
	xorl	%r13d, %r13d
	movq	%r15, 48(%rsp)                  # 8-byte Spill
	.p2align	4
.LBB1_17:                               # %fill.exit30
                                        # =>This Inner Loop Header: Depth=1
	movq	%r13, 80(%rsp)                  # 8-byte Spill
	movl	$26, %edi
	movq	%r15, %rsi
	movq	%r14, %rdx
	callq	nova_matmul@PLT
	movq	%rax, 64(%rsp)                  # 8-byte Spill
	movl	$26, %edi
	movq	%rax, %rsi
	callq	nova_relu@PLT
	movq	%rax, 32(%rsp)                  # 8-byte Spill
	movl	$27, %edi
	movq	%rax, %rsi
	movq	%rbx, %rdx
	callq	nova_matmul@PLT
	movq	%rax, %rbp
	movl	$27, %edi
	movq	%rax, %rsi
	callq	nova_sigmoid@PLT
	movq	%rax, %r13
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$28, %edi
	movq	%r13, %rsi
	movq	%r12, %rdx
	callq	nova_mse_loss@PLT
	movq	%rax, 72(%rsp)                  # 8-byte Spill
	movl	$29, %edi
	movq	%rax, %rsi
	callq	nova_ones_like@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_kernel_size@PLT
	xorps	%xmm0, %xmm0
	cvtsi2sd	%rax, %xmm0
	movsd	.LCPI1_5(%rip), %xmm1           # xmm1 = [2.0E+0,0.0E+0]
	divsd	%xmm0, %xmm1
	movsd	%xmm1, 56(%rsp)                 # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r13, %rdi
	callq	nova_kernel_tensor@PLT
	movq	%r12, %rdi
	callq	nova_kernel_tensor@PLT
	movsd	56(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_kernel_number@PLT
	movl	$29, %edi
	movq	%r13, %rsi
	movq	nova_kernel_0@GOTPCREL(%rip), %rdx
	leaq	nova_kernels_ptx(%rip), %rcx
	leaq	nova_kernel_0_name(%rip), %r8
	callq	nova_kernel_run@PLT
	movq	%rax, %rbp
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%rbp, %rsi
	movq	32(%rsp), %r13                  # 8-byte Reload
	movq	%r13, %rdx
	movq	%rbx, %rcx
	callq	nova_matmul_grad_lhs@PLT
	movq	%rax, %r15
	movl	$29, %edi
	movq	%rbp, %rsi
	movq	%r13, %rdx
	movq	%rbx, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r13
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movq	32(%rsp), %rdi                  # 8-byte Reload
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%rbx, %rsi
	movq	%r13, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r15, %rsi
	movq	64(%rsp), %rbp                  # 8-byte Reload
	movq	%rbp, %rdx
	callq	nova_relu_grad@PLT
	movq	%rax, %r13
	movq	%r15, %rdi
	movq	48(%rsp), %r15                  # 8-byte Reload
	callq	nova_release@PLT
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r13, %rsi
	movq	%r15, %rdx
	movq	%r14, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %rbp
	movq	%r13, %rdi
	movq	80(%rsp), %r13                  # 8-byte Reload
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r14, %rsi
	movq	%rbp, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%rbp, %rdi
	callq	nova_release@PLT
	leaq	nova_text_0(%rip), %rdi
	callq	nova_print_text_sp@PLT
	movl	%r13d, %edi
	callq	nova_print_i32_sp@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$30, %edi
	movq	72(%rsp), %rbp                  # 8-byte Reload
	movq	%rbp, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	movq	%r14, %rdi
	movsd	.LCPI1_6(%rip), %xmm0           # xmm0 = [9.9999997473787516E-5,0.0E+0]
	callq	nova_adam_step@PLT
	movq	%rbx, %rdi
	movsd	.LCPI1_6(%rip), %xmm0           # xmm0 = [9.9999997473787516E-5,0.0E+0]
	callq	nova_adam_step@PLT
	incl	%r13d
	cmpl	$50, %r13d
	jne	.LBB1_17
# %bb.18:
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	leaq	nova_text_1(%rip), %rdi
	callq	nova_print_text_sp@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$33, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	callq	nova_print_f64_sp@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1000, %ecx                     # imm = 0x3E8
	movl	$1500, %r8d                     # imm = 0x5DC
	movl	$33, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r14, %rdi
	callq	nova_release@PLT
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$5, %ecx
	movl	$7, %r8d
	movl	$33, %edi
	movq	%rbx, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%rbx, %rdi
	callq	nova_release@PLT
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	xorl	%eax, %eax
	addq	$88, %rsp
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
.Lfunc_end1:
	.size	main, .Lfunc_end1-main
	.cfi_endproc
                                        # -- End function
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0                          # -- Begin function nova_kernel_0
.LCPI2_0:
	.quad	0x3ff0000000000000              # double 1
	.quad	0x3ff0000000000000              # double 1
	.section	.rodata.cst8,"aM",@progbits,8
	.p2align	3, 0x0
.LCPI2_1:
	.quad	0x3ff0000000000000              # double 1
	.text
	.globl	nova_kernel_0
	.p2align	4
	.type	nova_kernel_0,@function
nova_kernel_0:                          # @nova_kernel_0
# %bb.0:
	movq	%rsi, %r9
	subq	%rdi, %r9
	jle	.LBB2_14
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
	jb	.LBB2_2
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
	je	.LBB2_5
.LBB2_2:
	movq	%rdi, %rdx
.LBB2_8:                                # %.lr.ph.preheader5
	movl	%esi, %r9d
	subl	%edx, %r9d
	leaq	1(%rdx), %rdi
	testb	$1, %r9b
	je	.LBB2_10
# %bb.9:                                # %.lr.ph.prol
	movsd	(%rcx,%rdx,8), %xmm1            # xmm1 = mem[0],zero
	movapd	%xmm1, %xmm2
	subsd	(%r8,%rdx,8), %xmm2
	mulsd	%xmm0, %xmm2
	mulsd	%xmm1, %xmm2
	movsd	.LCPI2_1(%rip), %xmm3           # xmm3 = [1.0E+0,0.0E+0]
	subsd	%xmm1, %xmm3
	mulsd	%xmm2, %xmm3
	movsd	%xmm3, (%rax,%rdx,8)
	movq	%rdi, %rdx
.LBB2_10:                               # %.lr.ph.prol.loopexit
	cmpq	%rdi, %rsi
	je	.LBB2_13
# %bb.11:                               # %.lr.ph.preheader6
	movsd	.LCPI2_1(%rip), %xmm1           # xmm1 = [1.0E+0,0.0E+0]
	.p2align	4
.LBB2_12:                               # %.lr.ph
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
	jne	.LBB2_12
	jmp	.LBB2_13
.LBB2_5:                                # %vector.ph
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
	movapd	.LCPI2_0(%rip), %xmm2           # xmm2 = [1.0E+0,1.0E+0]
	.p2align	4
.LBB2_6:                                # %vector.body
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
	jne	.LBB2_6
# %bb.7:                                # %middle.block
	cmpq	%r10, %r9
	jne	.LBB2_8
.LBB2_13:
	popq	%rbx
	popq	%r14
.LBB2_14:                               # %._crit_edge
	retq
.Lfunc_end2:
	.size	nova_kernel_0, .Lfunc_end2-nova_kernel_0
                                        # -- End function
	.type	nova_text_1,@object             # @nova_text_1
	.section	.rodata,"a",@progbits
nova_text_1:
	.asciz	"weights"
	.size	nova_text_1, 8

	.type	nova_text_0,@object             # @nova_text_0
nova_text_0:
	.asciz	"step"
	.size	nova_text_0, 5

	.type	nova_kernel_0_name,@object      # @nova_kernel_0_name
nova_kernel_0_name:
	.asciz	"nova_kernel_0"
	.size	nova_kernel_0_name, 14

	.type	nova_kernels_ptx,@object        # @nova_kernels_ptx
	.p2align	4, 0x0
nova_kernels_ptx:
	.asciz	"//\n// Generated by LLVM NVPTX Back-End\n//\n\n.version 7.0\n.target sm_80\n.address_size 64\n\n\t// .globl\tnova_kernel_0\n\n.visible .entry nova_kernel_0(\n\t.param .u64 nova_kernel_0_param_0,\n\t.param .u64 nova_kernel_0_param_1,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_2,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_3,\n\t.param .u64 nova_kernel_0_param_4,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_5,\n\t.param .u64 nova_kernel_0_param_6,\n\t.param .u64 .ptr .align 1 nova_kernel_0_param_7,\n\t.param .u64 nova_kernel_0_param_8,\n\t.param .f64 nova_kernel_0_param_9\n)\n{\n\t.reg .pred \t%p<3>;\n\t.reg .b32 \t%r<5>;\n\t.reg .b64 \t%rd<25>;\n\t.reg .f64 \t%fd<12>;\n\n\tld.param.u64 \t%rd12, [nova_kernel_0_param_0];\n\tld.param.u64 \t%rd13, [nova_kernel_0_param_7];\n\tcvta.to.global.u64 \t%rd1, %rd13;\n\tld.param.u64 \t%rd14, [nova_kernel_0_param_5];\n\tcvta.to.global.u64 \t%rd2, %rd14;\n\tld.param.u64 \t%rd15, [nova_kernel_0_param_2];\n\tld.param.u64 \t%rd16, [nova_kernel_0_param_3];\n\tcvta.to.global.u64 \t%rd17, %rd16;\n\tcvta.to.global.u64 \t%rd3, %rd15;\n\tmov.u32 \t%r1, %ctaid.x;\n\tmov.u32 \t%r2, %ntid.x;\n\tmov.u32 \t%r3, %tid.x;\n\tcvt.u64.u32 \t%rd18, %r3;\n\tmul.wide.u32 \t%rd19, %r1, %r2;\n\tadd.s64 \t%rd23, %rd19, %rd18;\n\tsetp.ge.s64 \t%p1, %rd23, %rd12;\n\t@%p1 bra \t$L__BB0_3;\n\tld.param.f64 \t%fd2, [nova_kernel_0_param_9];\n\tmov.u32 \t%r4, %nctaid.x;\n\tmul.wide.u32 \t%rd5, %r4, %r2;\n\tld.global.f64 \t%fd3, [%rd17];\n\tmul.rn.f64 \t%fd1, %fd2, %fd3;\n\tshl.b64 \t%rd24, %rd23, 3;\n\tshl.b64 \t%rd7, %rd5, 3;\n$L__BB0_2:\n\tadd.s64 \t%rd20, %rd2, %rd24;\n\tld.global.f64 \t%fd4, [%rd20];\n\tadd.s64 \t%rd21, %rd1, %rd24;\n\tld.global.f64 \t%fd5, [%rd21];\n\tsub.rn.f64 \t%fd6, %fd4, %fd5;\n\tmul.rn.f64 \t%fd7, %fd1, %fd6;\n\tmul.rn.f64 \t%fd8, %fd4, %fd7;\n\tmov.f64 \t%fd9, 0d3FF0000000000000;\n\tsub.rn.f64 \t%fd10, %fd9, %fd4;\n\tmul.rn.f64 \t%fd11, %fd10, %fd8;\n\tadd.s64 \t%rd22, %rd3, %rd24;\n\tst.global.f64 \t[%rd22], %fd11;\n\tadd.s64 \t%rd24, %rd24, %rd7;\n\tadd.s64 \t%rd23, %rd23, %rd5;\n\tsetp.lt.s64 \t%p2, %rd23, %rd12;\n\t@%p2 bra \t$L__BB0_2;\n$L__BB0_3:\n\tret;\n\n}\n"
	.size	nova_kernels_ptx, 1976

	.type	nova_source_file_name,@object   # @nova_source_file_name
nova_source_file_name:
	.asciz	"mlp.nova"
	.size	nova_source_file_name, 9

	.section	".note.GNU-stack","",@progbits
