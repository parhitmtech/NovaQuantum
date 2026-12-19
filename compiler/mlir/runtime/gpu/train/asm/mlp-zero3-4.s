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
	.p2align	3, 0x0                          # -- Begin function nova_rank_main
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
	.quad	0x3fd0000000000000              # double 0.25
.LCPI1_6:
	.quad	0x3f1a36e2e0000000              # double 9.9999997473787516E-5
	.section	.rodata.cst16,"aM",@progbits,16
	.p2align	4, 0x0
.LCPI1_7:
	.zero	16
	.text
	.globl	nova_rank_main
	.p2align	4
	.type	nova_rank_main,@function
nova_rank_main:                         # @nova_rank_main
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
	subq	$120, %rsp
	.cfi_def_cfa_offset 176
	.cfi_offset %rbx, -56
	.cfi_offset %r12, -48
	.cfi_offset %r13, -40
	.cfi_offset %r14, -32
	.cfi_offset %r15, -24
	.cfi_offset %rbp, -16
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
# %bb.16:                               # %fill.exit30
	movq	%r14, %rdi
	callq	nova_shard_weight@PLT
	movq	%rbx, %rdi
	callq	nova_shard_weight@PLT
	xorl	%r13d, %r13d
	movq	%r15, 72(%rsp)                  # 8-byte Spill
	movq	%r12, 64(%rsp)                  # 8-byte Spill
	jmp	.LBB1_17
	.p2align	4
.LBB1_21:                               #   in Loop: Header=BB1_17 Depth=1
	movq	%r14, %rdi
	movsd	.LCPI1_6(%rip), %xmm0           # xmm0 = [9.9999997473787516E-5,0.0E+0]
	callq	nova_adam_step@PLT
	movq	%rbx, %rdi
	movsd	.LCPI1_6(%rip), %xmm0           # xmm0 = [9.9999997473787516E-5,0.0E+0]
	callq	nova_adam_step@PLT
	incl	%r13d
	cmpl	$50, %r13d
	movq	72(%rsp), %r15                  # 8-byte Reload
	movq	64(%rsp), %r12                  # 8-byte Reload
	je	.LBB1_22
.LBB1_17:                               # =>This Inner Loop Header: Depth=1
	movq	%r13, 32(%rsp)                  # 8-byte Spill
	callq	nova_rank@PLT
	movq	%rax, %r13
	movq	%rax, 112(%rsp)                 # 8-byte Spill
	shlq	$9, %r13
	leaq	512(%r13), %rbp
	movl	$29, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	movq	%rbp, %rcx
	callq	nova_slice_rows@PLT
	movq	%rax, %r12
	movq	%rax, 80(%rsp)                  # 8-byte Spill
	movl	$29, %edi
	movq	%r15, %rsi
	movq	%r13, %rdx
	movq	%rbp, %rcx
	callq	nova_slice_rows@PLT
	movq	%rax, %r15
	movq	%rax, 56(%rsp)                  # 8-byte Spill
	movl	$26, %edi
	movq	%r14, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r13
	movl	$26, %edi
	movq	%r15, %rsi
	movq	%rax, %rdx
	callq	nova_matmul@PLT
	movq	%rax, %r15
	movq	%rax, 104(%rsp)                 # 8-byte Spill
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$26, %edi
	movq	%r15, %rsi
	callq	nova_relu@PLT
	movq	%rax, %r15
	movq	%rax, 88(%rsp)                  # 8-byte Spill
	movl	$27, %edi
	movq	%rbx, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r13
	movl	$27, %edi
	movq	%r15, %rsi
	movq	%rax, %rdx
	callq	nova_matmul@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$27, %edi
	movq	%r15, %rsi
	callq	nova_sigmoid@PLT
	movq	%rax, %rbp
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$28, %edi
	movq	%rbp, %rsi
	movq	%r12, %rdx
	callq	nova_mse_loss@PLT
	movq	%rax, %r15
	movl	$29, %edi
	movq	%rax, %rsi
	movsd	.LCPI1_5(%rip), %xmm0           # xmm0 = [2.5E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r12
	movq	%rax, 96(%rsp)                  # 8-byte Spill
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r12, %rsi
	callq	nova_ones_like@PLT
	movq	%rax, %r15
	movl	$29, %edi
	movq	%rax, %rsi
	movsd	.LCPI1_5(%rip), %xmm0           # xmm0 = [2.5E-1,0.0E+0]
	callq	nova_scale@PLT
	movq	%rax, %r13
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r13, %rsi
	movq	%rbp, %rdx
	movq	80(%rsp), %r12                  # 8-byte Reload
	movq	%r12, %rcx
	callq	nova_mse_loss_grad@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_release@PLT
	movq	%r12, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r15, %rsi
	movq	%rbp, %rdx
	callq	nova_sigmoid_grad@PLT
	movq	%rax, %r13
	movq	%r15, %rdi
	callq	nova_release@PLT
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%rbx, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r15
	movl	$29, %edi
	movq	%r13, %rsi
	movq	88(%rsp), %rbp                  # 8-byte Reload
	movq	%rbp, %rdx
	movq	%rax, %rcx
	callq	nova_matmul_grad_lhs@PLT
	movq	%rax, %r12
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r13, %rsi
	movq	%rbp, %rdx
	movq	%rbx, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r15
	movq	%r13, %rdi
	callq	nova_release@PLT
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%rbx, %rsi
	movq	%r15, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r12, %rsi
	movq	104(%rsp), %r13                 # 8-byte Reload
	movq	%r13, %rdx
	callq	nova_relu_grad@PLT
	movq	%rax, %r15
	movq	%r12, %rdi
	movq	96(%rsp), %r12                  # 8-byte Reload
	callq	nova_release@PLT
	movq	%r13, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r15, %rsi
	movq	56(%rsp), %rbp                  # 8-byte Reload
	movq	%rbp, %rdx
	movq	%r14, %rcx
	callq	nova_matmul_grad_rhs@PLT
	movq	%rax, %r13
	movq	%r15, %rdi
	movq	112(%rsp), %r15                 # 8-byte Reload
	callq	nova_release@PLT
	movq	%rbp, %rdi
	callq	nova_release@PLT
	movl	$29, %edi
	movq	%r14, %rsi
	movq	%r13, %rdx
	callq	nova_accumulate_grad@PLT
	movq	%r13, %rdi
	movq	32(%rsp), %r13                  # 8-byte Reload
	callq	nova_release@PLT
	movq	%rbx, %rdi
	callq	nova_bucket_add@PLT
	movq	%r14, %rdi
	callq	nova_bucket_add@PLT
	callq	nova_bucket_start@PLT
	callq	nova_grads_wait@PLT
	movl	$29, %edi
	movq	%r12, %rbp
	movq	%r12, %rsi
	callq	nova_all_reduce@PLT
	testq	%r15, %r15
	jne	.LBB1_19
# %bb.18:                               #   in Loop: Header=BB1_17 Depth=1
	leaq	nova_text_0(%rip), %rdi
	callq	nova_print_text_sp@PLT
	movl	%r13d, %edi
	callq	nova_print_i32_sp@PLT
.LBB1_19:                               #   in Loop: Header=BB1_17 Depth=1
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$30, %edi
	movq	%rbp, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 56(%rsp)                 # 8-byte Spill
	movq	%rbp, %rdi
	callq	nova_release@PLT
	testq	%r15, %r15
	jne	.LBB1_21
# %bb.20:                               #   in Loop: Header=BB1_17 Depth=1
	movsd	56(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
	jmp	.LBB1_21
.LBB1_22:
	movq	%r12, %rdi
	callq	nova_release@PLT
	movq	%r15, %rdi
	callq	nova_release@PLT
	callq	nova_rank@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	jne	.LBB1_24
# %bb.23:
	leaq	nova_text_1(%rip), %rdi
	callq	nova_print_text_sp@PLT
.LBB1_24:
	movl	$33, %edi
	movq	%r14, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r12
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$33, %edi
	movq	%rax, %rsi
	movl	$2, %edx
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r12, %rdi
	callq	nova_release@PLT
	testq	%r15, %r15
	jne	.LBB1_26
# %bb.25:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
.LBB1_26:
	movl	$33, %edi
	movq	%r14, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r12
	movq	%r14, %rdi
	callq	nova_release@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$1000, %ecx                     # imm = 0x3E8
	movl	$1500, %r8d                     # imm = 0x5DC
	movl	$33, %edi
	movq	%r12, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r12, %rdi
	callq	nova_release@PLT
	testq	%r15, %r15
	jne	.LBB1_28
# %bb.27:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64_sp@PLT
.LBB1_28:
	movl	$33, %edi
	movq	%rbx, %rsi
	callq	nova_gather_weight@PLT
	movq	%rax, %r14
	movq	%rbx, %rdi
	callq	nova_release@PLT
	xorpd	%xmm0, %xmm0
	movupd	%xmm0, (%rsp)
	movq	$0, 16(%rsp)
	movl	$5, %ecx
	movl	$7, %r8d
	movl	$33, %edi
	movq	%r14, %rsi
	movl	$2, %edx
	xorl	%r9d, %r9d
	callq	nova_get@PLT
	movsd	%xmm0, 32(%rsp)                 # 8-byte Spill
	movq	%r14, %rdi
	callq	nova_release@PLT
	testq	%r15, %r15
	jne	.LBB1_30
# %bb.29:
	movsd	32(%rsp), %xmm0                 # 8-byte Reload
                                        # xmm0 = mem[0],zero
	callq	nova_print_f64@PLT
.LBB1_30:
	xorl	%eax, %eax
	addq	$120, %rsp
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
	.size	nova_rank_main, .Lfunc_end1-nova_rank_main
	.cfi_endproc
                                        # -- End function
	.globl	main                            # -- Begin function main
	.p2align	4
	.type	main,@function
main:                                   # @main
	.cfi_startproc
# %bb.0:
	pushq	%rax
	.cfi_def_cfa_offset 16
	leaq	nova_source_file_name(%rip), %rdi
	callq	nova_set_source_file@PLT
	movl	$3, %edi
	callq	nova_set_zero@PLT
	movq	nova_rank_main@GOTPCREL(%rip), %rsi
	movl	$4, %edi
	popq	%rax
	.cfi_def_cfa_offset 8
	jmp	nova_spmd@PLT                   # TAILCALL
.Lfunc_end2:
	.size	main, .Lfunc_end2-main
	.cfi_endproc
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

	.type	nova_source_file_name,@object   # @nova_source_file_name
nova_source_file_name:
	.asciz	"mlp.nova"
	.size	nova_source_file_name, 9

	.section	".note.GNU-stack","",@progbits
